// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AVFoundation
import Foundation

enum MeetingTests {
    static func run(_ suite: TestSuite) {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("vorssaint-meetings-tests-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        do {
            try storage(suite, root: folder)
            try chat(suite)
            try summary(suite, root: folder.appendingPathComponent("summary"))
            try MeetingVisualTests.run(suite, root: folder)
            try MeetingModelTests.run(suite, root: folder)
            for language in AppLanguage.allCases {
                let text = FeatureStrings.meetings(language)
                suite.expect(!text.title.isEmpty && !text.consent.isEmpty && !text.description.isEmpty
                    && !text.speechPermission.isEmpty
                    && TestFormat.parse(text.failureFormat)?.conversions == ["@"],
                    "meeting controls, consent and errors are localized for \(language)")
            }
        } catch { suite.expect(false, "meeting fixture failed: \(error)") }
        MeetingFlowTests.run(suite)
        MeetingWindowLayoutTests.run(suite)
        MeetingMenuTests.run(suite)
        let finished = DispatchSemaphore(value: 0)
        Task.detached {
            do { try await audio(suite, root: folder.appendingPathComponent("audio")) }
            catch { suite.expect(false, "meeting audio fixture failed: \(error)") }
            finished.signal()
        }
        suite.expect(finished.wait(timeout: .now() + 30) == .success,
            "meeting audio fixtures complete within their deadline")
        suite.expect(!AppFeature.meetingNotes.installedByDefault
            && AppFeature.meetingNotes.isBeta
            && AppFeature.meetingNotes.enabledKeys.isEmpty
            && AppFeature.meetingNotes.permissions == [.audioCapture, .microphone, .speechRecognition, .screenRecording]
            && AppFeature.meetingNotes.onboardingPermissions.isEmpty,
            "meetings are an opt-in, on-demand beta with accurate permission disclosure")
        suite.expect(AppFeature.meetingNotes.settingsDestination ==
            FeatureSettingsDestination(.quickTools, sectionAnchor: .meetingNotes)
            && FeatureVisibilitySupport.isPageVisible(.quickTools, isAvailable: { $0 == .meetingNotes })
            && MenuPanelSectionGateContract.PanelSectionID.utilities.featureGate.contains(.meetingNotes),
            "meeting-only installations retain their settings and utility panel")
        suite.expect(SettingsBackupSupport.exportKeys().contains(DefaultsKey.panelUtilityMeetingNotes),
            "the meeting tile visibility is portable; meeting content is not a preference")
    }

    private static func storage(_ suite: TestSuite, root: URL) throws {
        let store = MeetingStore(root: root)
        suite.expect(try store.loadAll().isEmpty, "an unused meeting library is empty")
        var document = MeetingDocument(id: UUID(), title: "Architecture", startedAt: Date(), locale: "fr-FR")
        document.segments = [
            .init(source: .system, start: 62.5, end: 65, speaker: "Alice", text: "Décision : garder le stockage local."),
            .init(source: .microphone, start: 1.25, end: 2, speaker: "", text: "Bonjour."),
        ]
        document.messages = [.init(role: "user", content: "Quelle décision ?")]
        try store.save(document)
        let unreadable = store.directory(UUID())
        try FileManager.default.createDirectory(at: unreadable, withIntermediateDirectories: true)
        try Data("{".utf8).write(to: unreadable.appendingPathComponent("meeting.json"))
        let library = try store.loadLibrary()
        suite.expect(library.documents.map(\.id) == [document.id] && library.unreadable == 1,
            "one unreadable meeting is reported without hiding the others")
        do {
            _ = try store.loadAll()
            suite.expect(false, "a strict reload still rejects a library containing an unreadable meeting")
        } catch { suite.expect(true, "strict reload fails explicitly when any meeting is unreadable") }
        try FileManager.default.removeItem(at: unreadable)
        let saved = try store.loadAll()
        suite.expect(saved.count == 1 && saved[0].segments == document.segments
            && saved[0].messages == document.messages, "transcript, speakers and chat survive a reload")
        suite.expect(document.transcript == """
            [00:00:01] microphone: Bonjour.
            [00:01:02] Alice: Décision : garder le stockage local.
            """, "transcript export preserves timestamps, source identity and named speakers in time order")
        let attributes = try FileManager.default.attributesOfItem(
            atPath: store.directory(document.id).appendingPathComponent("meeting.json").path)
        suite.expect((attributes[.posixPermissions] as? NSNumber)?.intValue == 0o600,
            "meeting metadata is readable only by the owning account")
        for filename in ["../secret.caf", "/tmp/secret.caf", "invalid.caf", UUID().uuidString + ".mp3"] {
            try MeetingStore.write([MeetingDocument.Chunk(filename: filename, source: .system, offset: 0)],
                to: store.directory(document.id).appendingPathComponent("audio.json"))
            do {
                _ = try store.chunks(document.id)
                suite.expect(false, "invalid audio path must be rejected")
            } catch { suite.expect(true, "invalid audio manifest is rejected before reading audio") }
        }
        try store.delete(document.id)
        suite.expect(try store.loadAll().isEmpty, "deleting a meeting removes its metadata and audio directory")
    }

