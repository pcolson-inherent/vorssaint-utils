// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import SwiftUI

enum MeetingWindowLayoutTests {
    final class MeetingService: ObservableObject {
        typealias MeetingView = MeetingWindowLayoutTests.MeetingView
        static let shared = MeetingService()
        enum Phase { case idle, starting, recording, stopping, transcribing, chatting }
        @Published var phase = Phase.idle
        @Published var documents: [MeetingDocument] = []
        @Published var selectedID: UUID?
        var selected: MeetingDocument? { documents.first { $0.id == selectedID } }
        var isBusy: Bool { phase != .idle }
        @Published var visualWindows: [MeetingWindowCapture.Window] = []
        var fixtureWindowID: CGWindowID?
        var fixtureVisualEnabled = false
        var fixtureTitle = ""
        var windowRefreshes = 0
        var recordedTitle: String?
        var recordedSelectedWindow: MeetingWindowCapture.Window?
        @Published var errorMessage: String?
        var visualStatus: String?
        var recordingStartedAt: Date?
        let progress = ""
        let refreshingVisualWindows = false
        var showingModels = false
        var recordings = 0
        var recordedModelID: String?
        var recordedLocale: String?
        var recordedVisualWindow: MeetingWindowCapture.Window?
        var stops: [Bool] = []
        var workCancellations = 0
        func show() {}
        func refreshDocuments() {}
        func refreshVisualWindows() async { windowRefreshes += 1 }
        func record(title: String, locale: String, transcriptionModelID: String,
                    selectedWindow: MeetingWindowCapture.Window? = nil,
                    visualWindow: MeetingWindowCapture.Window? = nil,
                    borderColor: MeetingVisualEvidence.BorderColor = .purple) {
            recordings += 1
            recordedSelectedWindow = selectedWindow
            recordedTitle = MeetingWindowCapture.meetingTitle(manual: title,
                window: selectedWindow ?? visualWindow, fallback: "Meeting")
            recordedModelID = transcriptionModelID
            recordedLocale = locale
            recordedVisualWindow = visualWindow
            recordingStartedAt = Date()
            phase = .recording
        }
        func stop(transcribeAfterwards: Bool = false) {
            stops.append(transcribeAfterwards)
            phase = phase == .starting ? .idle : .stopping
        }
        func cancelWork() { workCancellations += 1; phase = .idle }
        func deleteSelected() {}
        func selectTranscriptionModel(_ id: String, restarting: Bool = false) {}
        func transcribeSelected() {}
        func exportSelected() {}
        func revealSelected() {}
        func ask(_ question: String, model: String) {}
        var summaries: [String] = []
        func summarize(engine: MeetingSummaryEngine, model: String) { summaries.append(model) }
        func setSpeaker(_ speaker: String, segmentID: UUID) {}
        func confirmVisualSpeaker(segmentID: UUID) {}
        var appliedSuggestions = 0
        func applyVisualSuggestions() { appliedSuggestions += 1 }
        func dismissVisualSpeaker(segmentID: UUID) {}
    }

    final class MeetingModelManager: ObservableObject {
        static let shared = MeetingModelManager()
        @Published var installed = Set(MeetingSpeechModel.all.map(\.id))
        @Published var busyID: String?
        let progress = 0.5
        var errorMessage: String?
        @Published var engineAvailable = true
        var inUseID: String?
        func refresh() {}
        func cancel() {}
        func download(_ model: MeetingSpeechModel) {}
        func delete(_ model: MeetingSpeechModel) {}
    }

    final class HomebrewManager: ObservableObject {
        static let shared = HomebrewManager()
        let brewPath: String? = "/opt/homebrew/bin/brew"
        let isBusy = false
        let didOpenInstaller = false
        let operationStatus: HomebrewOperationStatus? = nil
        let operation: HomebrewOperation? = nil
        let log = ""
        let terminalFallbackCommand: String? = nil
        let errorMessage: String? = nil
        func refreshAvailability() {}
        func install(_ package: HomebrewPackage) {}
        func openHomebrewInstaller() {}
        func cancelOperation() {}
        func clearLog() {}
        func openTerminalFallback() {}
    }

    final class L10n: ObservableObject {
        static let shared = L10n()
        @Published var language = AppLanguage.fr
        var s: Strings { Strings.localized(language) }
    }

