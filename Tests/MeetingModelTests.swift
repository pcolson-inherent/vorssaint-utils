// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AVFoundation
import CryptoKit
import Darwin
import Foundation

enum MeetingModelTests {
    static func run(_ suite: TestSuite, root: URL) throws {
        let folder = root.appendingPathComponent("models")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        try catalog(suite)
        try storage(suite, root: folder)
        try documents(suite)
        try output(suite)
        try downloads(suite)
        try audioAndCLI(suite, root: folder)
    }

    private static func catalog(_ suite: TestSuite) throws {
        let models = MeetingSpeechModel.all
        suite.expect(models.count == 6 && Set(models.map(\.id)).count == models.count
            && Set(models.compactMap(\.filename)).count == models.count - 1,
            "catalogue has one system engine and five uniquely named multilingual downloads")
        suite.expect(MeetingSpeechModel.apple.downloadURL == nil
            && MeetingSpeechModel.revision.range(of: "^[0-9a-f]{40}$", options: .regularExpression) != nil,
            "Apple assets are not falsely downloadable; upstream is an immutable commit")
        for model in models where model != .apple {
            suite.expect(model.bytes > 0
                && model.sha256?.range(of: "^[0-9a-f]{64}$", options: .regularExpression) != nil
                && model.downloadURL?.path.contains("/resolve/\(MeetingSpeechModel.revision)/") == true
                && MeetingSpeechModel.allowsDownloadURL(model.downloadURL!),
                "\(model.name) has bounded, checksum-pinned download metadata")
            suite.expect(model.guidance != nil
                && (1...5).contains(model.guidance!.quality.rawValue)
                && (1...5).contains(model.guidance!.speed.rawValue),
                "\(model.name) has bounded ordinal quality and speed guidance")
        }
        suite.expect(MeetingSpeechModel.apple.guidance == nil
            && MeetingSpeechModel.guidanceSource.scheme == "https"
            && MeetingSpeechModel.guidanceSource.host == "github.com",
            "Apple Speech has no invented comparison score; guidance links to the upstream reference")
        suite.expect(models.compactMap { $0.guidance?.quality } == [.basic, .good, .high, .veryHigh, .veryHigh]
            && models.compactMap { $0.guidance?.speed } == [.veryFast, .fast, .moderate, .fast, .slow],
            "model-family tiers preserve the speed/quality tradeoff without ranking Turbo as slowest by size")
        let large = try MeetingSpeechModel.find("whisper-large-v3")
        suite.expect(large.filename == "ggml-large-v3.bin" && large.bytes == 3_095_033_483
            && large.sha256 == "64d182b440b98d5203c4f9bd541544d84c605196c4f7b845dfa11fb23594d1e2"
            && large.guidance?.speed == .slow,
            "full Large v3 is a distinct, explicit download with verified immutable upstream metadata")
        for language in AppLanguage.allCases {
            let text = FeatureStrings.meetingModels(language)
            let ratings = FeatureStrings.meetingModelRatings(language)
            suite.expect(!text.title.isEmpty && !text.privacy.isEmpty && !text.runtime.isEmpty
                && !text.restartWarning.isEmpty && models.allSatisfy { !text.description(for: $0.id).isEmpty }
                && text.description(for: large.id) != text.unavailable,
                "model catalogue, dependency disclosure and restart warning are localized for \(language)")
            suite.expect(!ratings.quality.isEmpty && !ratings.speed.isEmpty && !ratings.notRated.isEmpty
                && !ratings.disclaimer.isEmpty && !ratings.reference.isEmpty
                && MeetingSpeechModel.Guidance.Quality.allCases.allSatisfy { !ratings.qualityLabel($0).isEmpty }
                && MeetingSpeechModel.Guidance.Speed.allCases.allSatisfy { !ratings.speedLabel($0).isEmpty },
                "every rating, unavailable state and estimation disclosure is localized for \(language)")
        }
        do {
            _ = try MeetingSpeechModel.find("unknown")
            suite.expect(false, "unknown models must not fall back to another engine")
        } catch MeetingError.speechModelUnavailable {
            suite.expect(true, "unknown model identifiers fail explicitly")
        }
    }