    private static func summary(_ suite: TestSuite, root: URL) throws {
        var document = MeetingDocument(id: UUID(), title: "Sprint", startedAt: Date(), locale: "fr-FR")
        document.segments = [
            .init(source: .system, start: 5, end: 8, speaker: "Alice", text: "On livre vendredi."),
            .init(source: .microphone, start: 10, end: 12, speaker: "", text: "Je prends la revue."),
        ]
        do {
            _ = try MeetingLocalSummary.requests(material: "", locale: "fr-FR", model: "local")
            suite.expect(false, "an empty transcript must not be summarized")
        } catch { suite.expect(true, "summaries require transcript material") }
        let short = try MeetingLocalSummary.requests(material: document.transcript, locale: "fr-FR", model: "local")
        let body = try JSONSerialization.jsonObject(with: short.requests[0].httpBody!) as? [String: Any]
        let messages = body?["messages"] as? [[String: String]]
        suite.expect(short.final && short.requests.count == 1
            && short.requests[0].url?.host == "127.0.0.1"
            && messages?.first?["content"]?.contains("fr-FR") == true
            && messages?.last?["content"]?.contains(document.transcript) == true,
            "a short meeting is summarized in a single loopback pass in the meeting's language")
        for model in ["", "x:cloud"] {
            do {
                _ = try MeetingLocalSummary.requests(material: document.transcript, locale: "fr-FR", model: model)
                suite.expect(false, "summaries must refuse missing or cloud models")
            } catch { suite.expect(true, "summaries refuse missing or cloud models before any request") }
        }

        let line = "[00:00:01] Alice: " + String(repeating: "é", count: 400)
        let long = Array(repeating: line, count: 120).joined(separator: "\n")
        let parts = MeetingLocalSummary.sections(long)
        suite.expect(parts.count > 1
            && parts.allSatisfy { $0.utf8.count <= MeetingLocalSummary.sectionBytes }
            && parts.joined(separator: "\n") == long,
            "long transcripts split on line boundaries into bounded sections without losing text")
        let giant = String(repeating: "é", count: MeetingLocalSummary.sectionBytes)
        let split = MeetingLocalSummary.sections(giant)
        suite.expect(split.count == 2 && split.joined() == giant
            && split.allSatisfy { $0.utf8.count <= MeetingLocalSummary.sectionBytes },
            "an oversized single line is split at character boundaries")
        let plan = try MeetingLocalSummary.requests(material: long, locale: "fr-FR", model: "local")
        suite.expect(!plan.final && plan.requests.count == parts.count,
            "long meetings are condensed section by section within the context budget")

        suite.expect(document.summary == nil && !document.summaryIsStale && document.exportText == document.transcript,
            "meetings without a summary export only the transcript")
        document.state = .ready
        document.summary = .init(text: "## Décisions\n- Livraison vendredi [00:00:05]", model: "local",
            createdAt: Date(), transcriptDigest: document.transcriptDigest)
        suite.expect(!document.summaryIsStale && document.exportText.contains("Livraison vendredi")
            && document.exportText.hasSuffix(document.transcript + "\n"),
            "exports place the summary before the transcript")
        let store = MeetingStore(root: root)
        try store.save(document)
        suite.expect(try store.loadAll().first?.summary == document.summary, "summaries persist with the meeting")
        document.segments[1].speaker = "Bob"
        suite.expect(document.summaryIsStale, "speaker corrections mark the summary as stale")
        try document.restartTranscription(modelID: MeetingSpeechModel.apple.id)
        suite.expect(document.summary == nil, "restarting transcription discards the derived summary")
        let legacy = try JSONEncoder().encode(MeetingDocument(id: UUID(), title: "Old", startedAt: Date(), locale: "en-US"))
        var object = try JSONSerialization.jsonObject(with: legacy) as! [String: Any]
        object.removeValue(forKey: "summary")
        suite.expect((try? JSONDecoder().decode(MeetingDocument.self,
            from: JSONSerialization.data(withJSONObject: object)))?.summary == nil,
            "meetings saved before summaries still load")
        var longMeeting = MeetingDocument(id: UUID(), title: "Long", startedAt: Date(), locale: "fr-FR")
        longMeeting.state = .ready
        for minute in 0..<60 {
            let text = String(repeating: "Point numéro \(minute). ", count: 20)
            longMeeting.segments.append(MeetingDocument.Segment(source: .system, start: Double(minute * 60),
                end: Double(minute * 60 + 30), speaker: "Alice", text: text))
        }
        let meeting = longMeeting
        let finished = DispatchSemaphore(value: 0)
        nonisolated(unsafe) var calls: [(system: String, bytes: Int)] = []
        nonisolated(unsafe) var outcome: Result<String, Error>?
        Task.detached {
            do {
                let text = try await MeetingLocalSummary.condense(document: meeting, budget: 12_000,
                    progress: { _ in }) { system, material in
                    calls.append((system, material.utf8.count))
                    // The first request overflows, as a small on-device context would.
                    if calls.count == 1 { throw MeetingLocalSummary.SectionTooLarge() }
                    return system.contains("minutes") ? "FINAL" : "- note [00:01:00]"
                }
                outcome = .success(text)
            } catch { outcome = .failure(error) }
            finished.signal()
        }
        suite.expect(finished.wait(timeout: .now() + 10) == .success, "summary condensation completes")
        suite.expect((try? outcome?.get()) == "FINAL"
            && calls.dropFirst().allSatisfy { $0.bytes <= 6_000 }
            && calls.filter({ !$0.system.contains("minutes") }).count > 1
            && calls.last?.system.contains("minutes") == true,
            "an overflowing section halves the budget, then sections are condensed and merged in a final pass")
        let looping = DispatchSemaphore(value: 0)
        nonisolated(unsafe) var refused = false
        Task.detached {
            do {
                _ = try await MeetingLocalSummary.condense(document: meeting, budget: 12_000,
                    progress: { _ in }) { _, material in material + material }
            } catch MeetingError.contextTooLarge { refused = true } catch {}
            looping.signal()
        }
        suite.expect(looping.wait(timeout: .now() + 10) == .success && refused,
            "a model that does not condense fails explicitly instead of looping")
        _ = MeetingAppleSummarizer.status(locale: "fr-FR")
        suite.expect(FeatureStrings.meetingSummary(.fr).message(for: .available) == nil
            && FeatureStrings.meetingSummary(.fr).message(for: .notEnabled) != nil,
            "Apple Intelligence availability is checked without crashing and unavailable states are explained")
        for language in AppLanguage.allCases {
            let text = FeatureStrings.meetingSummary(language)
            suite.expect(!text.tab.isEmpty && !text.generate.isEmpty && !text.explanation.isEmpty
                && TestFormat.parse(text.generatedFormat)?.conversions == ["@"],
                "meeting summary controls are localized for \(language)")
        }
    }

