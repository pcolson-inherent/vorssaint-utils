// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AVFoundation

/// Two independent, timestamped tracks. Rotation also handles output sample-rate
/// changes and gaps without compressing time when headphones reconnect.
final class MeetingAudioWriter: @unchecked Sendable {
    private struct Track {
        let file: AVAudioFile
        var nextTime: Double
    }

    private let queue = DispatchQueue(label: "com.vorssaint.meetings.writer", qos: .utility)
    private let slots = DispatchSemaphore(value: 128)
    private let folder: URL
    private let start: Double
    private var tracks: [MeetingDocument.Source: Track] = [:]
    private var chunks: [MeetingDocument.Chunk] = []
    private var failure: Error?
    private var finished = false
    var onFailure: ((Error) -> Void)?

    init(folder: URL, start: Double) {
        self.folder = folder
        self.start = start
    }

    func append(_ sample: CMSampleBuffer, source: MeetingDocument.Source) {
        guard slots.wait(timeout: .now()) == .success else {
            queue.async { self.fail(MeetingError.audioOverrun) }
            return
        }
        queue.async { [self] in
            defer { slots.signal() }
            guard !finished, failure == nil else { return }
            do { try write(sample, source: source) }
            catch { fail(error) }
        }
    }

    private func fail(_ error: Error) {
        guard failure == nil, !finished else { return }
        failure = error
        onFailure?(error)
    }

    private func write(_ sample: CMSampleBuffer, source: MeetingDocument.Source) throws {
        guard CMSampleBufferIsValid(sample), CMSampleBufferDataIsReady(sample),
              let description = CMSampleBufferGetFormatDescription(sample),
              let stream = CMAudioFormatDescriptionGetStreamBasicDescription(description)?.pointee,
              stream.mFormatID == kAudioFormatLinearPCM,
              stream.mSampleRate.isFinite, stream.mSampleRate > 0
        else { throw MeetingError.audioFormat }
        let format = AVAudioFormat(cmAudioFormatDescription: description)
        guard format.sampleRate > 0 else { throw MeetingError.audioFormat }
        let time = CMSampleBufferGetPresentationTimeStamp(sample).seconds - start
        let count = CMSampleBufferGetNumSamples(sample)
        guard time.isFinite, time >= 0, count > 0,
              Double(count) / format.sampleRate <= 45,
              let frames = AVAudioFrameCount(exactly: count),
              let frameCount = Int32(exactly: count),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)
        else { throw MeetingError.audioFormat }
        buffer.frameLength = frames
        guard CMSampleBufferCopyPCMDataIntoAudioBufferList(sample, at: 0,
            frameCount: frameCount, into: buffer.mutableAudioBufferList) == noErr
        else { throw MeetingError.audioFormat }
        if let track = tracks[source],
           track.file.processingFormat != format
            || abs(time - track.nextTime) > 0.15
            || Double(track.file.length + Int64(frames)) / format.sampleRate > 45 {
            tracks[source] = nil
        }
        if tracks[source] == nil {
            let filename = UUID().uuidString + ".caf"
            let url = folder.appendingPathComponent(filename)
            var settings = format.settings
            settings[AVLinearPCMIsNonInterleaved] = false
            let file = try AVAudioFile(forWriting: url, settings: settings,
                commonFormat: format.commonFormat, interleaved: format.isInterleaved)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
            chunks.append(.init(filename: filename, source: source, offset: time))
            // Commit the filename before the first sample: an interrupted app
            // can recover its last, partially written CAF as well as closed ones.
            try MeetingStore.write(chunks, to: folder.appendingPathComponent("audio.json"))
            tracks[source] = Track(file: file, nextTime: time)
        }
        guard var track = tracks[source] else { throw MeetingError.audioFormat }
        try track.file.write(from: buffer)
        track.nextTime = time + Double(frames) / format.sampleRate
        tracks[source] = track
    }

    func finish() async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            queue.async { [self] in
                finished = true
                tracks.removeAll()
                if let failure { continuation.resume(throwing: failure) }
                else if chunks.isEmpty { continuation.resume(throwing: MeetingError.noAudio) }
                else { continuation.resume() }
            }
        }
    }
}
