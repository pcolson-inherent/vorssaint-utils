// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CryptoKit
import Foundation

struct MeetingSpeechModel: Identifiable, Equatable {
    let id: String
    let name: String
    let filename: String?
    let bytes: Int64
    let sha256: String?

    struct Guidance: Equatable {
        enum Quality: Int, CaseIterable {
            case basic = 2, good, high, veryHigh
        }
        enum Speed: Int, CaseIterable {
            case slow = 1, moderate = 3, fast, veryFast
        }
        let quality: Quality
        let speed: Speed
    }

    // Editorial tiers from upstream model-family tradeoffs, not measured Mac performance.
    var guidance: Guidance? {
        switch id {
        case "whisper-tiny": return .init(quality: .basic, speed: .veryFast)
        case "whisper-base": return .init(quality: .good, speed: .fast)
        case "whisper-small": return .init(quality: .high, speed: .moderate)
        case "whisper-turbo": return .init(quality: .veryHigh, speed: .fast)
        case "whisper-large-v3": return .init(quality: .veryHigh, speed: .slow)
        default: return nil
        }
    }

    static let guidanceSource = URL(string: "https://github.com/openai/whisper#available-models-and-languages")!

    static let apple = MeetingSpeechModel(id: "apple-speech", name: "Apple Speech",
        filename: nil, bytes: 0, sha256: nil)
    // Immutable upstream revision and Git LFS SHA-256 values, not mutable main URLs.
    static let revision = "5359861c739e955e79d9a303bcbc70fb988958b1"
    static let all: [MeetingSpeechModel] = [
        apple,
        .init(id: "whisper-tiny", name: "Whisper Tiny", filename: "ggml-tiny.bin",
            bytes: 77_691_713, sha256: "be07e048e1e599ad46341c8d2a135645097a538221678b7acdd1b1919c6e1b21"),
        .init(id: "whisper-base", name: "Whisper Base", filename: "ggml-base.bin",
            bytes: 147_951_465, sha256: "60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe"),
        .init(id: "whisper-small", name: "Whisper Small", filename: "ggml-small.bin",
            bytes: 487_601_967, sha256: "1be3a9b2063867b937e64e2ec7483364a79917e157fa98c5d94b5c1fffea987b"),
        .init(id: "whisper-turbo", name: "Whisper Large v3 Turbo · Q5", filename: "ggml-large-v3-turbo-q5_0.bin",
            bytes: 574_041_195, sha256: "394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2"),
        .init(id: "whisper-large-v3", name: "Whisper Large v3", filename: "ggml-large-v3.bin",
            bytes: 3_095_033_483, sha256: "64d182b440b98d5203c4f9bd541544d84c605196c4f7b845dfa11fb23594d1e2"),
    ]

    var downloadURL: URL? {
        guard let filename, filename == (filename as NSString).lastPathComponent,
              !filename.isEmpty, bytes > 0, sha256?.count == 64 else { return nil }
        return URL(string: "https://huggingface.co/ggerganov/whisper.cpp/resolve/\(Self.revision)/\(filename)")
    }

    static func find(_ id: String) throws -> MeetingSpeechModel {
        guard let model = all.first(where: { $0.id == id }) else { throw MeetingError.speechModelUnavailable }
        return model
    }

    static func allowsDownloadURL(_ url: URL) -> Bool {
        guard url.scheme == "https", url.user == nil, url.password == nil,
              url.port == nil || url.port == 443, let host = url.host?.lowercased()
        else { return false }
        return host == "huggingface.co" || host.hasSuffix(".huggingface.co") || host.hasSuffix(".hf.co")
    }
}

struct MeetingModelStore {
    let root: URL

    init(root: URL? = nil) {
        self.root = root ?? MeetingStore().root.deletingLastPathComponent()
            .appendingPathComponent("TranscriptionModels", isDirectory: true)
    }

    func url(for model: MeetingSpeechModel) throws -> URL {
        guard model.downloadURL != nil, let filename = model.filename else {
            throw MeetingError.speechModelUnavailable
        }
        return root.appendingPathComponent(filename)
    }

    static func verify(_ file: URL, model: MeetingSpeechModel,
                       checkCancellation: () throws -> Void = {}) throws {
        let attributes = try FileManager.default.attributesOfItem(atPath: file.path)
        guard (attributes[.size] as? NSNumber)?.int64Value == model.bytes,
              let expected = model.sha256 else { throw MeetingError.modelIntegrity }
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var digest = SHA256()
        while true {
            try checkCancellation()
            let data = try handle.read(upToCount: 1024 * 1024) ?? Data()
            if data.isEmpty { break }
            digest.update(data: data)
        }
        guard digest.finalize().map({ String(format: "%02x", $0) }).joined() == expected else {
            throw MeetingError.modelIntegrity
        }
    }

    func installVerified(_ temporary: URL, model: MeetingSpeechModel) throws {
        let destination = try url(for: model)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true,
            attributes: [.posixPermissions: 0o700])
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: temporary.path)
        if FileManager.default.fileExists(atPath: destination.path) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: temporary)
        } else { try FileManager.default.moveItem(at: temporary, to: destination) }
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: destination.path)
    }

    func delete(_ model: MeetingSpeechModel) throws {
        try FileManager.default.removeItem(at: url(for: model))
    }

    func verifiedURL(for model: MeetingSpeechModel) async throws -> URL {
        let file = try url(for: model)
        let work = Task.detached(priority: .userInitiated) {
            try Self.verify(file, model: model, checkCancellation: { try Task.checkCancellation() })
            return file
        }
        return try await withTaskCancellationHandler {
            try await work.value
        } onCancel: { work.cancel() }
    }
}
