// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreGraphics
import Foundation
import Vision

enum MeetingVisualEvidence {
    enum BorderColor: String, CaseIterable {
        case automatic, purple, blue, green

        func matches(red: Int, green: Int, blue: Int) -> Bool {
            switch self {
            case .automatic: return false // Never merge differently colored pixels into one border.
            case .purple: return blue > 120 && blue > green + 35 && red >= green - 15 && blue > red + 20
            case .blue: return blue > 140 && blue > red + 40 && green > red + 25 && blue > green + 20
            case .green: return green > 100 && green > red + 35 && green > blue + 20
            }
        }
    }

    struct Observation: Codable, Equatable {
        let time: TimeInterval
        let names: [String]
        var uncertainty: TimeInterval = 0
        /// Highlighted tiles found in the frame (diagnostics): 0 means no
        /// speaking border was visible, 1 with no name means it was unreadable.
        var tiles: Int?

        var isValid: Bool {
            time.isFinite && time >= 0 && uncertainty.isFinite && uncertainty >= 0
                && names.count <= 32 && names.allSatisfy { !$0.isEmpty && $0.count <= 80 }
                && (tiles ?? 0) >= 0 && (tiles ?? 0) <= 32
        }
    }

    struct Reading {
        let name: String
        let bounds: CGRect
        let confidence: Float
    }

    static func suggestion(for segment: MeetingDocument.Segment,
                           observations: [Observation]) -> String? {
        guard segment.source == .system, segment.speaker.isEmpty,
              segment.visualSuggestionDismissed != true,
              segment.start.isFinite, segment.end.isFinite, segment.end > segment.start
        else { return nil }
        let surrounding = observations.filter {
            $0.time >= segment.start - 0.5 && $0.time <= segment.end + 0.5
        }.sorted { $0.time < $1.time }
        let inside = surrounding.filter { $0.time >= segment.start && $0.time <= segment.end }
        guard inside.count >= 2, let first = inside.first, let last = inside.last,
              first.time - segment.start <= 1.25, segment.end - last.time <= 1.25,
              last.time - first.time >= 0.5, let name = first.names.first,
              surrounding.allSatisfy({ $0.isValid && $0.uncertainty <= 0.4 && $0.names == [name] }),
              zip(inside, inside.dropFirst()).allSatisfy({ $1.time - $0.time <= 2 })
        else { return nil }
        return name
    }

    /// Visual evidence for every remote segment, computed once per meeting.
    /// A phrase too short to carry its own evidence inherits it from its
    /// turn: adjacent unnamed remote phrases (gaps up to one second) judged
    /// together under the same strict rules, so any speaker change inside
    /// the turn, or a gap in observations, yields no suggestion at all.
    static func suggestions(for segments: [MeetingDocument.Segment],
                            observations: [Observation]) -> [UUID: String] {
        guard !observations.isEmpty else { return [:] }
        var result: [UUID: String] = [:]
        let remote = segments.filter { $0.source == .system }.sorted { $0.start < $1.start }
        var turns: [[MeetingDocument.Segment]] = []
        for segment in remote {
            let open = segment.speaker.isEmpty && segment.visualSuggestionDismissed != true
            if open, let last = turns.last?.last, segment.start - last.end <= 1 {
                turns[turns.count - 1].append(segment)
            } else {
                turns.append(open ? [segment] : [])
            }
        }
        for turn in turns where !turn.isEmpty {
            for segment in turn {
                if let name = suggestion(for: segment, observations: observations) { result[segment.id] = name }
            }
            guard turn.count > 1, let first = turn.first,
                  let end = turn.map(\.end).max() else { continue }
            let whole = MeetingDocument.Segment(source: .system, start: first.start, end: end,
                                                speaker: "", text: "")
            guard let name = suggestion(for: whole, observations: observations) else { continue }
            for segment in turn where result[segment.id] == nil { result[segment.id] = name }
        }
        return result
    }

    static func names(in image: CGImage, color: BorderColor) throws -> [String] {
        try analyze(image, color: color).names
    }

