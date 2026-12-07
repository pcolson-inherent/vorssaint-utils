// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AVFoundation
import Foundation

enum MeetingWhisperTranscriber {
    static var executable: String? {
        ["/opt/homebrew/bin/whisper-cli", "/usr/local/bin/whisper-cli"].first {
            FileManager.default.isExecutableFile(atPath: $0)
        }
    }

    struct Output: Decodable {
        struct Phrase: Decodable {
            struct Offsets: Decodable { let from, to: Double }
            let offsets: Offsets
            let text: String
        }
        let transcription: [Phrase]
    }

    static func parse(_ data: Data, chunk: MeetingDocument.Chunk,
                      duration: TimeInterval) throws -> [MeetingDocument.Segment] {
        guard chunk.offset.isFinite, chunk.offset >= 0, duration.isFinite, duration > 0 else {
            throw MeetingError.invalidResponse
        }
        let output = try JSONDecoder().decode(Output.self, from: data)
        var result: [MeetingDocument.Segment] = []
        var previous: Double = 0
        for phrase in output.transcription {
            let start = phrase.offsets.from / 1000, end = phrase.offsets.to / 1000
            guard start.isFinite, end.isFinite, start >= previous, end >= start,
                  end <= duration + 0.25 else { throw MeetingError.invalidResponse }
            previous = start
            let text = phrase.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty {
                result.append(.init(source: chunk.source, start: chunk.offset + start,
                    end: chunk.offset + end, speaker: "", text: text))
            }
        }
        return result
    }

    static func convertToWAV(_ input: URL, output: URL,
                             cancellation: BoundedProcessCancellation) throws -> TimeInterval {
        let file = try AVAudioFile(forReading: input)
        guard let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 16_000,
                  channels: 1, interleaved: false),
              let converter = AVAudioConverter(from: file.processingFormat, to: format),
              let source = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 4096),
              let target = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096)
        else { throw MeetingError.audioFormat }
        converter.primeMethod = .none
        converter.downmix = true
        let expected = (Double(file.length) / file.processingFormat.sampleRate * 16_000).rounded()
        guard expected.isFinite, expected > 0, expected < Double(Int64.max) else {
            throw MeetingError.noAudio
        }
        let expectedFrames = AVAudioFramePosition(expected)
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 16_000,
            AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 16,
            AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false,
            AVLinearPCMIsNonInterleaved: false,
        ]
        let writer = try AVAudioFile(forWriting: output, settings: settings,
            commonFormat: .pcmFormatFloat32, interleaved: false)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: output.path)
        var frames: AVAudioFramePosition = 0
        while frames < expectedFrames {
            if cancellation.isCancelled { throw CancellationError() }
            var failure: Error?
            var conversionError: NSError?
            let status = converter.convert(to: target, error: &conversionError) { count, state in
                if cancellation.isCancelled {
                    failure = CancellationError()
                    state.pointee = .endOfStream
                    return nil
                }
                if file.framePosition >= file.length {
                    state.pointee = .endOfStream
                    return nil
                }
                do {
                    try file.read(into: source, frameCount: min(count, source.frameCapacity))
                    state.pointee = source.frameLength == 0 ? .endOfStream : .haveData
                    return source.frameLength == 0 ? nil : source
                } catch {
                    failure = error
                    state.pointee = .endOfStream
                    return nil
                }
            }
            if let failure { throw failure }
            if let conversionError { throw conversionError }
            if status == .error { throw MeetingError.audioFormat }
            // The resampler can append tail frames even with priming disabled.
            target.frameLength = AVAudioFrameCount(min(
                AVAudioFramePosition(target.frameLength), expectedFrames - frames))
            if target.frameLength > 0 {
                try writer.write(from: target)
                frames += AVAudioFramePosition(target.frameLength)
            }
            if status == .endOfStream { break }
        }
        guard frames == expectedFrames else { throw MeetingError.audioFormat }
        return Double(frames) / 16_000
    }

    static func arguments(model: URL, audio: URL, output: URL, locale: String) throws -> [String] {
        guard let language = Locale(identifier: locale).language.languageCode?.identifier,
              language.range(of: "^[a-z]{2,3}$", options: .regularExpression) != nil
        else { throw MeetingError.offlineUnavailable }
        let aliases = ["fil": "tl", "nb": "no", "cmn": "zh"]
        return ["-m", model.path, "-f", audio.path, "-l", aliases[language] ?? language,
                "-oj", "-of", output.path, "-np", "-t", "4", "-sns"]
    }

    static func transcribe(_ input: URL, chunk: MeetingDocument.Chunk, locale: String,
                           model: URL, executable: String,
                           cancellation: BoundedProcessCancellation) throws -> [MeetingDocument.Segment] {
        if cancellation.isCancelled { throw CancellationError() }
        guard FileManager.default.isExecutableFile(atPath: executable) else {
            throw MeetingError.whisperUnavailable
        }
        let directory = input.deletingLastPathComponent()
            .appendingPathComponent(".whisper-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false,
            attributes: [.posixPermissions: 0o700])
        defer {
            do { try FileManager.default.removeItem(at: directory) }
            catch { NSLog("Meeting transcription cleanup failed: %@", error.localizedDescription) }
        }
        let audio = directory.appendingPathComponent("audio.wav")
        let output = directory.appendingPathComponent("transcript")
        let duration = try convertToWAV(input, output: audio, cancellation: cancellation)
        let result = BoundedProcessRunner.run(executable,
            try arguments(model: model, audio: audio, output: output, locale: locale),
            timeout: 600, maxOutputBytes: 16_384, cancellation: cancellation)
        if cancellation.isCancelled { throw CancellationError() }
        if result.timedOut { throw MeetingError.speechTimeout }
        guard result.status == 0 else {
            let output = String(decoding: result.output, as: UTF8.self)
            throw MeetingError.whisperFailed(output.isEmpty ? "whisper-cli: \(result.status)" : output)
        }
        let json = output.appendingPathExtension("json")
        let attributes = try FileManager.default.attributesOfItem(atPath: json.path)
        guard let bytes = attributes[.size] as? NSNumber, bytes.int64Value <= 4 * 1024 * 1024 else {
            throw MeetingError.invalidResponse
        }
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: json.path)
        return try parse(Data(contentsOf: json), chunk: chunk, duration: duration)
    }
}