    private static func storage(_ suite: TestSuite, root: URL) throws {
        let data = Data("model fixture".utf8)
        let model = MeetingSpeechModel(id: "fixture", name: "Fixture", filename: "fixture.bin",
            bytes: Int64(data.count), sha256: SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined())
        let store = MeetingModelStore(root: root.appendingPathComponent("installed"))
        let file = root.appendingPathComponent("download")
        try data.write(to: file)
        try MeetingModelStore.verify(file, model: model)
        suite.expect(true, "exact size and streaming SHA-256 accept an intact model")
        try store.installVerified(file, model: model)
        let destination = try store.url(for: model)
        suite.expect(try Data(contentsOf: destination) == data
            && !FileManager.default.fileExists(atPath: file.path),
            "verified download moves into the shared model library")
        for (url, permission) in [(store.root, 0o700), (destination, 0o600)] {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            suite.expect((attributes[.posixPermissions] as? NSNumber)?.intValue == permission,
                "model storage is private to the current account")
        }
        // Replacement must repair inherited permissions, not merely preserve a private file.
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: destination.path)
        try data.write(to: file)
        try store.installVerified(file, model: model)
        let replaced = try FileManager.default.attributesOfItem(atPath: destination.path)
        suite.expect(try Data(contentsOf: destination) == data
            && (replaced[.posixPermissions] as? NSNumber)?.intValue == 0o600,
            "a verified replacement atomically replaces an existing model and stays private")
        for corrupted in [data + Data([0]), Data(repeating: 0, count: data.count)] {
            try corrupted.write(to: file)
            do {
                try MeetingModelStore.verify(file, model: model)
                suite.expect(false, "bad size or checksum must reject a model")
            } catch MeetingError.modelIntegrity {
                suite.expect(true, "size and SHA-256 mismatches fail before installation")
            }
        }
        try data.write(to: file)
        do {
            try MeetingModelStore.verify(file, model: model, checkCancellation: { throw CancellationError() })
            suite.expect(false, "cancelled verification must stop")
        } catch is CancellationError {
            suite.expect(true, "hashing observes cancellation before reading another block")
        }
        try store.delete(model)
        suite.expect(!FileManager.default.fileExists(atPath: destination.path)
            && FileManager.default.fileExists(atPath: file.path),
            "deleting a shared model removes only that model")
        do {
            try MeetingModelStore.verify(destination, model: model)
            suite.expect(false, "missing models must fail")
        } catch { suite.expect(true, "a missing model is not silently replaced by Apple recognition") }
    }

    private static func documents(_ suite: TestSuite) throws {
        var old = MeetingDocument(id: UUID(), title: "Legacy", startedAt: Date(), locale: "fr-FR")
        old.transcribedChunks = ["previous.caf"]
        let decoded = try JSONDecoder().decode(MeetingDocument.self, from: JSONEncoder().encode(old))
        suite.expect(decoded.transcriptionModelID == nil
            && decoded.effectiveTranscriptionModelID == MeetingSpeechModel.apple.id,
            "legacy partially transcribed documents retain Apple Speech")
        do {
            try old.selectTranscriptionModel("whisper-base")
            suite.expect(false, "partial Apple transcription must not be mixed with Whisper")
        } catch MeetingError.modelLocked { suite.expect(true, "changing a resumed engine is refused") }
        try old.selectTranscriptionModel(MeetingSpeechModel.apple.id)
        var document = MeetingDocument(id: UUID(), title: "Whisper", startedAt: Date(), locale: "fr-FR")
        try document.selectTranscriptionModel("whisper-base")
        document.transcribedChunks = ["first.caf"]
        document.segments = [.init(source: .system, start: 0, end: 1, speaker: "Alice", text: "Bonjour")]
        document.messages = [.init(role: "user", content: "Question")]
        document.state = .ready
        document.visualIssue = "Preserved visual context"
        do {
            try document.selectTranscriptionModel("whisper-small")
            suite.expect(false, "resumption cannot mix two Whisper models")
        } catch MeetingError.modelLocked { suite.expect(true, "the exact model is locked after progress") }
        do {
            try document.restartTranscription(modelID: "unknown")
            suite.expect(false, "invalid restarts must not clear existing work")
        } catch {
            suite.expect(document.segments.count == 1 && document.messages.count == 1,
                "restart validates its target before touching existing transcript and chat")
        }
        try document.restartTranscription(modelID: "whisper-small")
        suite.expect(document.segments.isEmpty && document.messages.isEmpty && document.transcribedChunks.isEmpty
            && document.state == .recorded && document.effectiveTranscriptionModelID == "whisper-small"
            && document.visualIssue != nil && document.id != old.id,
            "explicit restart clears model-dependent work but keeps the meeting and visual context")
        let restored = try JSONDecoder().decode(MeetingDocument.self, from: JSONEncoder().encode(document))
        suite.expect(restored.effectiveTranscriptionModelID == "whisper-small",
            "chosen transcription model survives serialization")
    }

    private static func output(_ suite: TestSuite) throws {
        let chunk = MeetingDocument.Chunk(filename: "unused.caf", source: .system, offset: 42.5)
        let json = #"{"transcription":[{"offsets":{"from":250,"to":1500},"text":" Bonjour, 世界 "}]}"#
        let segments = try MeetingWhisperTranscriber.parse(Data(json.utf8), chunk: chunk, duration: 2)
        suite.expect(segments.count == 1 && segments[0].start == 42.75 && segments[0].end == 44
            && segments[0].text == "Bonjour, 世界" && segments[0].source == .system
            && segments[0].speaker.isEmpty,
            "Whisper millisecond offsets join the shared timeline without inventing speaker identities")
        for invalid in [
            json.replacingOccurrences(of: "250", with: "-1"),
            json.replacingOccurrences(of: "1500", with: "249"),
            json.replacingOccurrences(of: "1500", with: "2300"),
            #"{"transcription":[{"offsets":{"from":500,"to":1000},"text":"A"},{"offsets":{"from":0,"to":1000},"text":"B"}]}"#,
            #"{"transcription":false}"#,
        ] {
            do {
                _ = try MeetingWhisperTranscriber.parse(Data(invalid.utf8), chunk: chunk, duration: 2)
                suite.expect(false, "malformed or out-of-range Whisper output must fail")
            } catch { suite.expect(true, "invalid timestamps and JSON fail explicitly") }
        }
        for duration in [0, -1, .nan, .infinity] {
            do {
                _ = try MeetingWhisperTranscriber.parse(Data(json.utf8), chunk: chunk, duration: duration)
                suite.expect(false, "invalid audio duration must fail")
            } catch { suite.expect(true, "non-finite and non-positive durations are rejected") }
        }
        let arguments = try MeetingWhisperTranscriber.arguments(model: URL(fileURLWithPath: "/tmp/model with space"),
            audio: URL(fileURLWithPath: "/tmp/audio"), output: URL(fileURLWithPath: "/tmp/out"), locale: "fr-FR")
        suite.expect(arguments.prefix(6) == ["-m", "/tmp/model with space", "-f", "/tmp/audio", "-l", "fr"]
            && arguments.contains("-oj") && arguments.contains("-sns"),
            "engine arguments preserve paths as separate arguments and request local multilingual JSON decoding")
    }

    private static func downloads(_ suite: TestSuite) throws {
        let session = URLSession(configuration: .ephemeral)
        defer { session.invalidateAndCancel() }
        let url = URL(string: "https://huggingface.co/test")!
        let task = session.dataTask(with: url) // Never resumed: no network access in this fixture.
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil,
            headerFields: ["Content-Length": "5"])!
        var result: Data?, temporary: URL?, failure: Error?, callbacks = 0
        var progress: [Int64] = []
        do {
            let delegate = try BoundedDownloadDelegate(byteLimit: 5,
                allowsRedirect: MeetingSpeechModel.allowsDownloadURL,
                progress: { received, _ in progress.append(received) },
                completion: { location, _, error in
                    callbacks += 1
                    temporary = location
                    failure = error
                    if let location {
                        do {
                            result = try Data(contentsOf: location)
                            let attributes = try FileManager.default.attributesOfItem(atPath: location.path)
                            suite.expect((attributes[.posixPermissions] as? NSNumber)?.intValue == 0o600,
                                "download scratch files are private before their contents are read")
                        } catch { suite.expect(false, "download fixture read failed: \(error)") }
                    }
                })
            delegate.urlSession(session, dataTask: task, didReceive: response) {
                suite.expect($0 == .allow, "download response is accepted for bounded streaming")
            }
            delegate.urlSession(session, dataTask: task, didReceive: Data("he".utf8))
            delegate.urlSession(session, dataTask: task, didReceive: Data("llo".utf8))
            delegate.urlSession(session, task: task, didCompleteWithError: nil)
            delegate.urlSession(session, task: task, didCompleteWithError: nil)
            suite.expect(result == Data("hello".utf8) && failure == nil && progress == [2, 5] && callbacks == 1,
                "exact byte ceiling succeeds, reports progress and completes only once")
            for candidate in [
                "https://huggingface.co/file", "https://cdn-lfs.hf.co/file",
                "http://huggingface.co/file", "https://evil.example/file",
                "https://huggingface.co.evil.example/file", "https://user@huggingface.co/file",
                "https://huggingface.co:8443/file",
            ] {
                let request = URLRequest(url: URL(string: candidate)!)
                delegate.urlSession(session, task: task, willPerformHTTPRedirection: response,
                    newRequest: request) { redirected in
                        let allowed = candidate == "https://huggingface.co/file"
                            || candidate == "https://cdn-lfs.hf.co/file"
                        suite.expect((redirected != nil) == allowed,
                            "model redirect policy accepts only HTTPS upstream/CDN hosts without credentials")
                    }
            }
        }
        suite.expect(temporary != nil && !FileManager.default.fileExists(atPath: temporary!.path),
            "delegate destruction removes unused successful scratch files")
        failure = nil
        let overflowing = try BoundedDownloadDelegate(byteLimit: 5, progress: { _, _ in },
            completion: { location, _, error in
                suite.expect(location == nil, "overflow never exposes a successful file")
                failure = error
            })
        overflowing.urlSession(session, dataTask: task, didReceive: Data("hello!".utf8))
        overflowing.urlSession(session, task: task, didCompleteWithError: URLError(.cancelled))
        suite.expect((failure as? POSIXError)?.code == .EFBIG,
            "one byte over the download ceiling reports overflow, not success or a generic cancellation")
        let cancelled = try BoundedDownloadDelegate(byteLimit: 5, progress: { _, _ in },
            completion: { location, _, error in
                suite.expect(location == nil && (error as? URLError)?.code == .cancelled,
                    "cancelled downloads do not return a partial file")
            })
        cancelled.urlSession(session, dataTask: task, didReceive: Data("he".utf8))
        cancelled.urlSession(session, task: task, didCompleteWithError: URLError(.cancelled))
    }

    private static func audioAndCLI(_ suite: TestSuite, root: URL) throws {
        var input: URL?
        for (rate, channels) in [(8_000.0, 1), (48_000.0, 2)] {
            let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate,
                channels: AVAudioChannelCount(channels), interleaved: false)!
            let source = root.appendingPathComponent("\(Int(rate)).caf")
            do {
                var settings = format.settings
                settings[AVLinearPCMIsNonInterleaved] = false
                let writer = try AVAudioFile(forWriting: source, settings: settings,
                    commonFormat: .pcmFormatFloat32, interleaved: false)
                let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(rate * 2))!
                buffer.frameLength = buffer.frameCapacity
                for channel in 0..<channels {
                    for frame in 0..<Int(buffer.frameLength) {
                        buffer.floatChannelData![channel][frame] =
                            frame < Int(rate / 2) ? 0 : (channel == 0 ? 0.125 : 0.375)
                    }
                }
                try writer.write(from: buffer)
            }
            let destination = root.appendingPathComponent("\(Int(rate)).wav")
            let duration = try MeetingWhisperTranscriber.convertToWAV(source, output: destination,
                cancellation: BoundedProcessCancellation())
            let wav = try AVAudioFile(forReading: destination)
            let original = try AVAudioFile(forReading: source)
            suite.expect(original.length == AVAudioFramePosition(rate * 2),
                "source fixture duration is exactly two seconds at \(rate) Hz")
            suite.expect(wav.fileFormat.sampleRate == 16_000 && wav.fileFormat.channelCount == 1
                && wav.fileFormat.settings[AVLinearPCMBitDepthKey] as? Int == 16,
                "\(rate) Hz, \(channels)-channel CAF converts to 16 kHz mono PCM16 WAV")
            suite.expectClose(duration, 2,
                "resampling \(rate) Hz preserves duration (\(original.length) source / \(wav.length) output frames)",
                tol: 0.002)
            let onset = AVAudioPCMBuffer(pcmFormat: wav.processingFormat, frameCapacity: 10_000)!
            try wav.read(into: onset, frameCount: 10_000)
            let threshold: Float = channels == 1 ? 0.0625 : 0.125
            let first = (0..<Int(onset.frameLength)).first { onset.floatChannelData![0][$0] > threshold }
            suite.expect(first != nil && abs(first! - 8000) <= 32,
                "resampling \(rate) Hz keeps the half-second speech onset within two milliseconds")
            wav.framePosition = 16_000
            let buffer = AVAudioPCMBuffer(pcmFormat: wav.processingFormat, frameCapacity: 1)!
            try wav.read(into: buffer, frameCount: 1)
            suite.expectClose(Double(buffer.floatChannelData![0][0]), channels == 1 ? 0.125 : 0.25,
                "mono conversion retains audio from both stereo channels", tol: 0.002)
            input = source
        }
        let source = input!
        let executable = root.appendingPathComponent("fake-whisper")
        let model = root.appendingPathComponent("fixture-model.bin")
        try Data("fixture".utf8).write(to: model)
        let chunk = MeetingDocument.Chunk(filename: source.lastPathComponent, source: .microphone, offset: 5)
        let preamble = """
            #!/bin/sh
            printf '%s\\n' "$@" > "$0.args"
            printf '%s' "$$" > "$0.pid"
            while [ "$#" -gt 0 ]; do
                case "$1" in -of) shift; out="$1";; esac
                shift
            done

            """
        func writeCLI(_ body: String) throws {
            try (preamble + body + "\n").write(to: executable, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: executable.path)
        }
        func transcribe(_ cancellation: BoundedProcessCancellation = BoundedProcessCancellation()) throws
            -> [MeetingDocument.Segment] {
            try MeetingWhisperTranscriber.transcribe(source, chunk: chunk, locale: "fr-FR",
                model: model, executable: executable.path, cancellation: cancellation)
        }
        try writeCLI(#"printf '%s' '{"transcription":[{"offsets":{"from":0,"to":1000},"text":" Bonjour."}]}' > "$out.json""#)
        let segments = try transcribe()
        suite.expect(segments.count == 1 && segments[0].start == 5 && segments[0].end == 6
            && segments[0].source == .microphone && segments[0].text == "Bonjour.",
            "local subprocess, WAV conversion and JSON parsing join into a timestamped transcript")
        let args = try String(contentsOf: executable.appendingPathExtension("args"), encoding: .utf8)
        suite.expect(args.contains(model.path) && args.contains("-l\nfr\n") && args.contains("-of\n"),
            "the CLI receives the chosen model, spoken language and private output prefix")
        try writeCLI("exit 0")
        do {
            _ = try transcribe()
            suite.expect(false, "exit zero without a transcript file must not report success")
        } catch { suite.expect(true, "successful exit requires a valid JSON transcript") }
        try writeCLI("printf 'fixture failure' >&2; exit 7")
        do {
            _ = try transcribe()
            suite.expect(false, "engine failure must report stderr")
        } catch MeetingError.whisperFailed(let output) {
            suite.expect(output.contains("fixture failure"), "engine errors preserve bounded diagnostics")
        }
        try writeCLI("trap '' TERM\nexec /bin/sleep 30")
        let cancellation = BoundedProcessCancellation()
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) { cancellation.cancel() }
        let start = Date()
        do {
            _ = try transcribe(cancellation)
            suite.expect(false, "cancellation must interrupt the local engine")
        } catch is CancellationError {
            suite.expect(Date().timeIntervalSince(start) < 3, "cancellation stops the actual subprocess promptly")
        }
        let pid = Int32(try String(contentsOf: executable.appendingPathExtension("pid"), encoding: .utf8))!
        suite.expect(kill(pid, 0) == -1 && errno == ESRCH,
            "cancellation joins the engine even when it ignores SIGTERM, before cleanup or app termination")
        let remaining = try FileManager.default.contentsOfDirectory(atPath: root.path)
        suite.expect(!remaining.contains(where: { $0.hasPrefix(".whisper-") }),
            "success, failure and cancellation all clean temporary audio and transcript directories")
    }
}
