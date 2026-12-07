// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AVFoundation
import Speech

@MainActor
final class MeetingTranscriber {
    private var task: SFSpeechRecognitionTask?
    private var pending: CheckedContinuation<[MeetingDocument.Segment], Error>?
    private var timeout: Task<Void, Never>?
    private var requestID = UUID()
    private var whisperCancellation: BoundedProcessCancellation?
    private var whisperWork: Task<[MeetingDocument.Segment], Error>?

    func transcribe(_ url: URL, chunk: MeetingDocument.Chunk, locale: String,
                    whisperModel: URL? = nil, whisperExecutable: String? = nil) async throws
        -> [MeetingDocument.Segment] {
        try Task.checkCancellation()
        if let whisperModel {
            guard let executable = whisperExecutable else { throw MeetingError.whisperUnavailable }
            let cancellation = BoundedProcessCancellation()
            whisperCancellation = cancellation
            let work = Task.detached(priority: .userInitiated) {
                if cancellation.isCancelled { throw CancellationError() }
                guard try Self.containsSound(url) else { return [MeetingDocument.Segment]() }
                return try MeetingWhisperTranscriber.transcribe(url, chunk: chunk, locale: locale,
                    model: whisperModel, executable: executable, cancellation: cancellation)
            }
            whisperWork = work
            defer { whisperCancellation = nil; whisperWork = nil }
            return try await withTaskCancellationHandler {
                try await work.value
            } onCancel: { cancellation.cancel() }
        }
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: locale)),
              recognizer.supportsOnDeviceRecognition else { throw MeetingError.offlineUnavailable }
        let hasSound = try await Task.detached(priority: .utility) {
            try Self.containsSound(url)
        }.value
        try Task.checkCancellation()
        if !hasSound { return [] }
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = false
        request.addsPunctuation = true
        let id = UUID()
        requestID = id
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                pending = continuation
                task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                    Task { @MainActor in
                        guard let self, self.requestID == id, self.pending != nil else { return }
                        if let result, result.isFinal {
                            let transcription = result.bestTranscription
                            let segments = transcription.segments.map {
                                MeetingDocument.Segment(source: chunk.source,
                                    start: chunk.offset + $0.timestamp,
                                    end: chunk.offset + $0.timestamp + $0.duration,
                                    speaker: "", text: $0.substring)
                            }
                            self.finish(.success(Self.phrases(segments,
                                ranges: transcription.segments.map(\.substringRange),
                                formatted: transcription.formattedString)))
                        } else if let error {
                            self.finish(.failure(error))
                        }
                    }
                }
                timeout = Task { [weak self] in
                    do { try await Task.sleep(nanoseconds: 120_000_000_000) }
                    catch { return }
                    self?.finish(.failure(MeetingError.speechTimeout))
                }
            }
        } onCancel: {
            Task { @MainActor [weak self] in
                guard self?.requestID == id else { return }
                self?.finish(.failure(CancellationError()))
            }
        }
    }

    @discardableResult
    func cancel() -> Task<[MeetingDocument.Segment], Error>? {
        whisperCancellation?.cancel()
        finish(.failure(CancellationError()))
        return whisperWork
    }

    private func finish(_ result: Result<[MeetingDocument.Segment], Error>) {
        let continuation = pending
        pending = nil
        timeout?.cancel()
        timeout = nil
        task?.cancel()
        task = nil
        continuation?.resume(with: result)
    }

    nonisolated static func containsSound(_ url: URL) throws -> Bool {
        let file = try AVAudioFile(forReading: url)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 4096)
        else { throw MeetingError.audioFormat }
        // Presence only, not VAD: keep the existing low amplitude floor so quiet
        // speech is not discarded, but require 10 ms of evidence in one channel.
        // Counts span read buffers; isolated clicks no longer start recognition.
        let minimumSamples = max(1, Int(ceil(file.processingFormat.sampleRate * 0.01)))
        var audibleSamples = [Int](repeating: 0, count: Int(buffer.format.channelCount))
        while file.framePosition < file.length {
            try file.read(into: buffer)
            guard buffer.frameLength > 0, let channels = buffer.floatChannelData
            else { throw MeetingError.audioFormat }
            for channel in 0..<Int(buffer.format.channelCount) {
                for frame in 0..<Int(buffer.frameLength) where abs(channels[channel][frame]) > 0.0001 {
                    audibleSamples[channel] += 1
                    if audibleSamples[channel] >= minimumSamples { return true }
                }
            }
        }
        return false
    }

    private static func phrases(_ words: [MeetingDocument.Segment], ranges: [NSRange],
                                formatted: String) -> [MeetingDocument.Segment] {
        var result: [MeetingDocument.Segment] = []
        let formatted = formatted as NSString
        var phraseStart = 0
        for (index, word) in words.enumerated() {
            if let last = result.last, word.start - last.end < 0.8, word.end - last.start < 8,
               last.text.last.map({ !".!?。！？".contains($0) }) == true {
                let range = NSRange(location: phraseStart, length: NSMaxRange(ranges[index]) - phraseStart)
                result[result.count - 1] = .init(id: last.id, source: last.source,
                    start: last.start, end: word.end, speaker: "", text: formatted.substring(with: range))
            } else {
                phraseStart = ranges[index].location
                result.append(word)
            }
        }
        return result
    }
}
