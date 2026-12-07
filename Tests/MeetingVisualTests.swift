// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreGraphics
import CoreText
import Foundation

enum MeetingVisualTests {
    static func run(_ suite: TestSuite, root: URL) throws {
        try images(suite)
        temporalEvidence(suite)
        windowFiltering(suite)
        try persistence(suite, root: root.appendingPathComponent("visual"))
        for language in AppLanguage.allCases {
            let text = FeatureStrings.meetingVisuals(language)
            suite.expect(!text.enable.isEmpty && !text.explanation.isEmpty && !text.permission.isEmpty
                && !text.unavailable.isEmpty && !text.confirm.isEmpty
                && !text.showAllWindows.isEmpty && !text.windowFilterHint.isEmpty
                && !text.noMeetingWindows.isEmpty && !text.automatic.isEmpty
                && text.explanation.contains(text.automatic)
                && ![text.purple, text.blue, text.green].contains(text.automatic)
                && TestFormat.parse(text.suggestionFormat)?.conversions == ["@"]
                && TestFormat.parse(text.applyAllFormat)?.conversions == ["ld"],
                "visual consent, limitations and confirmation controls are localized for \(language)")
        }
        for size in [CGSize(width: 3840, height: 2160), CGSize(width: 900, height: 2000),
                     CGSize(width: 300, height: 200)] {
            let configuration = try MeetingWindowCapture.configuration(for: size)
            suite.expect(configuration.width <= 1280 && configuration.height <= 1280
                && configuration.width > 0 && configuration.height > 0
                && !configuration.showsCursor && !configuration.capturesAudio,
                "visual capture bounds image memory and does not capture another audio stream")
        }
        for size in [CGSize.zero, CGSize(width: -1, height: 100),
                     CGSize(width: CGFloat.nan, height: 100)] {
            do {
                _ = try MeetingWindowCapture.configuration(for: size)
                suite.expect(false, "invalid image dimensions must fail explicitly")
            } catch { suite.expect(true, "invalid image dimensions cannot allocate an image") }
        }
    }

