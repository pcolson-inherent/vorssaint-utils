// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Foundation

enum MeetingFlowTests {
    enum AppFeature {
        static var meetingNotes = Gate()
        struct Gate { var isAvailable = true }
    }

    @MainActor final class AudioSource {
        var stops = 0
        var heardSound = true
        func stop() async { stops += 1 }
    }

    @MainActor final class Writer {
        var finishes = 0
        var fails = false
        var holds = false
        var pending: CheckedContinuation<Void, Never>?
        func finish() async throws {
            finishes += 1
            if holds { await withCheckedContinuation { pending = $0 } }
            if fails { throw CocoaError(.fileWriteUnknown) }
        }
        func resume() { let continuation = pending; pending = nil; continuation?.resume() }
    }

    @MainActor final class Store {
        var saved: [MeetingDocument] = []
        var loaded: [MeetingDocument] = []
        var loads = 0
        var fails = false
        var onSave: (() -> Void)?
        func loadLibrary() throws -> (documents: [MeetingDocument], unreadable: Int) {
            loads += 1
            if fails { throw CocoaError(.fileReadUnknown) }
            return (loaded, 0)
        }
        func loadAll() throws -> [MeetingDocument] {
            try loadLibrary().documents
        }
        func save(_ document: MeetingDocument) throws {
            if fails { throw CocoaError(.fileWriteUnknown) }
            saved.append(document)
            onSave?()
        }
    }

    @MainActor class Fixture {
        enum Phase { case idle, starting, recording, stopping, transcribing, chatting }
        var phase = Phase.recording
        var visualTask: Task<Void, Never>?
        var operation: Task<Void, Never>?
        var visualStatus: String? = "Observed name"
        var microphone: AudioSource? = AudioSource()
        var tap: AudioSource? = AudioSource()
        var writer: Writer? = Writer()
        var store = Store()
        var recordingID: UUID?
        var recordingStartedAt: Date? = Date()
        var selectedID: UUID?
        var documents: [MeetingDocument]
        var selected: MeetingDocument? { documents.first { $0.id == selectedID } }
        var indicator: NSStatusItem?
        var errorMessage: String?
        let text = FeatureStrings.meetings(.enUS)
        var transcriptions = 0
        var transcribedAfterCleanup = false
        var cancellations = 0

        init() {
            let document = MeetingDocument(id: UUID(), title: "Synthetic meeting", startedAt: Date(), locale: "fr-FR")
            documents = [document]
            selectedID = document.id
            recordingID = document.id
        }
        func describe(_ error: Error) -> String { error.localizedDescription }
        func report(_ error: Error) { errorMessage = describe(error) }
        func cancelWork() {
            cancellations += 1
            operation?.cancel()
        }
        func transcribeSelected() {
            transcriptions += 1
            transcribedAfterCleanup = microphone == nil && tap == nil && writer == nil
                && recordingID == nil && recordingStartedAt == nil && store.saved.count == 1
            phase = .transcribing
        }
    }