    static func analyze(_ image: CGImage, color: BorderColor) throws -> (tiles: Int, names: [String]) {
        let borders = try highlightedTiles(in: image, color: color)
        guard borders.count == 1, let border = borders.first else { return (borders.count, []) }
        let request = VNRecognizeTextRequest()
        request.regionOfInterest = CGRect(x: border.minX, y: border.minY,
            width: border.width, height: border.height * 0.3)
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: image, options: [:]).perform([request])
        let readings = (request.results ?? []).compactMap { observation -> Reading? in
            guard let candidate = observation.topCandidates(1).first else { return nil }
            // Vision returns text bounds relative to the request region.
            let region = request.regionOfInterest, bounds = observation.boundingBox
            let imageBounds = CGRect(x: region.minX + bounds.minX * region.width,
                y: region.minY + bounds.minY * region.height,
                width: bounds.width * region.width, height: bounds.height * region.height)
            return Reading(name: candidate.string, bounds: imageBounds,
                           confidence: candidate.confidence)
        }
        return (1, names(readings: readings, borders: borders))
    }

    static func names(readings: [Reading], borders: [CGRect]) -> [String] {
        // An unreadable second highlighted tile is still a competing speaker.
        // Do not turn that frame into evidence for the one readable name.
        guard borders.count == 1, let border = borders.first else { return [] }
        let candidates = readings.filter {
            $0.confidence >= 0.8 && border.contains($0.bounds)
                && $0.bounds.midY <= border.minY + border.height * 0.3
                && $0.bounds.height < border.height * 0.18
        }
        guard candidates.count == 1, let candidate = candidates.first else { return [] }
        let name = candidate.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (2...80).contains(name.count), name.contains(where: \.isLetter),
              !name.contains(where: \.isNewline), !name.contains("://"),
              !name.contains("@"), !name.contains(":")
        else { return [] }
        let localLabels = ["you", "me", "vous", "moi", "você", "tú", "yo", "sie", "ich",
                           "tu", "io", "siz", "ben", "あなた", "自分", "你", "您", "나", "본인"]
        guard !localLabels.contains(name.lowercased()) else { return [] }
        return [name]
    }

    static func highlightedTiles(in image: CGImage, color: BorderColor) throws -> [CGRect] {
        if color == .automatic {
            // Evaluate each supported hue independently. Any competing tile suppresses
            // evidence, even if OCR would only be able to read one of the names.
            var unique: [CGRect] = []
            for candidate in [BorderColor.purple, .blue, .green] {
                for rectangle in try highlightedTiles(in: image, color: candidate) {
                    if !unique.contains(rectangle) { unique.append(rectangle) }
                }
            }
            return unique
        }
        let width = image.width, height = image.height
        guard width > 0, height > 0, width <= 1280, height <= 1280,
              let space = CGColorSpace(name: CGColorSpace.sRGB),
              let context = CGContext(data: nil, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue
                    | CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { throw MeetingError.visualCapture }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        let pixels = data.bindMemory(to: UInt8.self, capacity: width * height * 4)
        var mask = [UInt8](repeating: 0, count: width * height)
        withExtendedLifetime(context) {
            for index in mask.indices {
                let pixel = index * 4
                if color.matches(red: Int(pixels[pixel]), green: Int(pixels[pixel + 1]),
                                 blue: Int(pixels[pixel + 2])) {
                    mask[index] = 1
                }
            }
        }
        let original = mask
        var rectangles: [CGRect] = []
        for index in mask.indices where mask[index] == 1 {
            var component = [index]
            mask[index] = 0
            var cursor = 0
            var left = index % width, right = left, top = index / width, bottom = top
            while cursor < component.count {
                let current = component[cursor]
                cursor += 1
                let x = current % width, y = current / width
                left = min(left, x); right = max(right, x)
                top = min(top, y); bottom = max(bottom, y)
                for dy in -1...1 {
                    for dx in -1...1 {
                        let nx = x + dx, ny = y + dy
                        guard nx >= 0, nx < width, ny >= 0, ny < height else { continue }
                        let neighbor = ny * width + nx
                        if mask[neighbor] == 1 {
                            mask[neighbor] = 0
                            component.append(neighbor)
                        }
                    }
                }
            }
            let w = right - left + 1, h = bottom - top + 1
            guard w >= max(60, width / 12), h >= max(40, height / 12),
                  Double(w) / Double(h) >= 0.5, Double(w) / Double(h) <= 6,
                  Double(component.count) / Double(w * h) < 0.3 else { continue }
            let band = max(2, min(5, min(w, h) / 12))
            let horizontal = (left...right).filter { x in
                (top...min(top + band, bottom)).contains { original[$0 * width + x] == 1 }
                    && (max(top, bottom - band)...bottom).contains { original[$0 * width + x] == 1 }
            }.count
            let vertical = (top...bottom).filter { y in
                (left...min(left + band, right)).contains { original[y * width + $0] == 1 }
                    && (max(left, right - band)...right).contains { original[y * width + $0] == 1 }
            }.count
            guard Double(horizontal) / Double(w) >= 0.8,
                  Double(vertical) / Double(h) >= 0.8 else { continue }
            rectangles.append(CGRect(x: Double(left) / Double(width),
                y: 1 - Double(bottom + 1) / Double(height),
                width: Double(w) / Double(width), height: Double(h) / Double(height)))
            if rectangles.count > 1 { return rectangles }
        }
        return rectangles
    }
}
