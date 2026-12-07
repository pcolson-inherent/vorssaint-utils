// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import AVFoundation
import Speech
import SwiftUI

@MainActor
final class MeetingService: NSObject, ObservableObject {
    static let shared = MeetingService()
    private(set) static weak var existing: MeetingService?

    enum Phase { case idle, starting, recording, stopping, transcribing, chatting }
    @Published private(set) var phase: Phase = .idle
    @Published private(set) var documents: [MeetingDocument] = []
    @Published var selectedID: UUID?
    @Published var errorMessage: String?
    @Published private(set) var progress = ""
    @Published private(set) var visualWindows: [MeetingWindowCapture.Window] = []
    @Published private(set) var refreshingVisualWindows = false
    @Published private(set) var visualStatus: String?
    @Published private(set) var recordingStartedAt: Date?

    private let store = MeetingStore()
    private let transcriber = MeetingTranscriber()
    private var operation: Task<Void, Never>?
    private var terminating = false
    private var visualTask: Task<Void, Never>?
    private var tap: RecorderSystemAudioTap?
    private var microphone: RecorderMicrophoneCapture?
    private var writer: MeetingAudioWriter?
    private var recordingID: UUID?
    private var indicator: NSStatusItem?
    private var window: NSWindow?
    private var observers: [NSObjectProtocol] = []

    var selected: MeetingDocument? { documents.first { $0.id == selectedID } }
    var isBusy: Bool { phase != .idle }
    private var text: MeetingStrings { FeatureStrings.meetings(L10n.shared.language) }