    private static func windowFiltering(_ suite: TestSuite) {
        for title: String? in [nil, "", " \n\t ", "Voice channel"] {
            let discord = MeetingWindowCapture.makeWindow(id: 84, processID: 100,
                applicationName: "Discord", bundleIdentifier: "com.hnc.Discord", title: title)
            let expected = title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            suite.expect(discord.title == expected
                && MeetingWindowCapture.meetingTitle(manual: " \n", window: discord, fallback: "Notes")
                    == (expected.isEmpty ? "Notes" : expected)
                && MeetingWindowCapture.meetingTitle(manual: "  My title  ", window: discord, fallback: "Notes") == "My title",
                "meeting names use actual window title, never the app label or synthetic window number; manual title wins")
            suite.expect(discord.id == 84 && discord.processID == 100
                && discord.label == "Discord — " + (expected.isEmpty ? "#84" : expected)
                && discord.isMeetingCandidate,
                "Discord remains eligible when macOS supplies a missing, blank or populated window title")
            suite.expect(MeetingWindowCapture.visibleWindows([discord], showAll: false, selectedID: nil) == [discord],
                "an untitled native Discord window reaches the prefiltered picker without automatic selection")
        }
        let untitledBrowser = MeetingWindowCapture.makeWindow(id: 85, processID: 101,
            applicationName: "Safari", bundleIdentifier: "com.apple.Safari", title: nil)
        let secondDiscord = MeetingWindowCapture.makeWindow(id: 86, processID: 100,
            applicationName: "Discord", bundleIdentifier: "com.hnc.Discord", title: nil)
        suite.expect(untitledBrowser.label == "Safari — #85" && !untitledBrowser.isMeetingCandidate
            && MeetingWindowCapture.visibleWindows([untitledBrowser], showAll: false, selectedID: nil).isEmpty
            && MeetingWindowCapture.visibleWindows([untitledBrowser], showAll: true, selectedID: nil) == [untitledBrowser],
            "an untitled browser remains available through show-all without inventing a meeting title")
        suite.expect(secondDiscord.id == 86 && secondDiscord.processID == 100
            && secondDiscord.label == "Discord — #86",
            "multiple untitled windows have distinct labels without losing their capture identities")
        for bundle in [
            "com.microsoft.teams", "com.microsoft.teams2", "com.microsoft.teams2.helper",
            "com.tinyspeck.slackmacgap", "us.zoom.xos", "com.hnc.Discord",
            "com.hnc.DiscordPTB", "com.hnc.DiscordCanary", "com.hnc.DiscordDevelopment",
            "com.cisco.webex", "com.cisco.webexmeetingsapp", "Cisco.WebexMeetingsApp",
            "com.cisco.wx2", "com.apple.FaceTime", "org.jitsi.jitsi-meet",
        ] {
            suite.expect(MeetingWindowCapture.isMeetingCandidate(bundleIdentifier: bundle, title: "Alice"),
                "native meeting app \(bundle) is recognized without relying on a localized window name")
        }
        for (bundle, title) in [
            ("com.apple.Safari", "Meet - abc-defg-hij"),
            ("com.google.Chrome", "Planning — Google Meet"),
            ("com.google.Chrome.beta", "Meet – abc-defg-hij"),
            ("com.microsoft.edgemac", "Sprint | Microsoft Teams"),
            ("org.mozilla.firefox", "General | Teams — Mozilla Firefox"),
            ("com.brave.Browser", "Workspace | Slack"),
            ("com.operasoftware.Opera", "Zoom Meeting"),
            ("com.vivaldi.Vivaldi", "Sprint - Zoom Workplace"),
            ("company.thebrowser.Browser", "General | Discord"),
            ("company.thebrowser.dia", "Webex"),
            ("app.zen-browser.zen", "Jitsi Meet"),
            ("com.apple.SafariTechnologyPreview", "  GOOGLE MEET  "),
            ("org.chromium.Chromium", "https://meet.google.com/abc-defg-hij"),
            ("com.google.Chrome", "https://company.zoom.us/j/1234"),
            ("com.microsoft.edgemac", "https://teams.microsoft.com/v2/"),
            ("com.google.Chrome.app.meet", "Meet - abc-defg-hij"),
        ] {
            suite.expect(MeetingWindowCapture.isMeetingCandidate(bundleIdentifier: bundle, title: title),
                "recognized browser meeting title \(title) appears in the prefiltered list")
        }
        for (bundle, title) in [
            ("com.apple.Safari", "Meet our teams"),
            ("com.google.Chrome", "How to zoom a photo - Google Search"),
            ("com.google.Chrome", "Slackline equipment"),
            ("org.mozilla.firefox", "Google Meet documentation - Google Search"),
            ("com.apple.Safari", "https://meet.google.com.example.test"),
            ("com.google.Chrome", "https://example.test/teams.microsoft.com.fake"),
            ("com.apple.TextEdit", "Google Meet"),
            ("com.example.browser", "Meet - abc-defg-hij"),
            ("com.microsoft.teams20", "Untitled"),
            ("com.hnc.discord-notes", "Discord notes"),
            ("com.apple.Safari", ""),
        ] {
            suite.expect(!MeetingWindowCapture.isMeetingCandidate(bundleIdentifier: bundle, title: title),
                "unrelated or unknown window \(bundle): \(title) stays available only through show-all")
        }
        let other = MeetingWindowCapture.Window(id: 1, processID: 10, label: "Other", isMeetingCandidate: false)
        let meeting = MeetingWindowCapture.Window(id: 2, processID: 20, label: "Teams", isMeetingCandidate: true)
        let unknown = MeetingWindowCapture.Window(id: 3, processID: 30, label: "Unknown", isMeetingCandidate: false)
        let windows = [other, meeting, unknown]
        suite.expect(MeetingWindowCapture.visibleWindows(windows, showAll: false, selectedID: nil) == [meeting],
            "default filtering narrows the list without selecting a window")
        suite.expect(MeetingWindowCapture.visibleWindows(windows, showAll: true, selectedID: nil) == windows,
            "show-all recovers every eligible window and preserves ordering and process identities")
        suite.expect(MeetingWindowCapture.visibleWindows(windows, showAll: false, selectedID: other.id)
            == [other, meeting], "changing the filter preserves an explicitly selected non-meeting window")
        suite.expect(MeetingWindowCapture.visibleWindows(windows, showAll: false, selectedID: 99) == [meeting],
            "a stale selection does not recreate a closed window")
        suite.expect(MeetingWindowCapture.visibleWindows([unknown], showAll: false, selectedID: nil).isEmpty
            && MeetingWindowCapture.visibleWindows([unknown], showAll: true, selectedID: nil) == [unknown],
            "no detected meetings leaves an empty filtered list and a working explicit fallback")
        suite.expect(MeetingWindowCapture.visibleWindows([], showAll: true, selectedID: nil).isEmpty,
            "show-all never invents or selects a window")
    }

