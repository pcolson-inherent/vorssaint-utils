// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreMedia
import ScreenCaptureKit

enum MeetingWindowCapture {
    struct Window: Identifiable, Equatable {
        let id: CGWindowID
        let processID: pid_t
        let label: String
        let isMeetingCandidate: Bool
        var title: String = ""
    }

    struct Frame {
        let image: CGImage
        let time: TimeInterval
        let uncertainty: TimeInterval
    }

    static func windows() async throws -> [Window] {
        guard CGPreflightScreenCaptureAccess() else { throw MeetingError.visualPermission }
        // Include windows outside the current Space: a full-screen meeting lives in
        // its own Space and is "off screen" while the Vorssaint window is in front.
        let content = try await SCShareableContent.excludingDesktopWindows(
            true, onScreenWindowsOnly: false)
        return content.windows.compactMap { window in
            guard let application = window.owningApplication,
                  application.processID != getpid(), window.windowLayer == 0,
                  window.frame.width >= 200, window.frame.height >= 120
            else { return nil }
            return makeWindow(id: window.windowID, processID: application.processID,
                              applicationName: application.applicationName,
                              bundleIdentifier: application.bundleIdentifier, title: window.title)
        }.sorted { $0.label.localizedStandardCompare($1.label) == .orderedAscending }
    }

