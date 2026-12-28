// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit

extension DictationEditing {
    func editWithCLI(text: String, prompt: String, context: String) async throws -> String {
        let arguments = try cliArguments()
        let input = messages(text: text, prompt: prompt, context: context)
            .compactMap { $0["content"] }.joined(separator: "\n\n")
        let cancellation = BoundedProcessCancellation()
        return try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                DispatchQueue.global(qos: .userInitiated).async {
                    do {
                        let result = try runCLI(arguments, input: Data(input.utf8), cancellation: cancellation)
                        continuation.resume(returning: result)
                    } catch { continuation.resume(throwing: error) }
                }
            }
        } onCancel: { cancellation.cancel() }
    }

    private func runCLI(_ arguments: [String], input: Data, cancellation: BoundedProcessCancellation) throws -> String {
        let fm = FileManager.default
        let home = fm.homeDirectoryForCurrentUser
        let base = ProcessInfo.processInfo.environment
        let folders = [home.appendingPathComponent(".opencode/bin").path, home.appendingPathComponent(".local/bin").path,
                       "/opt/homebrew/bin", "/usr/local/bin", base["PATH"] ?? "/usr/bin:/bin"]
        let path = AgentClaudeServer.searchPath(after: folders.joined(separator: ":"), home: home)
        let executable: URL?
        switch provider {
        case .codex:
            let apps = AgentCodexServer.appIdentifiers.flatMap { NSWorkspace.shared.urlsForApplications(withBundleIdentifier: $0) }
            executable = AgentCodexServer.executable(apps: apps, home: home, searchPath: path)
        case .claude:
            executable = AgentClaudeServer.executable(home: home, searchPath: path)
        case .opencode:
            executable = path.split(separator: ":").filter { $0.hasPrefix("/") }
                .map { URL(fileURLWithPath: String($0)).appendingPathComponent("opencode") }
                .first { fm.isExecutableFile(atPath: $0.path) }
        default: throw URLError(.unsupportedURL)
        }
        guard let executable else { throw CocoaError(.fileNoSuchFile) }
        var environment = AgentCodexServer.environment(for: executable, searchPath: path, base: base)
        environment.removeValue(forKey: "CLAUDECODE")
        environment["NO_COLOR"] = "1"
        if provider == .opencode {
            environment["OPENCODE_PERMISSION"] = #"{"*":"deny"}"#
            environment["OPENCODE_DISABLE_AUTOUPDATE"] = "1"
        }

        // Do not load instructions from a project or put dictated text in argv.
        let directory = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: directory, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: directory) }
        let limit = 1024 * 1024
        let reply = BoundedProcessRunner.run(executable.path, arguments, timeout: 45, maxOutputBytes: limit,
                                             environment: environment, cancellation: cancellation,
                                             input: input, workingDirectory: directory)
        guard !cancellation.isCancelled else { throw CancellationError() }
        guard reply.status == 0, !reply.timedOut, reply.output.count < limit else { throw URLError(.badServerResponse) }
        return try cliResult(reply.output)
    }
}