    private static func images(_ suite: TestSuite) throws {
        for color in MeetingVisualEvidence.BorderColor.allCases {
            let frame = try image(color: color)
            suite.expect(try MeetingVisualEvidence.names(in: frame, color: .automatic) == ["Alice Martin"],
                "automatic hue matching recognizes a unique supported border")
            let borders = try MeetingVisualEvidence.highlightedTiles(in: frame, color: color)
            suite.expect(borders.count == 1, "a complete \(color.rawValue) speaker border is detected")
            if let border = borders.first {
                suite.expectClose(Double(border.midY), 210.0 / 480.0,
                    "pixel bounds use the same bottom-left coordinates as Vision", tol: 0.02)
            }
            suite.expect(try MeetingVisualEvidence.names(in: frame, color: color) == ["Alice Martin"],
                "offline OCR associates the bottom name with its highlighted \(color.rawValue) tile")
        }
        let purple = try image(color: .purple)
        suite.expect(try MeetingVisualEvidence.names(in: purple, color: .green).isEmpty,
            "a different border preset does not infer a participant")
        let mixed = try image(color: .purple, competing: true, mixedColors: true)
        suite.expect(try MeetingVisualEvidence.names(in: mixed, color: .automatic).isEmpty,
            "different colored competing borders remain ambiguous in automatic mode")
        suite.expect(try MeetingVisualEvidence.names(in: mixed, color: .purple) == ["Alice Martin"],
            "manual override limits detection to its chosen color")
        let filled = try image(color: .purple, filled: true)
        suite.expect(try MeetingVisualEvidence.highlightedTiles(in: filled, color: .automatic).isEmpty,
            "auto does not treat colored filled backgrounds as borders")
        suite.expect(try MeetingVisualEvidence.highlightedTiles(in: filled, color: .purple).isEmpty,
            "a colored video or slide background is not a speaking border")
        let competing = try image(color: .purple, competing: true)
        suite.expect(try MeetingVisualEvidence.names(in: competing, color: .automatic).isEmpty,
            "automatic mode rejects competing highlighted tiles")
        suite.expect(try MeetingVisualEvidence.names(in: competing, color: .purple).isEmpty,
            "multiple highlighted tiles cannot become a single-speaker observation")
        suite.expect(try MeetingVisualEvidence.analyze(competing, color: .purple).tiles == 2
            && MeetingVisualEvidence.analyze(purple, color: .automatic) == (1, ["Alice Martin"])
            && MeetingVisualEvidence.analyze(filled, color: .automatic).tiles == 0,
            "observations record how many highlighted tiles were seen, to tell no border from unreadable names")
        // The measured Microsoft Teams (new client) speaking border, RGB 110/118/209.
        suite.expect(MeetingVisualEvidence.BorderColor.purple.matches(red: 110, green: 118, blue: 209),
            "Teams' speaking border is recognized as purple")

        let border = CGRect(x: 0.1, y: 0.1, width: 0.4, height: 0.6)
        let bounds = CGRect(x: 0.12, y: 0.12, width: 0.2, height: 0.04)
        let alice = MeetingVisualEvidence.Reading(name: "Alice", bounds: bounds, confidence: 0.99)
        suite.expect(MeetingVisualEvidence.names(readings: [alice], borders: [border]) == ["Alice"],
            "one confident label inside the bottom of a highlighted tile is evidence")
        suite.expect(MeetingVisualEvidence.names(readings: [alice], borders: [border, border]).isEmpty,
            "an unreadable competing tile still makes the frame ambiguous")
        suite.expect(MeetingVisualEvidence.names(readings: [alice, alice], borders: [border]).isEmpty,
            "multiple possible name lines are rejected instead of guessing")
        for reading in [
            MeetingVisualEvidence.Reading(name: "Alice", bounds: bounds, confidence: 0.79),
            .init(name: "Alice", bounds: CGRect(x: 0.12, y: 0.5, width: 0.2, height: 0.04), confidence: 1),
            .init(name: "Alice", bounds: CGRect(x: 0.7, y: 0.12, width: 0.2, height: 0.04), confidence: 1),
            .init(name: "You", bounds: bounds, confidence: 1),
            .init(name: "https://example.test", bounds: bounds, confidence: 1),
        ] {
            suite.expect(MeetingVisualEvidence.names(readings: [reading], borders: [border]).isEmpty,
                "weak OCR, slide text, neighboring text and local labels are not names")
        }
    }