    static func makeWindow(id: CGWindowID, processID: pid_t, applicationName: String,
                           bundleIdentifier: String, title: String?) -> Window {
        let title = (title ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return Window(id: id, processID: processID,
                      label: applicationName + " — " + (title.isEmpty ? "#\(id)" : title),
                      isMeetingCandidate: isMeetingCandidate(bundleIdentifier: bundleIdentifier, title: title), title: title)
    }

    static func meetingTitle(manual: String, window: Window?, fallback: String) -> String {
        let manual = manual.trimmingCharacters(in: .whitespacesAndNewlines)
        if !manual.isEmpty { return manual }
        let title = window?.title.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return title.isEmpty ? fallback : title
    }

    static func visibleWindows(_ windows: [Window], showAll: Bool, selectedID: CGWindowID?) -> [Window] {
        windows.filter { showAll || $0.isMeetingCandidate || $0.id == selectedID }
    }

    static func isMeetingCandidate(bundleIdentifier: String, title: String) -> Bool {
        let bundle = bundleIdentifier.lowercased()
        if meetingBundleIDs.contains(where: { bundle == $0 || bundle.hasPrefix($0 + ".") }) {
            return true
        }
        guard browserBundleIDs.contains(where: { bundle == $0 || bundle.hasPrefix($0 + ".") })
        else { return false }
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        // Match a product title component, not words such as "meet" or "zoom" in a page title.
        let product = #"(?:^|[|•·—–-]\s*)(?:google meet|meet|microsoft teams|teams|slack|zoom(?: workplace| meeting| web client)?|discord|cisco webex|webex|facetime|jitsi meet)(?:$|\s*[|•·—–-])"#
        let domain = #"(?:^|[\s/])(?:meet\.google\.com|teams\.microsoft\.com|teams\.live\.com|app\.slack\.com|(?:[a-z0-9-]+\.)?zoom\.us|discord\.com|(?:[a-z0-9-]+\.)?webex\.com|meet\.jit\.si)(?=[/:\s]|$)"#
        return title.range(of: product, options: .caseInsensitive.union(.regularExpression)) != nil
            || title.range(of: domain, options: .caseInsensitive.union(.regularExpression)) != nil
    }

    private static let meetingBundleIDs = [
        "com.microsoft.teams", "com.microsoft.teams2", "com.tinyspeck.slackmacgap",
        "us.zoom.xos", "com.hnc.discord", "com.hnc.discordptb", "com.hnc.discordcanary",
        "com.hnc.discorddevelopment", "com.cisco.webex", "com.cisco.webexmeetingsapp",
        "cisco.webexmeetingsapp", "com.cisco.wx2", "com.apple.facetime", "org.jitsi.jitsi-meet",
    ]

    private static let browserBundleIDs = [
        "com.apple.safari", "com.apple.safaritechnologypreview", "com.google.chrome",
        "com.microsoft.edgemac", "org.mozilla.firefox", "com.brave.browser",
        "com.operasoftware.opera", "com.operasoftware.operagx", "com.vivaldi.vivaldi",
        "company.thebrowser.browser", "company.thebrowser.dia", "app.zen-browser.zen",
        "org.chromium.chromium",
    ]

    static func capture(_ selected: Window, start: TimeInterval) async throws -> Frame {
        try Task.checkCancellation()
        guard CGPreflightScreenCaptureAccess() else { throw MeetingError.visualPermission }
        // Not limited to on-screen windows: a full-screen meeting in another Space
        // can still be captured. A closed window disappears from this list.
        let content = try await SCShareableContent.excludingDesktopWindows(
            true, onScreenWindowsOnly: false)
        try Task.checkCancellation()
        guard let window = content.windows.first(where: {
            $0.windowID == selected.id && $0.owningApplication?.processID == selected.processID
        }) else { throw MeetingError.visualCapture }
        let filter = SCContentFilter(desktopIndependentWindow: window)
        let configuration = try configuration(for: filter.contentRect.size)
        let before = CMClockGetTime(CMClockGetHostTimeClock()).seconds
        let image = try await SCScreenshotManager.captureImage(
            contentFilter: filter, configuration: configuration)
        let after = CMClockGetTime(CMClockGetHostTimeClock()).seconds
        try Task.checkCancellation()
        return Frame(image: image, time: max(0, (before + after) / 2 - start),
                     uncertainty: max(0, (after - before) / 2))
    }

    static func configuration(for size: CGSize) throws -> SCStreamConfiguration {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0
        else { throw MeetingError.visualCapture }
        let scale = min(2, 1280 / max(size.width, size.height))
        let configuration = SCStreamConfiguration()
        configuration.width = max(1, Int(size.width * scale))
        configuration.height = max(1, Int(size.height * scale))
        configuration.showsCursor = false
        configuration.capturesAudio = false
        configuration.colorSpaceName = CGColorSpace.sRGB
        return configuration
    }
}

extension MeetingWindowCapture {
    /// Runs `operation` but gives up after `seconds`. A ScreenCaptureKit or
    /// Vision call that never returns must not silently end visual capture:
    /// the caller stops waiting and moves on; the stuck call is cancelled
    /// and its eventual result discarded.
    static func withTimeout<T: Sendable>(_ seconds: TimeInterval,
                                         _ operation: @escaping @Sendable () async throws -> T) async throws -> T {
        let gate = ResumeGate<T>()
        let work = Task { try await operation() }
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                gate.install(continuation)
                Task {
                    do { gate.finish(.success(try await work.value)) }
                    catch { gate.finish(.failure(error)) }
                }
                Task {
                    try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                    if gate.finish(.failure(MeetingError.visualTimeout)) { work.cancel() }
                }
            }
        } onCancel: {
            work.cancel()
            gate.finish(.failure(CancellationError()))
        }
    }

    /// Resumes a continuation exactly once, whichever result arrives first,
    /// even if it arrives before the continuation is installed.
    private final class ResumeGate<T>: @unchecked Sendable {
        private let lock = NSLock()
        private var continuation: CheckedContinuation<T, Error>?
        private var early: Result<T, Error>?
        private var finished = false

        func install(_ continuation: CheckedContinuation<T, Error>) {
            lock.lock()
            let result = early
            if result == nil { self.continuation = continuation }
            lock.unlock()
            if let result { continuation.resume(with: result) }
        }

        @discardableResult
        func finish(_ result: Result<T, Error>) -> Bool {
            lock.lock()
            guard !finished else { lock.unlock(); return false }
            finished = true
            let target = continuation
            continuation = nil
            if target == nil { early = result }
            lock.unlock()
            target?.resume(with: result)
            return true
        }
    }
}
