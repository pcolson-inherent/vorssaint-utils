// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import Carbon.HIToolbox
import Combine
import Security

final class DictationWorkspace: ObservableObject {
    static let shared = DictationWorkspace()
    struct Entry: Identifiable, Codable {
        let id: UUID
        let date: Date
        let app: String
        let original: String
        let result: String
    }

    private static let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.vorssaint.utils")
        .appendingPathComponent("Dictation")
    private static func read<T: Decodable>(_ name: String) -> T? {
        guard let data = try? Data(contentsOf: folder.appendingPathComponent(name)) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    @Published var options: DictationEditing = read("settings.json") ?? DictationEditing() {
        didSet {
            save(options, "settings.json")
            if !options.history && oldValue.history { clear() }
        }
    }
    @Published private(set) var entries: [Entry] = read("history.json") ?? []
    @Published var storageFailed = false

    private func save<T: Encodable>(_ value: T, _ name: String) {
        do {
            try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true,
                                                    attributes: [.posixPermissions: 0o700])
            var url = Self.folder.appendingPathComponent(name)
            try JSONEncoder().encode(value).write(to: url, options: .atomic)
            var flags = URLResourceValues()
            flags.isExcludedFromBackup = true
            try url.setResourceValues(flags)
        } catch { storageFailed = true }
    }

    func remember(original: String, result: String, app: String) {
        guard options.history else { return }
        entries.insert(Entry(id: UUID(), date: Date(), app: app, original: original, result: result), at: 0)
        entries = Array(entries.prefix(50))
        save(entries, "history.json")
    }

    func clear() {
        entries = []
        let url = Self.folder.appendingPathComponent("history.json")
        if FileManager.default.fileExists(atPath: url.path) {
            do { try FileManager.default.removeItem(at: url) } catch { storageFailed = true }
        }
    }

    // Bind each credential to a full endpoint. Changing providers cannot forward an old key.
    private static func query(_ url: URL) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: (Bundle.main.bundleIdentifier ?? "com.vorssaint.utils") + ".dictation",
         kSecAttrAccount as String: url.absoluteString]
    }

    static func store(_ key: String, for url: URL) -> Bool {
        var match = query(url)
        if key.isEmpty {
            let status = SecItemDelete(match as CFDictionary)
            return status == errSecSuccess || status == errSecItemNotFound
        }
        let changes = [kSecValueData as String: Data(key.utf8)]
        let status = SecItemUpdate(match as CFDictionary, changes as CFDictionary)
        guard status == errSecItemNotFound else { return status == errSecSuccess }
        match[kSecValueData as String] = Data(key.utf8)
        match[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(match as CFDictionary, nil) == errSecSuccess
    }

    static func key(for url: URL) throws -> String? {
        var match = query(url)
        match[kSecReturnData as String] = true
        var item: CFTypeRef?
        let status = SecItemCopyMatching(match as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data else { throw URLError(.userAuthenticationRequired) }
        return String(data: data, encoding: .utf8)
    }

    static func reference(pid: pid_t, options: DictationEditing) async -> (URL?, String) {
        var context = ""
        var page: URL?
        if options.screen || options.usesURLs {
            let app = AXUIElementCreateApplication(pid)
            func attribute(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
                AXUIElementSetMessagingTimeout(element, 0.15)
                var result: CFTypeRef?
                guard AXUIElementCopyAttributeValue(element, name as CFString, &result) == .success else { return nil }
                return result
            }
            func element(_ name: String) -> AXUIElement? {
                guard let value = attribute(app, name), CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
                return (value as! AXUIElement)
            }
            if let window = element(kAXFocusedWindowAttribute) {
                if options.usesURLs, let document = attribute(window, kAXDocumentAttribute) {
                    page = (document as? URL) ?? (document as? String).flatMap { URL(string: $0) }
                }
                if options.screen, let title = attribute(window, kAXTitleAttribute) as? String {
                    context = String(title.prefix(200))
                }
            }
            if options.screen, let field = element(kAXFocusedUIElementAttribute),
               attribute(field, kAXSubroleAttribute) as? String != "AXSecureTextField",
               let selection = attribute(field, kAXSelectedTextAttribute) as? String {
                context += "\n" + selection.prefix(1500)
            }
            if ClipboardHistorySensitiveText.looksSensitive(context) { context = "" }
        }
        if options.clipboard && !Task.isCancelled {
            let copied: String? = await withCheckedContinuation { continuation in
                GeneralPasteboardAccess.shared.async(timeout: 0.6, { _ -> String? in
                    let board = NSPasteboard.general
                    let count = board.changeCount
                    guard let types = board.types?.map(\.rawValue),
                          !ClipboardHistorySensitiveText.isConcealed(types),
                          !ClipboardHistorySensitiveText.isTransient(types),
                          let text = board.string(forType: .string), count == board.changeCount,
                          text.count <= 1500, !ClipboardHistorySensitiveText.looksSensitive(text) else { return nil }
                    return text
                }, then: { continuation.resume(returning: $0) })
            }
            if let copied { context += "\n" + copied }
        }
        return (page, context)
    }
}
