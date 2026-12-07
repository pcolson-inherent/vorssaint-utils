// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import SwiftUI

enum MeetingMenuTests {
    final class Delegate { func closePopover() {} }

    static func run(_ suite: TestSuite) {
        typealias Fixture = MeetingWindowLayoutTests
        let service = Fixture.MeetingService.shared
        let manager = Fixture.MeetingModelManager.shared
        let domain = "vorss.tests.meeting-menu.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: domain)!
        defer {
            defaults.removePersistentDomain(forName: domain)
            service.phase = .idle
            service.documents = []
            service.selectedID = nil
            service.recordingStartedAt = nil
            manager.installed = Set(MeetingSpeechModel.all.map(\.id))
            manager.engineAvailable = true
            manager.busyID = nil
            Fixture.L10n.shared.language = .fr
        }
        let attribute = "AXEnhancedUserInterface"
        let getter = NSSelectorFromString("accessibilityAttributeValue:")
        let setter = NSSelectorFromString("accessibilitySetValue:forAttribute:")
        let previous = NSApp.perform(getter, with: attribute)?.takeUnretainedValue() as? NSNumber ?? false
        NSApp.perform(setter, with: true, with: attribute)
        defer { NSApp.perform(setter, with: previous, with: attribute) }

        for language in [AppLanguage.fr, .enUS] {
            Fixture.L10n.shared.language = language
            service.phase = .idle
            service.recordings = 0
            service.windowRefreshes = 0
            service.stops = []
            service.workCancellations = 0
            manager.installed = Set(MeetingSpeechModel.all.map(\.id))
            manager.engineAvailable = true
            defaults.set("fr-FR", forKey: DefaultsKey.meetingSpokenLocale)
            defaults.set("whisper-large-v3", forKey: DefaultsKey.meetingTranscriptionModel)
            var retained = MeetingDocument(id: UUID(), title: "Synthetic previous meeting",
                startedAt: Date(), locale: "fr-FR")
            retained.transcriptionModelID = "whisper-turbo"
            retained.state = .ready
            let previous = (1...3).map { index in
                MeetingDocument(id: UUID(), title: "Synthetic previous \(index)",
                    startedAt: Date(), locale: "fr-FR")
            }
            service.documents = [retained] + previous
            service.selectedID = previous.last?.id
            var closes = 0
            let host = NSHostingView(rootView: Fixture.PanelMeetingView(onClose: { closes += 1 })
                .defaultAppStorage(defaults).frame(width: 308))
            let window = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: 308, height: 650),
                styleMask: [.borderless], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = host
            host.frame = NSRect(x: 0, y: 0, width: 308, height: 650)
            defer { window.contentView = nil; window.close() }
            let flow = FeatureStrings.meetingFlow(language)
            let cancel = FeatureStrings.recorder(language).cancelButton
            func settle() { Fixture.settle(host) }
            func buttons(_ label: String) -> [AnyObject] {
                nodes(host).filter {
                    $0.accessibilityRole?() == .button && $0.accessibilityLabel?() == label
                }
            }
            func press(_ label: String) {
                _ = buttons(label).first?.accessibilityPerformPress?()
                settle()
            }
            settle()
            let staticText = nodes(host).compactMap { node -> String? in
                guard node.accessibilityRole?() == .staticText else { return nil }
                let value: String? = node.accessibilityValue?()
                return value
            }
            suite.expect(service.recordings == 0
                && buttons(flow.start).count == 1
                && staticText.contains(flow.consentNotice),
                "\(language): the menu shows consent and never records merely by opening")
            suite.expect(host.fittingSize.width <= 310 && host.fittingSize.height <= 650,
                "\(language): the actual compact controls fit the menu width and a bounded viewport")
            suite.expect(nodes(host).filter {
                $0.accessibilityRole?() == .button
                    && $0.accessibilityLabel?()?.hasPrefix("Synthetic previous") == true
            }.count == 3, "the menu exposes only the three most recent meetings")

            let visual = FeatureStrings.meetingVisuals(language)
            suite.expect(service.windowRefreshes == 0 && buttons(visual.window).count == 1,
                "opening the compact panel offers window selection without requesting permission or listing windows")
            press(visual.window)
            suite.expect(service.windowRefreshes == 1 && buttons(visual.refresh).count == 1,
                "only the explicit window chooser action loads window metadata")
            suite.expect(host.fittingSize.width <= 310 && host.fittingSize.height <= 650,
                "the expanded window picker remains bounded in the compact panel")
            service.errorMessage = visual.permission
            settle()
            suite.expect(nodes(host).contains { node in
                guard node.accessibilityRole?() == .staticText else { return false }
                let value: String? = node.accessibilityValue?()
                return value == visual.permission
            }, "window permission failures stay visible after expanding the chooser")
            service.errorMessage = nil
            manager.engineAvailable = false
            settle()
            let runtimeWarning = FeatureStrings.meetingModels(language).runtime
            suite.expect(nodes(host).contains { node in
                guard node.accessibilityRole?() == .staticText else { return false }
                let value: String? = node.accessibilityValue?()
                return value == runtimeWarning
            }, "an unavailable engine stays visible even with options collapsed")
            press(flow.start)
            suite.expect(service.recordings == 0, "an unavailable engine cannot start a menu recording")
            manager.engineAvailable = true
            manager.installed.remove("whisper-large-v3")
            settle()
            press(flow.start)
            suite.expect(service.recordings == 0, "an unavailable preferred model cannot silently fall back")
            manager.installed.insert("whisper-large-v3")
            manager.busyID = ""
            settle()
            press(flow.start)
            suite.expect(service.recordings == 0, "model verification finishes before menu recording can start")
            manager.busyID = nil
            settle()
            press(flow.start)
            suite.expect(service.recordings == 1 && service.recordedModelID == "whisper-large-v3"
                && service.recordedLocale == "fr-FR" && service.recordedVisualWindow == nil
                && service.documents[0].transcriptionModelID == "whisper-turbo",
                "one consented click uses future-meeting preferences without visual capture or altering old meetings")
            suite.expect(buttons(flow.start).isEmpty && buttons(flow.stopAndTranscribe).count == 1,
                "active capture replaces start with one stop-and-transcribe control")
            let selectedID = service.selectedID
            for button in nodes(host) where button.accessibilityRole?() == .button
                && button.accessibilityLabel?()?.hasPrefix(retained.title) == true {
                _ = button.accessibilityPerformPress?()
            }
            suite.expect(service.selectedID == selectedID,
                "an active capture cannot be redirected by selecting a recent meeting")
            press(SettingsNavigationStrings.localized(language).back)
            suite.expect(closes == 1 && service.phase == .recording && service.stops.isEmpty,
                "leaving the compact panel does not cancel or stop recording")
            press(flow.stopAndTranscribe)
            suite.expect(service.stops == [true] && buttons(cancel).isEmpty
                && buttons(flow.start).isEmpty,
                "the menu requests the shared finalization/transcription path and cannot cancel audio finalization")

            service.phase = .starting
            settle()
            press(cancel)
            suite.expect(service.stops == [true, false],
                "cancelling preparation never requests automatic transcription")
            for phase in [Fixture.MeetingService.Phase.transcribing, .chatting] {
                let cancellations = service.workCancellations
                service.phase = phase
                settle()
                press(cancel)
                suite.expect(service.workCancellations == cancellations + 1,
                    "the menu cancels \(phase) through the existing worker lifecycle")
            }
        }
        let selected = MeetingWindowCapture.makeWindow(id: 42, processID: 100,
            applicationName: "Teams", bundleIdentifier: "com.microsoft.teams", title: "Project review")
        service.visualWindows = [selected]
        service.fixtureWindowID = selected.id
        Fixture.L10n.shared.language = .enUS
        defer {
            service.visualWindows = []
            service.fixtureWindowID = nil
            service.fixtureVisualEnabled = false
            service.fixtureTitle = ""
        }
        for visuals in [false, true] {
            for manual in ["", "My own meeting"] {
                service.phase = .idle
                service.fixtureVisualEnabled = visuals
                service.fixtureTitle = manual
                let host = NSHostingView(rootView: Fixture.PanelMeetingView(onClose: {})
                    .defaultAppStorage(defaults).frame(width: 308))
                let window = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: 308, height: 650),
                    styleMask: [.borderless], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                defer { window.contentView = nil; window.close() }
                Fixture.settle(host)
                let start = FeatureStrings.meetingFlow(.enUS).start
                let button = nodes(host).first { $0.accessibilityRole?() == .button && $0.accessibilityLabel?() == start }
                _ = button?.accessibilityPerformPress?()
                Fixture.settle(host)
                suite.expect(service.phase == .recording && service.recordedSelectedWindow == selected
                    && service.recordedVisualWindow == (visuals ? selected : nil)
                    && service.recordedTitle == (manual.isEmpty ? selected.title : manual),
                    "compact selection carries actual window title and manual override independently of visual opt-in")
            }
        }
    }

    private static func nodes(_ element: AnyObject) -> [AnyObject] {
        [element] + (element.accessibilityChildren?() ?? []).flatMap { nodes($0 as AnyObject) }
    }
}