    static func run(_ suite: TestSuite) {
        _ = NSApplication.shared
        // SwiftUI exposes the controls for native accessibility presses only when
        // enhanced accessibility is enabled, as in the compact-menu fixtures.
        let attribute = "AXEnhancedUserInterface"
        let getter = NSSelectorFromString("accessibilityAttributeValue:")
        let setter = NSSelectorFromString("accessibilitySetValue:forAttribute:")
        let previous = NSApp.perform(getter, with: attribute)?.takeUnretainedValue() as? NSNumber ?? false
        NSApp.perform(setter, with: true, with: attribute)
        defer { NSApp.perform(setter, with: previous, with: attribute) }
        let service = MeetingService.shared
        service.phase = .idle
        service.fixtureWindowID = nil
        defer { service.documents = []; service.selectedID = nil; service.showingModels = false }
        for rows in [0, 8, 500] {
            var document = MeetingDocument(id: UUID(), title: "Synthetic meeting", startedAt: Date(), locale: "fr-FR")
            document.state = .ready
            document.transcriptionModelID = "whisper-turbo"
            document.segments = (0..<rows).map {
                .init(source: .system, start: Double($0), end: Double($0 + 1), speaker: "",
                      text: "Synthetic transcript, without microphone, screen capture or network access.")
            }
            service.documents = rows == 0 ? [] : [document]
            service.selectedID = service.documents.first?.id
            for showingModels in [false, true] {
                service.showingModels = showingModels
                let window = service.makeWindow()
                guard let host = window.contentView else {
                    suite.expect(false, "the native meeting window has a content view")
                    window.close()
                    continue
                }
                window.setFrameOrigin(NSPoint(x: -10000, y: -10000))
                window.orderBack(nil)
                defer {
                    for sheet in window.sheets { window.endSheet(sheet) }
                    window.close()
                }
                settle(host)
                suite.expect(window.frame.height <= 800 && window.frame.width <= 1020,
                    "the meeting window remains bounded with \(rows) transcript rows, models=\(showingModels)")
                suite.expect(window.minSize.height <= 640,
                    "the native window does not inherit a multi-screen minimum height")
                let minimumContent = window.contentRect(forFrameRect: NSRect(
                    origin: .zero, size: NSSize(width: 780, height: 640))).size
                suite.expect(host.fittingSize.width >= minimumContent.width
                    && host.fittingSize.height >= minimumContent.height,
                    "content constraints preserve a usable minimum: fitting \(host.fittingSize), minimum \(minimumContent)")
                suite.expect(window.styleMask.contains(.resizable),
                    "the meeting window remains manually resizable")
                if showingModels {
                    suite.expect(window.sheets.count == 1, "the real meeting view presents its model catalogue")
                    suite.expect(window.sheets.allSatisfy { $0.frame.height <= 700 && $0.frame.width <= 670 },
                        "the model catalogue does not resize its parent across screens")
                }
                window.setContentSize(NSSize(width: 900, height: 650))
                settle(host)
                suite.expect(host.frame.size == NSSize(width: 900, height: 650),
                    "the meeting content follows native resizing instead of forcing the window to grow")
                let scrolls = descendants(NSScrollView.self, in: host)
                    .filter { !$0.isHiddenOrHasHiddenAncestor }
                suite.expect(!scrolls.isEmpty, "meeting lists retain native scrolling")
                for scroll in scrolls {
                    let viewport = host.convert(scroll.contentView.bounds, from: scroll.contentView)
                    suite.expect(host.bounds.insetBy(dx: -2, dy: -2).contains(viewport),
                        "the scroll viewport \(viewport) stays inside the resized meeting content \(host.bounds)")
                }
                if !showingModels {
                    let visual = FeatureStrings.meetingVisuals(L10n.shared.language)
                    func nodes(_ node: AnyObject) -> [AnyObject] {
                        [node] + ((node.accessibilityChildren?() as? [AnyObject]) ?? []).flatMap(nodes)
                    }
                    let choices = nodes(host).filter {
                        $0.accessibilityRole?() == .button && $0.accessibilityLabel?() == visual.window
                    }
                    suite.expect(choices.count == 1, "full window has one actionable window chooser, not a duplicate options button")
                    let before = service.windowRefreshes
                    _ = choices.first?.accessibilityPerformPress?()
                    settle(host)
                    suite.expect(service.windowRefreshes == before + 1 && nodes(host).contains {
                        $0.accessibilityRole?() == .button && $0.accessibilityLabel?() == visual.refresh
                    }, "clicking the full-window chooser expands it and explicitly requests metadata")
                    for phase in [MeetingService.Phase.starting, .recording, .stopping, .transcribing, .chatting] {
                        service.phase = phase
                        settle(host)
                        suite.expect(host.frame.size == NSSize(width: 900, height: 650),
                            "the \(phase) workflow keeps a stable native window with \(rows) rows")
                        let viewports = descendants(NSScrollView.self, in: host)
                            .filter { !$0.isHiddenOrHasHiddenAncestor }
                        suite.expect(viewports.allSatisfy {
                            host.bounds.insetBy(dx: -2, dy: -2).contains(
                                host.convert($0.contentView.bounds, from: $0.contentView))
                        }, "the \(phase) workflow keeps its scrollable content within the window")
                    }
                    service.phase = .idle
                    settle(host)
                }
            }
        }
    }

    static func settle(_ host: NSView) {
        let deadline = Date().addingTimeInterval(0.3)
        while Date() < deadline {
            host.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.01))
        }
    }

    private static func descendants<T: NSView>(_ type: T.Type, in view: NSView) -> [T] {
        (view as? T).map { [$0] } ?? view.subviews.flatMap { descendants(type, in: $0) }
    }
}