    private override init() {
        super.init()
        Self.existing = self
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: .AVCaptureDeviceWasDisconnected,
            object: nil, queue: .main) { [weak self] notification in
                guard let device = notification.object as? AVCaptureDevice,
                      device.hasMediaType(.audio) else { return }
                Task { @MainActor in
                    guard let self, self.phase == .recording else { return }
                    self.stop(issue: self.text.interrupted)
                }
            })
        observers.append(NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.interruptActiveWork() }
            })
        observers.append(DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.interruptActiveWork() }
            })
        observers.append(NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.sessionDidResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.interruptActiveWork() }
            })
    }

    func syncWithPreferences() {
        guard !AppFeature.meetingNotes.isAvailable else { return }
        MeetingModelManager.existing?.cancel()
        visualTask?.cancel()
        if phase == .recording { stop() }
        else { operation?.cancel(); transcriber.cancel() }
        window?.close()
    }

    func show() {
        guard AppFeature.meetingNotes.isAvailable else { return }
        refreshDocuments()
        if window == nil {
            window = makeWindow()
        }
        window?.title = text.title
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func refreshDocuments() {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle else { return }
        do {
            let library = try store.loadLibrary()
            documents = library.documents
            for index in documents.indices where documents[index].state == .recording {
                documents[index].state = .recorded
                documents[index].captureIssue = text.interrupted
                try store.save(documents[index])
            }
            if selected == nil { selectedID = documents.first?.id }
            if library.unreadable > 0 { report(CocoaError(.fileReadCorruptFile)) }
        } catch { report(error) }
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1000, height: 760),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        let host = NSHostingController(rootView: MeetingView())
        // Keep the split view's transient minimum from resizing the native window.
        host.sizingOptions = []
        window.contentViewController = host
        let minimumContent = window.contentRect(forFrameRect: NSRect(
            origin: .zero, size: NSSize(width: 780, height: 640))).size
        NSLayoutConstraint.activate([
            host.view.widthAnchor.constraint(greaterThanOrEqualToConstant: minimumContent.width),
            host.view.heightAnchor.constraint(greaterThanOrEqualToConstant: minimumContent.height),
        ])
        window.minSize = NSSize(width: 780, height: 640)
        window.contentMinSize = minimumContent
        window.setContentSize(NSSize(width: 1000, height: 760))
        window.center()
        return window
    }

    func refreshVisualWindows() async {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle, !refreshingVisualWindows else { return }
        refreshingVisualWindows = true
        defer { refreshingVisualWindows = false }
        do {
            if !CGPreflightScreenCaptureAccess() { Permissions.shared.requestScreenRecording() }
            let windows = try await MeetingWindowCapture.windows()
            try Task.checkCancellation()
            guard AppFeature.meetingNotes.isAvailable, phase == .idle else { return }
            visualWindows = windows
            errorMessage = nil
        } catch {
            visualWindows = []
            if !(error is CancellationError) { report(error) }
        }
    }

    func record(title: String, locale: String, transcriptionModelID: String = MeetingSpeechModel.apple.id,
                selectedWindow: MeetingWindowCapture.Window? = nil,
                visualWindow: MeetingWindowCapture.Window? = nil,
                borderColor: MeetingVisualEvidence.BorderColor = .automatic) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle else { return }
        phase = .starting
        errorMessage = nil
        operation = Task { [self] in
            do {
                guard #available(macOS 14.4, *) else { throw MeetingError.unsupported }
                _ = try MeetingSpeechModel.find(transcriptionModelID)
                let granted = await AVCaptureDevice.requestAccess(for: .audio)
                try Task.checkCancellation()
                guard granted else { throw MeetingError.microphone }
                guard AppFeature.meetingNotes.isAvailable else { throw CancellationError() }
                var document = MeetingDocument(id: UUID(),
                    title: MeetingWindowCapture.meetingTitle(manual: title,
                        window: selectedWindow ?? visualWindow, fallback: text.title),
                    startedAt: Date(), locale: locale)
                try document.selectTranscriptionModel(transcriptionModelID)
                if visualWindow != nil { document.visualObservations = [] }
                try store.save(document)
                documents.insert(document, at: 0)
                selectedID = document.id
                recordingID = document.id
                guard let tap = await RecorderSystemAudioTap.make(hearing: nil) else {
                    throw MeetingError.systemAudio
                }
                guard !terminating else { await tap.stop(); return }
                self.tap = tap
                try Task.checkCancellation()
                let clock = CMClockGetHostTimeClock()
                let start = CMClockGetTime(clock).seconds
                let captureStartedAt = Date()
                let writer = MeetingAudioWriter(folder: store.directory(document.id), start: start)
                self.writer = writer
                writer.onFailure = { [weak self, id = document.id] error in
                    Task { @MainActor in
                        guard let self, self.recordingID == id else { return }
                        self.stop(issue: self.describe(error))
                    }
                }
                tap.onSample = { writer.append($0, source: .system) }
                tap.onReaderLost = { [weak self, id = document.id] in
                    Task { @MainActor in
                        guard let self, self.recordingID == id else { return }
                        self.stop(issue: self.text.interrupted)
                    }
                }
                guard await tap.start(synchronizingTo: clock) else { throw MeetingError.systemAudio }
                try Task.checkCancellation()
                let microphone = RecorderMicrophoneCapture()
                self.microphone = microphone
                microphone.onSample = { writer.append($0, source: .microphone) }
                guard await microphone.start(synchronizingTo: clock) else { throw MeetingError.microphone }
                try Task.checkCancellation()
                recordingStartedAt = captureStartedAt
                phase = .recording
                showIndicator()
                if let visualWindow {
                    startVisualCapture(window: visualWindow, color: borderColor,
                                       documentID: document.id, start: start)
                }
            } catch {
                await finishRecording(issue: error is CancellationError ? text.interrupted : describe(error))
                if !(error is CancellationError) { report(error) }
            }
        }
    }

    private func interruptActiveWork() {
        switch phase {
        case .recording, .starting, .stopping:
            stop(issue: text.interrupted)
        case .transcribing, .chatting:
            cancelWork()
        case .idle:
            break
        }
    }

    func stop(issue: String? = nil, transcribeAfterwards: Bool = false) {
        visualTask?.cancel()
        if phase == .starting { operation?.cancel(); return }
        if phase == .stopping, issue != nil { operation?.cancel(); return }
        guard phase == .recording else { return }
        phase = .stopping
        operation = Task {
            let completedID = await finishRecording(issue: issue)
            guard transcribeAfterwards, issue == nil, !Task.isCancelled,
                  AppFeature.meetingNotes.isAvailable, let completedID,
                  selectedID == completedID else { return }
            transcribeSelected()
        }
    }

    @discardableResult
    private func finishRecording(issue: String?) async -> UUID? {
        guard !terminating else { return nil }
        visualTask?.cancel()
        let visualWork = visualTask
        phase = .stopping
        if let visualWork { _ = await visualWork.value }
        guard !terminating else { return nil }
        visualTask = nil
        visualStatus = nil
        await microphone?.stop()
        guard !terminating else { return nil }
        await tap?.stop()
        guard !terminating else { return nil }
        var issue = issue
        var completedID: UUID?
        var audioSaved = writer != nil
        do { try await writer?.finish() }
        catch { audioSaved = false; issue = describe(error) }
        guard !terminating else { return nil }
        if Task.isCancelled, issue == nil { issue = text.interrupted }
        if issue == nil, tap?.heardSound == false { issue = text.noSystemSound }
        if let id = recordingID, let index = documents.firstIndex(where: { $0.id == id }) {
            documents[index].state = .recorded
            documents[index].captureIssue = issue
            do {
                try store.save(documents[index])
                if audioSaved { completedID = id }
            } catch { issue = describe(error); report(error) }
        }
        microphone = nil
        tap = nil
        writer = nil
        recordingID = nil
        recordingStartedAt = nil
        if let indicator { NSStatusBar.system.removeStatusItem(indicator) }
        indicator = nil
        phase = .idle
        if let issue { errorMessage = issue }
        return completedID
    }

    func prepareForTermination(_ completion: @escaping () -> Void) {
        // Transfer ownership before cancelling: suspended ordinary work must not
        // publish another save or reopen the idle interface during termination.
        terminating = true
        MeetingModelManager.existing?.cancel()
        visualTask?.cancel()
        visualTask = nil
        visualStatus = nil
        operation?.cancel()
        let transcriptionWork = transcriber.cancel()
        let microphone = microphone
        let tap = tap
        let writer = writer
        let store = store
        var document = recordingID.flatMap { id in documents.first { $0.id == id } }
        // The snapshot already includes every committed visual observation.
        // Visual work checks cancellation on the main actor before committing;
        // do not await it here (terminateLater may block that executor).
        let interrupted = text.interrupted
        let noSystemSound = text.noSystemSound
        phase = .stopping
        // AppKit can wait for terminateLater inside a main-queue modal loop.
        // Audio teardown must not need the main actor executor to make progress.
        Task.detached {
            if let transcriptionWork { _ = await transcriptionWork.result }
            await microphone?.stop()
            await tap?.stop()
            var failure: Error?
            do { try await writer?.finish() }
            catch { failure = error }
            if document != nil {
                document?.state = .recorded
                document?.captureIssue = failure == nil
                    ? (tap?.heardSound == false ? noSystemSound : nil) : interrupted
                do {
                    if let document { try store.save(document) }
                } catch { failure = error }
            }
            let result = failure
            RunLoop.main.perform(inModes: [.default, .modalPanel]) { [self] in
                MainActor.assumeIsolated {
                    if let result { report(result) }
                    self.microphone = nil
                    self.tap = nil
                    self.writer = nil
                    recordingID = nil
                    recordingStartedAt = nil
                    if let indicator { NSStatusBar.system.removeStatusItem(indicator) }
                    indicator = nil
                    completion()
                }
            }
        }
    }

    func transcribeSelected() {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle, let document = selected,
              document.state != .recording else { return }
        phase = .transcribing
        errorMessage = nil
        operation = Task {
            do {
                let model = try MeetingSpeechModel.find(document.effectiveTranscriptionModelID)
                let models = MeetingModelManager.shared
                try models.acquire(model)
                defer { models.release() }
                let modelURL: URL?
                let executable: String?
                if model == .apple {
                    let status = await withCheckedContinuation { continuation in
                        SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
                    }
                    guard status == .authorized else { throw MeetingError.speechPermission }
                    modelURL = nil
                    executable = nil
                } else {
                    guard let binary = MeetingWhisperTranscriber.executable else {
                        throw MeetingError.whisperUnavailable
                    }
                    executable = binary
                    modelURL = try await models.store.verifiedURL(for: model)
                }
                try Task.checkCancellation()
                let chunks = try store.chunks(document.id)
                guard !chunks.isEmpty else { throw MeetingError.noAudio }
                for (offset, chunk) in chunks.enumerated() {
                    try Task.checkCancellation()
                    guard AppFeature.meetingNotes.isAvailable else { throw CancellationError() }
                    progress = "\(offset + 1) / \(chunks.count)"
                    guard let index = documents.firstIndex(where: { $0.id == document.id }) else {
                        throw CocoaError(.fileNoSuchFile)
                    }
                    if documents[index].transcribedChunks.contains(chunk.filename) { continue }
                    let segments = try await transcriber.transcribe(
                        store.directory(document.id).appendingPathComponent(chunk.filename),
                        chunk: chunk, locale: document.locale,
                        whisperModel: modelURL, whisperExecutable: executable)
                    try Task.checkCancellation()
                    documents[index].segments += segments
                    documents[index].segments.sort { $0.start < $1.start }
                    documents[index].transcribedChunks.append(chunk.filename)
                    try store.save(documents[index])
                }
                if let index = documents.firstIndex(where: { $0.id == document.id }) {
                    documents[index].state = .ready
                    try store.save(documents[index])
                    if documents[index].segments.isEmpty { throw MeetingError.emptyTranscript }
                }
            } catch {
                if !(error is CancellationError) { report(error) }
            }
            guard !terminating else { return }
            progress = ""
            phase = .idle
        }
    }

    func ask(_ question: String, model: String) {
        let question = question.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              !question.isEmpty, let document = selected, document.state == .ready else { return }
        phase = .chatting
        errorMessage = nil
        operation = Task {
            do {
                let answer = try await MeetingLocalChat.answer(document: document, question: question, model: model)
                try Task.checkCancellation()
                guard AppFeature.meetingNotes.isAvailable,
                      let index = documents.firstIndex(where: { $0.id == document.id })
                else { throw CancellationError() }
                documents[index].messages += [
                    .init(role: "user", content: question), .init(role: "assistant", content: answer),
                ]
                try store.save(documents[index])
            } catch {
                if !(error is CancellationError) { report(error) }
            }

            guard !terminating else { return }
            phase = .idle
        }
    }

    func summarize(engine: MeetingSummaryEngine, model: String) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle, let document = selected,
              document.state == .ready, !document.segments.isEmpty else { return }
        phase = .chatting
        errorMessage = nil
        let label = FeatureStrings.meetingSummary(L10n.shared.language).generating
        progress = label
        operation = Task {
            do {
                let report: (MeetingLocalSummary.Progress) async -> Void = { [weak self] step in
                    await MainActor.run {
                        self?.progress = step.steps > 1 ? "\(label) \(step.step) / \(step.steps)" : label
                    }
                }
                let text = switch engine {
                case .apple: try await MeetingAppleSummarizer.summarize(document: document, progress: report)
                case .ollama: try await MeetingLocalSummary.summarize(document: document, model: model, progress: report)
                }
                try Task.checkCancellation()
                guard AppFeature.meetingNotes.isAvailable,
                      let index = documents.firstIndex(where: { $0.id == document.id })
                else { throw CancellationError() }
                documents[index].summary = .init(text: text,
                    model: engine == .apple ? "Apple Intelligence" : model.trimmingCharacters(in: .whitespacesAndNewlines),
                    createdAt: Date(), transcriptDigest: document.transcriptDigest)
                try store.save(documents[index])
            } catch {
                if !(error is CancellationError) { report(error) }
            }
            guard !terminating else { return }
            progress = ""
            phase = .idle
        }
    }

    func selectTranscriptionModel(_ id: String, restarting: Bool = false) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              let index = documents.firstIndex(where: { $0.id == selectedID }) else { return }
        do {
            _ = try MeetingSpeechModel.find(id)
            var document = documents[index]
            if restarting {
                try document.restartTranscription(modelID: id)
            } else { try document.selectTranscriptionModel(id) }
            try store.save(document)
            documents[index] = document
            errorMessage = nil
        } catch { report(error) }
    }

    func cancelWork() {
        guard phase == .transcribing || phase == .chatting else { return }
        operation?.cancel()
        transcriber.cancel()
    }

    func setSpeaker(_ speaker: String, segmentID: UUID) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              let index = documents.firstIndex(where: { $0.id == selectedID }),
              let segment = documents[index].segments.firstIndex(where: { $0.id == segmentID })
        else { return }
        documents[index].segments[segment].speaker = speaker
        do { try store.save(documents[index]) }
        catch { report(error) }
    }

    func confirmVisualSpeaker(segmentID: UUID) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              let index = documents.firstIndex(where: { $0.id == selectedID })
        else { return }
        do {
            try documents[index].confirmVisualSpeaker(segmentID: segmentID)
            try store.save(documents[index])
        } catch { report(error) }
    }

    func dismissVisualSpeaker(segmentID: UUID) {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              let index = documents.firstIndex(where: { $0.id == selectedID }),
              let segment = documents[index].segments.firstIndex(where: { $0.id == segmentID })
        else { return }
        documents[index].segments[segment].visualSuggestionDismissed = true
        do { try store.save(documents[index]) }
        catch { report(error) }
    }

    private func startVisualCapture(window: MeetingWindowCapture.Window,
                                    color: MeetingVisualEvidence.BorderColor,
                                    documentID: UUID, start: TimeInterval) {
        visualTask?.cancel()
        visualStatus = text.busy
        visualTask = Task { [weak self] in
            var unsaved = 0
            var failures = 0
            while !Task.isCancelled {
                guard let self, self.phase == .recording,
                      AppFeature.meetingNotes.isAvailable, self.recordingID == documentID else { return }
                let began = CMClockGetTime(CMClockGetHostTimeClock()).seconds
                let labels = FeatureStrings.meetingVisuals(L10n.shared.language)
                do {
                    // One bounded attempt per second. A failed, slow or stuck frame is
                    // skipped, never fatal: the gap it leaves already prevents a
                    // suggestion across it, and the next frame retries.
                    let observation = try await MeetingWindowCapture.withTimeout(3) {
                        let frame = try await MeetingWindowCapture.capture(window, start: start)
                        return try autoreleasepool {
                            let result = try MeetingVisualEvidence.analyze(frame.image, color: color)
                            return MeetingVisualEvidence.Observation(time: frame.time, names: result.names,
                                uncertainty: frame.uncertainty, tiles: result.tiles)
                        }
                    }
                    try Task.checkCancellation()
                    guard self.phase == .recording, self.recordingID == documentID,
                          let index = self.documents.firstIndex(where: { $0.id == documentID })
                    else { return }
                    failures = 0
                    self.documents[index].visualObservations?.append(observation)
                    let lag = CMClockGetTime(CMClockGetHostTimeClock()).seconds - start - observation.time
                    if observation.uncertainty <= 0.4, lag <= 2, let name = observation.names.first {
                        self.visualStatus = String(format: labels.suggestionFormat, name)
                    } else { self.visualStatus = labels.waiting }
                    unsaved += 1
                    if unsaved >= 20 {
                        try? self.store.save(self.documents[index])
                        unsaved = 0
                    }
                } catch {
                    if Task.isCancelled || error is CancellationError { return }
                    guard self.phase == .recording, self.recordingID == documentID,
                          let index = self.documents.firstIndex(where: { $0.id == documentID })
                    else { return }
                    failures += 1
                    self.visualStatus = labels.unavailable
                    // Persist one explanation once captures keep failing; keep retrying,
                    // since a hidden or minimized window often comes back.
                    if failures == 5, self.documents[index].visualIssue == nil {
                        self.documents[index].visualIssue = self.describe(error)
                        try? self.store.save(self.documents[index])
                    }
                }
                let elapsed = CMClockGetTime(CMClockGetHostTimeClock()).seconds - began
                try? await Task.sleep(nanoseconds: UInt64(max(0.05, 1 - elapsed) * 1_000_000_000))
            }
        }
    }

    func applyVisualSuggestions() {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle,
              let index = documents.firstIndex(where: { $0.id == selectedID }) else { return }
        guard documents[index].applyVisualSuggestions() > 0 else { return }
        do { try store.save(documents[index]) }
        catch { report(error) }
    }

    func deleteSelected() {
        guard AppFeature.meetingNotes.isAvailable, phase == .idle, let id = selectedID else { return }
        do {
            try store.delete(id)
            documents.removeAll { $0.id == id }
            selectedID = documents.first?.id
        } catch { report(error) }
    }

    func revealSelected() {
        guard AppFeature.meetingNotes.isAvailable, let id = selectedID else { return }
        NSWorkspace.shared.activateFileViewerSelecting([store.directory(id)])
    }

    func exportSelected() {
        guard AppFeature.meetingNotes.isAvailable, let document = selected else { return }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText]
        panel.nameFieldStringValue = "meeting-\(document.id.uuidString).txt"
        panel.begin { [weak self] result in
            guard result == .OK, let url = panel.url else { return }
            do { try document.exportText.write(to: url, atomically: true, encoding: .utf8) }
            catch { self?.report(error) }
        }
    }

    private func showIndicator() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "record.circle.fill",
            accessibilityDescription: FeatureStrings.meetingFlow(L10n.shared.language).recording)
        item.button?.contentTintColor = .systemRed
        item.button?.toolTip = text.title
        let menu = NSMenu()
        let open = NSMenuItem(title: text.open, action: #selector(openFromMenu), keyEquivalent: "")
        open.target = self
        menu.addItem(open)
        let stop = NSMenuItem(title: FeatureStrings.meetingFlow(L10n.shared.language).stopAndTranscribe,
            action: #selector(stopFromMenu), keyEquivalent: "")
        stop.target = self
        menu.addItem(stop)
        item.menu = menu
        indicator = item
    }

    @objc private func openFromMenu() { show() }
    @objc private func stopFromMenu() {
        stop(transcribeAfterwards: true)
    }

    private func describe(_ error: Error) -> String {
        switch error {
        case MeetingError.unsupported: return text.unsupported
        case MeetingError.offlineUnavailable, MeetingError.speechPermission: return text.offline
        case MeetingError.systemAudio: return text.noSystemSound
        case MeetingError.noAudio: return text.noSystemSound
        case MeetingError.microphone:
            return FeatureStrings.recorder(L10n.shared.language).microphonePermissionExplain
        case MeetingError.speechTimeout:
            return String(format: text.failureFormat, URLError(.timedOut).localizedDescription)
        case MeetingError.emptyTranscript:
            return FeatureStrings.meetingFlow(L10n.shared.language).noSpeech
        case MeetingError.visualPermission:
            return FeatureStrings.meetingVisuals(L10n.shared.language).permission
        case MeetingError.visualCapture, MeetingError.visualTimeout:
            return FeatureStrings.meetingVisuals(L10n.shared.language).unavailable
        case MeetingError.visualSuggestionUnavailable:
            return FeatureStrings.meetingVisuals(L10n.shared.language).waiting
        case MeetingError.speechModelUnavailable, MeetingError.modelIntegrity, MeetingError.speechModelBusy,
             MeetingError.modelLocked, MeetingError.whisperUnavailable, MeetingError.whisperFailed:
            return MeetingModelManager.describe(error)
        case MeetingError.appleIntelligenceUnavailable:
            let summary = FeatureStrings.meetingSummary(L10n.shared.language)
            return summary.message(for: MeetingAppleSummarizer.status(locale: selected?.locale ?? "")) ?? summary.appleNotReady
        case MeetingError.appleIntelligenceRefused:
            return FeatureStrings.meetingSummary(L10n.shared.language).appleRefused
        case MeetingError.contextTooLarge: return text.contextLimit
        case MeetingError.modelRequired, MeetingError.remoteModel: return text.localModel
        default: return String(format: text.failureFormat,
            "\(error) — \((error as NSError).localizedDescription)")
        }
    }

    private func report(_ error: Error) { errorMessage = describe(error) }
}