    static func run(_ suite: TestSuite) {
        preferences(suite)
        var finished = false
        Task { @MainActor in await lifecycle(suite); finished = true }
        let deadline = Date().addingTimeInterval(10)
        while !finished && Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.005))
        }
        suite.expect(finished, "production meeting stop/finish lifecycle fixtures complete")
    }

    private static func preferences(_ suite: TestSuite) {
        let name = "vorss.tests.meetings.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.register(defaults: [
            DefaultsKey.meetingSpokenLocale: Defaults.registeredDefaults[DefaultsKey.meetingSpokenLocale]!,
            DefaultsKey.meetingTranscriptionModel: Defaults.registeredDefaults[DefaultsKey.meetingTranscriptionModel]!,
        ])
        suite.expect(defaults.string(forKey: DefaultsKey.meetingTranscriptionModel) == MeetingSpeechModel.apple.id
            && defaults.string(forKey: DefaultsKey.meetingSpokenLocale)?.isEmpty == false,
            "first use has a system language and Apple Speech without requesting a download")
        defaults.set("fr-FR", forKey: DefaultsKey.meetingSpokenLocale)
        defaults.set("whisper-turbo", forKey: DefaultsKey.meetingTranscriptionModel)
        let reopened = UserDefaults(suiteName: name)!
        suite.expect(reopened.string(forKey: DefaultsKey.meetingSpokenLocale) == "fr-FR"
            && reopened.string(forKey: DefaultsKey.meetingTranscriptionModel) == "whisper-turbo",
            "language and model survive reopening without remembering participant consent")
        let portable = SettingsBackupSupport.exportKeys()
        suite.expect(portable.contains(DefaultsKey.meetingSpokenLocale)
            && portable.contains(DefaultsKey.meetingTranscriptionModel)
            && !portable.contains(where: {
                $0.hasPrefix("meeting") && ($0.localizedCaseInsensitiveContains("consent")
                    || $0.localizedCaseInsensitiveContains("window"))
            }), "only safe meeting preferences travel, not consent or a capture-window identity")
        for language in AppLanguage.allCases {
            let text = FeatureStrings.meetingFlow(language)
            suite.expect([text.start, text.consentNotice, text.optionalTitle, text.options, text.sessionOptions,
                text.starting, text.saving, text.recording, text.transcribing, text.afterStop,
                text.empty, text.noSpeech, text.stopAndTranscribe, text.recent, text.audioOnly]
                .allSatisfy { !$0.isEmpty },
                "simplified flow, consent, recording states and offline-transcription timing are localized for \(language)")
        }
    }

    @MainActor private static func lifecycle(_ suite: TestSuite) async {
        AppFeature.meetingNotes.isAvailable = true
        defer { AppFeature.meetingNotes.isAvailable = true }
        for phase in [Fixture.Phase.starting, .recording, .stopping, .transcribing, .chatting] {
            let active = Service()
            active.phase = phase
            let selectedID = active.selectedID
            active.refreshDocuments()
            suite.expect(active.store.loads == 0 && active.selectedID == selectedID
                && active.documents.first?.state == .recording,
                "opening the menu or full window during \(phase) cannot reload or recover an active meeting")
        }
        let disabledLibrary = Service()
        disabledLibrary.phase = .idle
        AppFeature.meetingNotes.isAvailable = false
        disabledLibrary.refreshDocuments()
        suite.expect(disabledLibrary.store.loads == 0, "a disabled module cannot load meeting data")
        AppFeature.meetingNotes.isAvailable = true
        let library = Service()
        library.phase = .idle
        let retained = library.documents[0]
        library.store.loaded = [retained]
        library.selectedID = nil
        library.refreshDocuments()
        suite.expect(library.store.loads == 1 && library.selectedID == retained.id
            && library.documents[0].state == .recorded && library.store.saved.count == 1
            && library.documents[0].captureIssue != nil,
            "opening an idle menu loads and recovers interrupted audio without starting capture")
        let unreadable = Service()
        unreadable.phase = .idle
        unreadable.store.fails = true
        unreadable.refreshDocuments()
        suite.expect(unreadable.errorMessage != nil, "menu library failures are surfaced explicitly")
        for phase in [Fixture.Phase.transcribing, .chatting] {
            let interrupted = Service()
            interrupted.phase = phase
            interrupted.interruptActiveWork()
            suite.expect(interrupted.cancellations == 1,
                "lock, sleep and session changes cancel \(phase) instead of leaving it running")
        }
        let lockedRecording = Service()
        lockedRecording.interruptActiveWork()
        suite.expect(lockedRecording.phase == .stopping,
            "lock, sleep and session changes during recording still finalize audio")
        func waitFor(_ predicate: () -> Bool) async -> Bool {
            for _ in 0..<500 {
                if predicate() { return true }
                try? await Task.sleep(for: .milliseconds(1))
            }
            return predicate()
        }

        let normal = Service()
        let microphone = normal.microphone!, tap = normal.tap!, writer = normal.writer!
        normal.stop(transcribeAfterwards: true)
        suite.expect(normal.phase == .stopping, "stop immediately acknowledges the click with finalization state")
        let completed = await waitFor { normal.phase == .transcribing }
        suite.expect(completed && normal.transcriptions == 1 && normal.transcribedAfterCleanup
            && microphone.stops == 1 && tap.stops == 1 && writer.finishes == 1
            && normal.documents[0].state == .recorded && normal.visualStatus == nil,
            "one explicit stop saves both tracks and metadata, releases capture, then starts transcription once")

        let manual = Service()
        manual.documents[0].visualObservations = [
            .init(time: 1, names: ["Alice"], uncertainty: 0.1),
        ]
        manual.stop()
        let stopped = await waitFor { manual.phase == .idle }
        suite.expect(stopped && manual.transcriptions == 0 && manual.store.saved.count == 1
            && manual.store.saved[0].visualObservations?.first?.names == ["Alice"],
            "plain lifecycle stop persists the latest visual observations without requesting recognition")

        let visual = Service()
        var releaseVisual: CheckedContinuation<Void, Never>?
        visual.visualTask = Task { await withCheckedContinuation { releaseVisual = $0 } }
        guard await waitFor({ releaseVisual != nil }) else {
            suite.expect(false, "visual fixture reaches its controlled suspension"); return
        }
        visual.stop()
        await Task.yield()
        suite.expect(visual.store.saved.isEmpty && visual.microphone?.stops == 0,
            "normal finalization waits for cancelled visual work before saving")
        releaseVisual?.resume()
        _ = await waitFor { visual.phase == .idle }
        suite.expect(visual.store.saved.count == 1 && visual.visualTask == nil,
            "normal finalization saves once after visual work drains")

        let takeover = Service()
        let takeoverWriter = takeover.writer!
        takeoverWriter.holds = true
        takeover.stop(transcribeAfterwards: true)
        guard await waitFor({ takeoverWriter.pending != nil }) else {
            suite.expect(false, "termination takeover fixture reaches finalization"); return
        }
        // Termination owns detached teardown and the metadata snapshot from here.
        takeover.terminating = true
        takeover.operation?.cancel()
        takeoverWriter.resume()
        await takeover.operation?.value
        suite.expect(takeover.store.saved.isEmpty && takeover.phase == .stopping
            && takeover.transcriptions == 0 && takeover.recordingID != nil,
            "a suspended ordinary finish cannot save or clear termination-owned state")
        let ignoredFinish = await takeover.finishRecording(issue: nil)
        suite.expect(ignoredFinish == nil && takeoverWriter.finishes == 1,
            "cancelled startup cannot begin a second finalization after termination takes ownership")

        let menu = Service()
        menu.stopFromMenu()
        let menuCompleted = await waitFor { menu.phase == .transcribing }
        suite.expect(menuCompleted && menu.transcriptions == 1 && menu.transcribedAfterCleanup,
            "the menu-bar action follows the same explicit stop-and-transcribe path as the window")

        let interrupted = Service()
        interrupted.stop(issue: interrupted.text.interrupted, transcribeAfterwards: true)
        _ = await waitFor { interrupted.phase == .idle }
        suite.expect(interrupted.transcriptions == 0 && interrupted.documents[0].captureIssue != nil,
            "an interruption never silently chains into transcription")

        let failedWriter = Service()
        failedWriter.writer?.fails = true
        failedWriter.stop(transcribeAfterwards: true)
        _ = await waitFor { failedWriter.phase == .idle }
        suite.expect(failedWriter.transcriptions == 0 && failedWriter.errorMessage != nil,
            "an audio finalization failure is visible and cannot start automatic transcription")

        let failedSave = Service()
        failedSave.store.fails = true
        failedSave.stop(transcribeAfterwards: true)
        _ = await waitFor { failedSave.phase == .idle }
        suite.expect(failedSave.transcriptions == 0 && failedSave.errorMessage != nil,
            "a metadata save failure is visible and cannot be treated as a completed recording")

        let disabled = Service()
        AppFeature.meetingNotes.isAvailable = false
        disabled.stop(transcribeAfterwards: true)
        _ = await waitFor { disabled.phase == .idle }
        suite.expect(disabled.transcriptions == 0 && disabled.store.saved.count == 1,
            "disabling the feature retains audio without starting new work")
        AppFeature.meetingNotes.isAvailable = true

        let cancelled = Service()
        let delayed = cancelled.writer!
        delayed.holds = true
        cancelled.stop(transcribeAfterwards: true)
        guard await waitFor({ delayed.pending != nil }) else {
            suite.expect(false, "finalization reaches its controlled suspension"); return
        }
        cancelled.stop(issue: cancelled.text.interrupted)
        delayed.resume()
        _ = await waitFor { cancelled.phase == .idle }
        suite.expect(cancelled.transcriptions == 0 && cancelled.store.saved.count == 1
            && cancelled.store.saved[0].captureIssue == cancelled.text.interrupted,
            "lock/sleep/session interruption during finalization cancels the queued transcription, not audio saving")

        let changed = Service()
        changed.store.onSave = { [weak changed] in changed?.selectedID = UUID() }
        changed.stop(transcribeAfterwards: true)
        _ = await waitFor { changed.phase == .idle }
        suite.expect(changed.transcriptions == 0, "automatic processing never switches to another selected meeting")

        let duplicate = Service()
        let held = duplicate.writer!
        held.holds = true
        duplicate.stop(transcribeAfterwards: true)
        guard await waitFor({ held.pending != nil }) else {
            suite.expect(false, "duplicate-stop fixture reaches finalization"); return
        }
        duplicate.stop(transcribeAfterwards: true)
        held.resume()
        _ = await waitFor { duplicate.phase == .transcribing }
        suite.expect(duplicate.transcriptions == 1 && held.finishes == 1,
            "repeated stop actions do not duplicate finalization or transcription")

        let starting = Service()
        starting.phase = .starting
        starting.operation = Task { try? await Task.sleep(for: .seconds(30)) }
        starting.stop(transcribeAfterwards: true)
        suite.expect(starting.operation?.isCancelled == true && starting.transcriptions == 0,
            "cancelling startup cannot be mistaken for a completed meeting")
    }
}
