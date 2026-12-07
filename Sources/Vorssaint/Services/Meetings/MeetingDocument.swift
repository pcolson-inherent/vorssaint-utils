// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CryptoKit
import Foundation

struct MeetingDocument: Codable, Identifiable {
    enum Source: String, Codable { case microphone, system }
    enum State: String, Codable { case recording, recorded, ready }

    struct Chunk: Codable, Equatable {
        let filename: String
        let source: Source
        let offset: TimeInterval
    }

    struct Segment: Codable, Identifiable, Equatable {
        var id = UUID()
        let source: Source
        let start: TimeInterval
        let end: TimeInterval
        var speaker: String
        let text: String
        var visualSuggestionDismissed: Bool?
    }

    struct Message: Codable, Identifiable, Equatable {
        var id = UUID()
        let role: String
        let content: String
    }

    struct Summary: Codable, Equatable {
        let text: String
        let model: String
        let createdAt: Date
        /// SHA-256 of the transcript the summary was generated from.
        let transcriptDigest: String
    }

    let id: UUID
    var title: String
    let startedAt: Date
    let locale: String
    var state: State = .recording
    var segments: [Segment] = []
    var transcribedChunks: [String] = []
    var messages: [Message] = []
    var captureIssue: String?
    var visualObservations: [MeetingVisualEvidence.Observation]?
    var visualIssue: String?
    var transcriptionModelID: String?
    var summary: Summary?

    /// True when speaker corrections changed the transcript after summarizing.
    var summaryIsStale: Bool {
        guard let summary else { return false }
        return summary.transcriptDigest != transcriptDigest
    }

    var transcriptDigest: String {
        SHA256.hash(data: Data(transcript.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// Plain-text export: the summary (when present) followed by the transcript.
    var exportText: String {
        guard let summary else { return transcript }
        return "# \(title)\n\n\(summary.text)\n\n---\n\n\(transcript)\n"
    }

    var effectiveTranscriptionModelID: String { transcriptionModelID ?? MeetingSpeechModel.apple.id }

    mutating func selectTranscriptionModel(_ id: String) throws {
        _ = try MeetingSpeechModel.find(id)
        guard transcribedChunks.isEmpty || effectiveTranscriptionModelID == id else {
            throw MeetingError.modelLocked
        }
        transcriptionModelID = id
    }

    mutating func restartTranscription(modelID: String) throws {
        _ = try MeetingSpeechModel.find(modelID)
        segments = []
        messages = []
        summary = nil
        transcribedChunks = []
        state = .recorded
        transcriptionModelID = modelID
    }

    var transcript: String {
        segments.sorted { $0.start < $1.start }.map {
            "[\(Self.timestamp($0.start))] \($0.speaker.isEmpty ? $0.source.rawValue : $0.speaker): \($0.text)"
        }.joined(separator: "\n")
    }

    var visualSuggestions: [UUID: String] {
        MeetingVisualEvidence.suggestions(for: segments, observations: visualObservations ?? [])
    }

    mutating func confirmVisualSpeaker(segmentID: UUID) throws {
        guard let index = segments.firstIndex(where: { $0.id == segmentID }),
              let name = visualSuggestions[segmentID]
        else { throw MeetingError.visualSuggestionUnavailable }
        segments[index].speaker = name
    }

    /// Confirms every current suggestion at once; returns how many were applied.
    @discardableResult
    mutating func applyVisualSuggestions() -> Int {
        let suggestions = visualSuggestions
        for index in segments.indices {
            if let name = suggestions[segments[index].id] { segments[index].speaker = name }
        }
        return suggestions.count
    }

    static func timestamp(_ seconds: TimeInterval) -> String {
        let value = Int(max(0, seconds.isFinite ? seconds : 0))
        return String(format: "%02d:%02d:%02d", value / 3600, value / 60 % 60, value % 60)
    }
}

struct MeetingStore {
    let root: URL

    init(root: URL? = nil) {
        self.root = root ?? FileManager.default.urls(for: .applicationSupportDirectory,
            in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.vorssaint.utils")
            .appendingPathComponent("Meetings", isDirectory: true)
    }

    func directory(_ id: UUID) -> URL {
        root.appendingPathComponent(id.uuidString, isDirectory: true)
    }

    func save(_ document: MeetingDocument) throws {
        let folder = directory(document.id)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        try Self.write(document, to: folder.appendingPathComponent("meeting.json"))
    }

    func loadLibrary() throws -> (documents: [MeetingDocument], unreadable: Int) {
        guard FileManager.default.fileExists(atPath: root.path) else { return ([], 0) }
        let folders = try FileManager.default.contentsOfDirectory(at: root,
            includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])
            .filter { UUID(uuidString: $0.lastPathComponent) != nil }
        var documents: [MeetingDocument] = []
        var unreadable = 0
        for folder in folders {
            do {
                let document = try JSONDecoder().decode(MeetingDocument.self,
                    from: Data(contentsOf: folder.appendingPathComponent("meeting.json")))
                guard document.id.uuidString == folder.lastPathComponent,
                      document.visualObservations?.allSatisfy(\.isValid) != false else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                documents.append(document)
            } catch { unreadable += 1 }
        }
        return (documents.sorted { $0.startedAt > $1.startedAt }, unreadable)
    }

    func loadAll() throws -> [MeetingDocument] {
        let library = try loadLibrary()
        guard library.unreadable == 0 else { throw CocoaError(.fileReadCorruptFile) }
        return library.documents
    }

    func chunks(_ id: UUID) throws -> [MeetingDocument.Chunk] {
        let url = directory(id).appendingPathComponent("audio.json")
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        let chunks = try JSONDecoder().decode([MeetingDocument.Chunk].self,
            from: Data(contentsOf: url))
        guard chunks.allSatisfy({
            $0.offset.isFinite && $0.offset >= 0
                && $0.filename == URL(fileURLWithPath: $0.filename).lastPathComponent
                && $0.filename.hasSuffix(".caf")
                && UUID(uuidString: String($0.filename.dropLast(4))) != nil
        }) else { throw CocoaError(.fileReadCorruptFile) }
        return chunks
    }

    func delete(_ id: UUID) throws {
        try FileManager.default.removeItem(at: directory(id))
    }

    static func write<T: Encodable>(_ value: T, to url: URL) throws {
        try JSONEncoder().encode(value).write(to: url, options: [.atomic])
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
    }
}

enum MeetingError: Error {
    case unsupported, microphone, systemAudio, audioFormat, audioOverrun, noAudio
    case speechPermission, offlineUnavailable, speechTimeout, emptyTranscript
    case modelRequired, contextTooLarge, invalidResponse, remoteModel
    case visualPermission, visualCapture, visualSuggestionUnavailable, visualTimeout
    case speechModelUnavailable, modelIntegrity, speechModelBusy, modelLocked, whisperUnavailable
    case appleIntelligenceUnavailable, appleIntelligenceRefused
    case whisperFailed(String)
}