    private static func chat(_ suite: TestSuite) throws {
        var document = MeetingDocument(id: UUID(), title: "Local", startedAt: Date(), locale: "en-US")
        document.segments = [.init(source: .system, start: 12, end: 15, speaker: "Alice", text: "Keep it local.")]
        do {
            _ = try MeetingLocalChat.request(document: document, question: "Q", model: "local")
            suite.expect(false, "partial transcripts must not be presented to the model as complete")
        } catch { suite.expect(true, "local chat requires a completed transcript") }
        document.state = .ready
        let request = try MeetingLocalChat.request(document: document, question: "What was decided?", model: "local:8b")
        let body = try JSONSerialization.jsonObject(with: request.httpBody!) as? [String: Any]
        suite.expect(request.url?.host == "127.0.0.1" && request.url?.port == 11434
            && request.url?.path == "/api/chat" && body?["stream"] as? Bool == false,
            "meeting chat addresses only the fixed loopback endpoint with a non-streaming request")
        let messages = body?["messages"] as? [[String: Any]]
        suite.expect((messages?.first?["content"] as? String)?.contains(document.transcript) == true
            && messages?.last?["content"] as? String == "What was decided?"
            && messages?.allSatisfy({ Set($0.keys) == ["role", "content"] }) == true,
            "local chat receives the complete timestamped transcript and question")
        for model in ["", "  ", "model:cloud"] {
            do {
                _ = try MeetingLocalChat.request(document: document, question: "Q", model: model)
                suite.expect(false, "missing or cloud model must be refused")
            } catch { suite.expect(true, "missing or cloud models are refused before contacting a server") }
        }
        let local = """
            {"details":{"format":"gguf"},"model_info":{"general.architecture":"llama","llama.context_length":32768}}
            """
        try MeetingLocalChat.validateLocalModel(Data(local.utf8))
        for invalid in [
            local.dropLast() + ",\"remote_host\":\"https://cloud.example\"}",
            local.dropLast() + ",\"remote_model\":\"hidden-cloud-alias\"}",
            local.dropLast() + ",\"remote_host\":false}",
            local.replacingOccurrences(of: "32768", with: "8192"),
            "{}",
        ] {
            do {
                try MeetingLocalChat.validateLocalModel(Data(invalid.utf8))
                suite.expect(false, "remote aliases, missing metadata and undersized models must fail closed")
            } catch { suite.expect(true, "only proven-local models with sufficient context are accepted") }
        }
        document.segments = [.init(source: .system, start: 0, end: 1, speaker: "", text: "a")]
        let baseRequest = try MeetingLocalChat.request(document: document, question: "Q", model: "local")
        let baseBody = try JSONSerialization.jsonObject(with: baseRequest.httpBody!) as! [String: Any]
        let baseMessages = baseBody["messages"] as! [[String: String]]
        let baseBytes = baseMessages.reduce(0) { $0 + $1["content"]!.utf8.count }
        document.segments = [.init(source: .system, start: 0, end: 1, speaker: "",
            text: String(repeating: "a", count: MeetingLocalChat.maximumContextBytes - baseBytes + 1))]
        _ = try MeetingLocalChat.request(document: document, question: "Q", model: "local")
        suite.expect(true, "the exact 24,000-byte context budget is accepted")
        document.segments = [.init(source: .system, start: 0, end: 1, speaker: "",
            text: document.segments[0].text + "a")]
        do {
            _ = try MeetingLocalChat.request(document: document, question: "Q", model: "local")
            suite.expect(false, "one byte over the complete input budget must fail")
        } catch { suite.expect(true, "the input budget includes instructions, source labels and question") }
        document.segments = [.init(source: .system, start: 0, end: 1, speaker: "",
            text: String(repeating: "a", count: MeetingLocalChat.maximumContextBytes + 1))]
        do {
            _ = try MeetingLocalChat.request(document: document, question: "Q", model: "local")
            suite.expect(false, "oversized transcripts must not be silently truncated")
        } catch { suite.expect(true, "oversized meeting context reports an explicit error") }
    }