    private static func temporalEvidence(_ suite: TestSuite) {
        var segment = MeetingDocument.Segment(
            source: .system, start: 0.25, end: 2.75, speaker: "", text: "Bonjour.")
        let observations = [0.5, 1.5, 2.5].map {
            MeetingVisualEvidence.Observation(time: $0, names: ["Alice"])
        }
        suite.expect(MeetingVisualEvidence.suggestion(for: segment, observations: observations) == "Alice",
            "repeated consistent captures spanning a phrase produce a suggestion")
        for evidence in [
            Array(observations.prefix(1)),
            [observations[0], .init(time: 1.5, names: []), observations[2]],
            [observations[0], .init(time: 1.5, names: ["Alice", "Bob"]), observations[2]],
            [observations[0], .init(time: 1.5, names: ["Bob"]), observations[2]],
            [observations[0], .init(time: 1.5, names: ["Alice"], uncertainty: 0.41), observations[2]],
            observations + [.init(time: 3, names: ["Bob"])],
            [.init(time: 20, names: ["Alice"]), .init(time: 21, names: ["Alice"])],
        ] {
            suite.expect(MeetingVisualEvidence.suggestion(for: segment, observations: evidence) == nil,
                "single frames, gaps, uncertain timing and speaker transitions keep the phrase unattributed")
        }
        let long = MeetingDocument.Segment(source: .system, start: 0, end: 6, speaker: "", text: "Long.")
        suite.expect(MeetingVisualEvidence.suggestion(for: long, observations: [
            .init(time: 0.5, names: ["Alice"]), .init(time: 5.5, names: ["Alice"]),
        ]) == nil, "matching names do not bridge an unobserved part of the meeting")
        segment.speaker = "Bob"
        suite.expect(MeetingVisualEvidence.suggestion(for: segment, observations: observations) == nil,
            "visual evidence never overrides a confirmed or manually entered name")
        segment.speaker = ""
        segment.visualSuggestionDismissed = true
        suite.expect(MeetingVisualEvidence.suggestion(for: segment, observations: observations) == nil,
            "a rejected suggestion stays hidden")
        let microphone = MeetingDocument.Segment(
            source: .microphone, start: 0.25, end: 2.75, speaker: "", text: "Bonjour.")
        suite.expect(MeetingVisualEvidence.suggestion(for: microphone, observations: observations) == nil,
            "screen evidence cannot label the microphone as a remote participant")

        // Whisper often splits one remote turn into sub-second fragments.
        let fragments: [MeetingDocument.Segment] = [(10.0, 10.6), (10.6, 11.2), (11.3, 12.1), (12.2, 12.8)].map {
            .init(source: .system, start: $0.0, end: $0.1, speaker: "", text: "…")
        }
        let mic = MeetingDocument.Segment(source: .microphone, start: 10.5, end: 11.5, speaker: "", text: "Hm.")
        let turnEvidence = [10.2, 11.0, 11.9, 12.6].map {
            MeetingVisualEvidence.Observation(time: $0, names: ["Léo LE COUTEUR"])
        }
        suite.expect(fragments.allSatisfy { MeetingVisualEvidence.suggestion(for: $0, observations: turnEvidence) == nil },
            "fragments are individually too short to carry evidence")
        let grouped = MeetingVisualEvidence.suggestions(for: fragments + [mic], observations: turnEvidence)
        suite.expect(grouped.count == 4 && Set(grouped.values) == ["Léo LE COUTEUR"] && grouped[mic.id] == nil,
            "adjacent remote fragments inherit the evidence of their whole turn, never the microphone")
        var changing = turnEvidence
        changing[2] = .init(time: 11.9, names: ["Ahmed MOUNANI"])
        suite.expect(MeetingVisualEvidence.suggestions(for: fragments, observations: changing).isEmpty,
            "a speaker change inside a turn yields no suggestion for any fragment")
        suite.expect(MeetingVisualEvidence.suggestions(for: fragments,
                observations: turnEvidence.filter { $0.time != 11.0 && $0.time != 11.9 }).isEmpty,
            "a gap in observations inside a turn yields no suggestion")
        var named = fragments
        named[1].speaker = "Bob"
        let split = MeetingVisualEvidence.suggestions(for: named, observations: turnEvidence)
        suite.expect(split[named[1].id] == nil && split[named[0].id] == nil,
            "a named phrase splits the turn instead of being reattributed")
        var meeting = MeetingDocument(id: UUID(), title: "Teams", startedAt: Date(), locale: "fr-FR")
        meeting.segments = fragments + [mic]
        meeting.visualObservations = turnEvidence
        suite.expect(meeting.applyVisualSuggestions() == 4
            && meeting.segments.filter { $0.speaker == "Léo LE COUTEUR" }.count == 4
            && meeting.segments.last?.speaker == "" && meeting.visualSuggestions.isEmpty,
            "applying all suggestions names every suggested phrase once, leaving others untouched")

        let finished = DispatchSemaphore(value: 0)
        nonisolated(unsafe) var timedOut = false
        nonisolated(unsafe) var value = 0
        Task.detached {
            do {
                _ = try await MeetingWindowCapture.withTimeout(0.2) {
                    // A capture call that ignores cancellation and never finishes in time.
                    await withCheckedContinuation { (c: CheckedContinuation<Void, Never>) in
                        DispatchQueue.global().asyncAfter(deadline: .now() + 2) { c.resume() }
                    }
                    return 1
                }
            } catch MeetingError.visualTimeout { timedOut = true } catch {}
            value = (try? await MeetingWindowCapture.withTimeout(2) { 7 }) ?? 0
            finished.signal()
        }
        suite.expect(finished.wait(timeout: .now() + 1.5) == .success && timedOut && value == 7,
            "a stuck capture times out promptly instead of stalling visual capture, and fast work passes through")
    }

    private static func persistence(_ suite: TestSuite, root: URL) throws {
        let store = MeetingStore(root: root)
        var document = MeetingDocument(id: UUID(), title: "Visual", startedAt: Date(), locale: "fr-FR")
        document.segments = [.init(source: .system, start: 0, end: 2, speaker: "", text: "Bonjour.")]
        let oldData = try JSONEncoder().encode(document)
        let legacy = try JSONDecoder().decode(MeetingDocument.self, from: oldData)
        suite.expect(legacy.visualObservations == nil && legacy.visualIssue == nil
            && legacy.segments[0].visualSuggestionDismissed == nil,
            "audio-only documents and segments decode without visual fields")
        document.visualObservations = [
            .init(time: 0.25, names: ["Alice"]), .init(time: 1.25, names: ["Alice"]),
        ]
        document.state = .ready
        let unconfirmed = try MeetingLocalChat.request(document: document, question: "Who spoke?", model: "local")
        suite.expect(document.transcript.contains("system:") && !document.transcript.contains("Alice")
            && !String(decoding: unconfirmed.httpBody!, as: UTF8.self).contains("Alice"),
            "unconfirmed names never enter exports or the model transcript")
        document.visualIssue = "Window closed"
        try document.confirmVisualSpeaker(segmentID: document.segments[0].id)
        let confirmed = try MeetingLocalChat.request(document: document, question: "Who spoke?", model: "local")
        suite.expect(document.segments[0].speaker == "Alice"
            && String(decoding: confirmed.httpBody!, as: UTF8.self).contains("Alice"),
            "explicit confirmation applies visual evidence to the exported and model transcript")
        do {
            try document.confirmVisualSpeaker(segmentID: document.segments[0].id)
            suite.expect(false, "confirmation must not overwrite an existing label")
        } catch { suite.expect(true, "confirmed names cannot be silently reattributed") }
        do {
            try document.confirmVisualSpeaker(segmentID: UUID())
            suite.expect(false, "confirmation must identify a real phrase")
        } catch { suite.expect(true, "a stale suggestion fails explicitly without altering the transcript") }
        document.segments[0].visualSuggestionDismissed = true
        try store.save(document)
        let saved = try store.loadAll()[0]
        suite.expect(saved.visualObservations == document.visualObservations
            && saved.visualIssue == document.visualIssue && saved.segments == document.segments
            && saved.transcript.contains("Alice:"),
            "confirmed names, rejected suggestions and timestamped evidence survive a reload")
        let files = try FileManager.default.contentsOfDirectory(atPath: store.directory(document.id).path)
        suite.expect(files == ["meeting.json"], "visual persistence contains metadata, not screenshots")
        document.visualObservations = [.init(time: -1, names: ["Alice"])]
        try store.save(document)
        do {
            _ = try store.loadAll()
            suite.expect(false, "corrupt visual timestamps must not produce suggestions")
        } catch { suite.expect(true, "invalid visual evidence reports a corrupt document") }
        try store.delete(document.id)
    }