    private static func audio(_ suite: TestSuite, root: URL) async throws {
        let store = MeetingStore(root: root)
        let document = MeetingDocument(id: UUID(), title: "Audio", startedAt: Date(), locale: "en-US")
        try store.save(document)
        let writer = MeetingAudioWriter(folder: store.directory(document.id), start: 100)
        for second in 0..<46 {
            writer.append(try sample(time: 100 + Double(second), channels: 2), source: .system)
            writer.append(try sample(time: 100.25 + Double(second), channels: 1), source: .microphone)
        }
        writer.append(try sample(time: 146, channels: 2, rate: 16_000), source: .system)
        writer.append(try sample(time: 162.25, channels: 1), source: .microphone)
        try await writer.finish()
        let chunks = try store.chunks(document.id)
        let system = chunks.filter { $0.source == .system }
        let microphone = chunks.filter { $0.source == .microphone }
        suite.expect(system.map(\.offset) == [0, 45, 46] && microphone.map(\.offset) == [0.25, 45.25, 62.25],
            "45-second rotation, microphone latency, route sample-rate changes and gaps retain the shared timeline")
        for chunk in chunks {
            let url = store.directory(document.id).appendingPathComponent(chunk.filename)
            let file = try AVAudioFile(forReading: url)
            let duration = Double(file.length) / file.processingFormat.sampleRate
            suite.expect(duration > 0 && duration <= 45,
                "every stored audio chunk is readable and within the offline recognizer's bounded request duration")
            suite.expect(file.processingFormat.channelCount == (chunk.source == .system ? 2 : 1),
                "microphone and system audio remain separate without mixing channels")
            let frame = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 1)!
            try file.read(into: frame, frameCount: 1)
            for channel in 0..<Int(frame.format.channelCount) {
                suite.expectClose(Double(frame.floatChannelData![channel][0]),
                    Double(0.125 + Float(channel) * 0.125),
                    "saved PCM retains amplitude and channel order")
            }
            suite.expect(try MeetingTranscriber.containsSound(url),
                "offline transcription recognizes non-silent audio without using a speech service")
        }
        let silentDocument = MeetingDocument(id: UUID(), title: "Silence", startedAt: Date(), locale: "en-US")
        try store.save(silentDocument)
        let silentWriter = MeetingAudioWriter(folder: store.directory(silentDocument.id), start: 0)
        silentWriter.append(try sample(time: 0, channels: 1, amplitude: 0), source: .microphone)
        try await silentWriter.finish()
        let silentChunk = try store.chunks(silentDocument.id)[0]
        suite.expect(try !MeetingTranscriber.containsSound(
            store.directory(silentDocument.id).appendingPathComponent(silentChunk.filename)),
            "digital silence is skipped without triggering a no-speech recognition failure")
        // Synthetic presence checks, not a speech-quality benchmark. Keep a very
        // quiet sustained signal, but do not send isolated clicks to recognition.
        let presence = root.appendingPathComponent("presence.caf")
        func checkPresence(rate: Double, channels: Int, activeChannel: Int,
                           activeFrames: Range<Int>, amplitude: Float) throws -> Bool {
            let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate,
                channels: AVAudioChannelCount(channels), interleaved: false)!
            do {
                var settings = format.settings
                settings[AVLinearPCMIsNonInterleaved] = false
                let file = try AVAudioFile(forWriting: presence, settings: settings,
                    commonFormat: .pcmFormatFloat32, interleaved: false)
                let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 8192)!
                buffer.frameLength = 8192
                for channel in 0..<channels {
                    for frame in 0..<8192 {
                        buffer.floatChannelData![channel][frame] =
                            channel == activeChannel && activeFrames.contains(frame) ? amplitude : 0
                    }
                }
                try file.write(from: buffer)
            }
            return try MeetingTranscriber.containsSound(presence)
        }
        suite.expect(try !checkPresence(rate: 16_000, channels: 1, activeChannel: 0,
            activeFrames: 4095..<4096, amplitude: 1),
            "a single full-scale click is not enough audio to trigger recognition")
        suite.expect(try checkPresence(rate: 16_000, channels: 2, activeChannel: 1,
            activeFrames: 4000..<4160, amplitude: 0.0002),
            "quiet sound in the second channel survives across the 4096-frame read boundary")
        suite.expect(try !checkPresence(rate: 48_000, channels: 1, activeChannel: 0,
            activeFrames: 0..<479, amplitude: 0.25),
            "the presence duration threshold scales with sample rate")
        suite.expect(try checkPresence(rate: 48_000, channels: 1, activeChannel: 0,
            activeFrames: 0..<480, amplitude: 0.0002),
            "ten milliseconds of quiet audio is retained at 48 kHz")
        let empty = MeetingAudioWriter(folder: store.directory(document.id), start: 0)
        do {
            try await empty.finish()
            suite.expect(false, "an empty recording must not report success")
        } catch { suite.expect(true, "empty recordings fail explicitly") }
        let invalid = MeetingAudioWriter(folder: store.directory(document.id), start: 100)
        invalid.append(try sample(time: 99, channels: 1), source: .microphone)
        do {
            try await invalid.finish()
            suite.expect(false, "invalid timing must not produce a successful recording")
        } catch { suite.expect(true, "invalid source timestamps surface a recording failure") }
    }

    private static func sample(time: Double, channels: AVAudioChannelCount, rate: Double = 8_000,
                               amplitude: Float = 0.125) throws
        -> CMSampleBuffer {
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: rate,
            channels: channels, interleaved: false)!
        let pcm = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(rate))!
        pcm.frameLength = pcm.frameCapacity
        for channel in 0..<Int(channels) {
            for frame in 0..<Int(pcm.frameLength) {
                pcm.floatChannelData![channel][frame] = amplitude + Float(channel) * 0.125
            }
        }
        var timing = CMSampleTimingInfo(duration: CMTime(seconds: 1 / rate, preferredTimescale: 48_000),
            presentationTimeStamp: CMTime(seconds: time, preferredTimescale: 48_000), decodeTimeStamp: .invalid)
        var sample: CMSampleBuffer?
        guard CMSampleBufferCreate(allocator: kCFAllocatorDefault, dataBuffer: nil, dataReady: false,
            makeDataReadyCallback: nil, refcon: nil, formatDescription: format.formatDescription,
            sampleCount: Int(pcm.frameLength), sampleTimingEntryCount: 1, sampleTimingArray: &timing,
            sampleSizeEntryCount: 0, sampleSizeArray: nil, sampleBufferOut: &sample) == noErr,
              let sample,
              CMSampleBufferSetDataBufferFromAudioBufferList(sample, blockBufferAllocator: kCFAllocatorDefault,
                blockBufferMemoryAllocator: kCFAllocatorDefault, flags: 0,
                bufferList: pcm.audioBufferList) == noErr,
              CMSampleBufferSetDataReady(sample) == noErr else { throw MeetingError.audioFormat }
        return sample
    }
}