    private static func image(color: MeetingVisualEvidence.BorderColor,
                              filled: Bool = false, competing: Bool = false, mixedColors: Bool = false) throws -> CGImage {
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let context = CGContext(data: nil, width: 800, height: 480,
            bitsPerComponent: 8, bytesPerRow: 0, space: space,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw MeetingError.visualCapture }
        context.setFillColor(CGColor(gray: 0.05, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 800, height: 480))
        let rgb: [CGFloat]
        switch color {
        case .automatic, .purple: rgb = [0.45, 0.45, 0.8]
        case .blue: rgb = [0.35, 0.65, 0.95]
        case .green: rgb = [0.2, 0.8, 0.4]
        }
        let accent = CGColor(colorSpace: space, components: rgb + [1])!
        for index in 0..<(competing ? 2 : 1) {
            let rect = CGRect(x: 20 + index * 400, y: 60, width: 360, height: 300)
            if filled { context.setFillColor(accent); context.fill(rect) }
            else {
                context.setStrokeColor(mixedColors && index == 1
                    ? CGColor(colorSpace: space, components: [0.2, 0.8, 0.4, 1])! : accent)
                context.setLineWidth(3)
                context.stroke(rect)
            }
            let string = NSAttributedString(string: index == 0 ? "Alice Martin" : "Bob Simon",
                attributes: [
                    NSAttributedString.Key(kCTFontAttributeName as String):
                        CTFontCreateWithName("Helvetica" as CFString, 24, nil),
                    NSAttributedString.Key(kCTForegroundColorAttributeName as String):
                        CGColor(gray: 1, alpha: 1),
                ])
            context.textPosition = CGPoint(x: rect.minX + 16, y: 90)
            CTLineDraw(CTLineCreateWithAttributedString(string), context)
        }
        guard let image = context.makeImage() else { throw MeetingError.visualCapture }
        return image
    }
}
