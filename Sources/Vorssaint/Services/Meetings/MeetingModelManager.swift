// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Combine
import Foundation

private final class MeetingModelTransfer: @unchecked Sendable {
    private let lock = NSLock()
    private var cancelled = false

    func cancel() { lock.withLock { cancelled = true } }
    func check() throws {
        try lock.withLock { if cancelled { throw CancellationError() } }
    }
    func commit(_ body: () throws -> Void) throws {
        try lock.withLock {
            if cancelled { throw CancellationError() }
            try body()
        }
    }
}

@MainActor
final class MeetingModelManager: ObservableObject {
    static let shared = MeetingModelManager()
    private(set) static weak var existing: MeetingModelManager?
    @Published private(set) var installed: Set<String> = [MeetingSpeechModel.apple.id]
    @Published private(set) var busyID: String?
    @Published private(set) var progress: Double = 0
    @Published var errorMessage: String?
    @Published private(set) var engineAvailable = MeetingWhisperTranscriber.executable != nil
    private(set) var inUseID: String?

    let store = MeetingModelStore()
    private var generation = UUID()
    private var session: URLSession?
    private var transfer: MeetingModelTransfer?
    private var scan: Task<Void, Never>?

    private init() { Self.existing = self }

    func refresh() {
        guard AppFeature.meetingNotes.isAvailable, busyID == nil, inUseID == nil else { return }
        engineAvailable = MeetingWhisperTranscriber.executable != nil
        let id = UUID(), token = MeetingModelTransfer()
        generation = id
        transfer = token
        busyID = ""
        errorMessage = nil
        let store = store
        scan = Task {
            let result = await Task.detached {
                var installed: Set<String> = [MeetingSpeechModel.apple.id]
                var failed: [String] = []
                for model in MeetingSpeechModel.all where model.filename != nil {
                    do {
                        try token.check()
                        let file = try store.url(for: model)
                        guard FileManager.default.fileExists(atPath: file.path) else { continue }
                        try MeetingModelStore.verify(file, model: model, checkCancellation: token.check)
                        installed.insert(model.id)
                    } catch is CancellationError { break }
                    catch { failed.append(model.name) }
                }
                return (installed, failed)
            }.value
            guard !Task.isCancelled, generation == id else { return }
            installed = result.0
            if !result.1.isEmpty {
                errorMessage = FeatureStrings.meetingModels(L10n.shared.language).integrity
                    + " " + result.1.joined(separator: ", ")
            }
            busyID = nil
            transfer = nil
            scan = nil
        }
    }

    func download(_ model: MeetingSpeechModel) {
        guard AppFeature.meetingNotes.isAvailable else { return }
        guard busyID == nil, model.id != inUseID, let url = model.downloadURL else {
            errorMessage = FeatureStrings.meetings(L10n.shared.language).busy
            return
        }
        let id = UUID(), token = MeetingModelTransfer()
        generation = id
        transfer = token
        busyID = model.id
        progress = 0
        errorMessage = nil
        let store = store
        do {
            let delegate = try BoundedDownloadDelegate(byteLimit: model.bytes,
                allowsRedirect: MeetingSpeechModel.allowsDownloadURL,
                progress: { [weak self] received, _ in
                    Task { @MainActor in
                        guard let self, self.generation == id else { return }
                        self.progress = Double(received) / Double(model.bytes)
                    }
                },
                completion: { [weak self] temporary, response, error in
                    let outcome: Result<Void, Error>
                    do {
                        if let error { throw error }
                        guard let temporary, (response as? HTTPURLResponse)?.statusCode == 200 else {
                            throw MeetingError.invalidResponse
                        }
                        try MeetingModelStore.verify(temporary, model: model, checkCancellation: token.check)
                        try token.commit { try store.installVerified(temporary, model: model) }
                        outcome = .success(())
                    } catch { outcome = .failure(error) }
                    Task { @MainActor in
                        guard let self, self.generation == id else { return }
                        self.session?.invalidateAndCancel()
                        self.session = nil
                        self.transfer = nil
                        self.busyID = nil
                        switch outcome {
                        case .success: self.installed.insert(model.id)
                        case .failure(let error):
                            self.errorMessage = Self.describe(error)
                        }
                    }
                })
            let configuration = URLSessionConfiguration.ephemeral
            configuration.urlCache = nil
            configuration.httpShouldSetCookies = false
            configuration.urlCredentialStorage = nil
            configuration.timeoutIntervalForRequest = 60
            configuration.timeoutIntervalForResource = 3600
            let session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
            self.session = session
            session.dataTask(with: url).resume()
        } catch {
            busyID = nil
            transfer = nil
            errorMessage = Self.describe(error)
        }
    }

    func cancel() {
        generation = UUID()
        transfer?.cancel()
        transfer = nil
        scan?.cancel()
        scan = nil
        session?.invalidateAndCancel()
        session = nil
        busyID = nil
        progress = 0
    }

    func acquire(_ model: MeetingSpeechModel) throws {
        guard busyID == nil, inUseID == nil else { throw MeetingError.speechModelBusy }
        inUseID = model.id
    }

    func release() { inUseID = nil }

    func delete(_ model: MeetingSpeechModel) {
        guard AppFeature.meetingNotes.isAvailable else { return }
        do {
            guard busyID == nil, inUseID != model.id else { throw MeetingError.speechModelBusy }
            try store.delete(model)
            installed.remove(model.id)
            errorMessage = nil
        } catch { errorMessage = Self.describe(error) }
    }

    static func describe(_ error: Error) -> String {
        let text = FeatureStrings.meetingModels(L10n.shared.language)
        switch error {
        case MeetingError.modelIntegrity: return text.integrity
        case MeetingError.speechModelUnavailable: return text.unavailable
        case MeetingError.speechModelBusy: return FeatureStrings.meetings(L10n.shared.language).busy
        case MeetingError.modelLocked: return text.locked
        case MeetingError.whisperUnavailable: return text.runtime
        case MeetingError.whisperFailed(let output):
            return String(format: FeatureStrings.meetings(L10n.shared.language).failureFormat, output)
        default:
            return String(format: FeatureStrings.meetings(L10n.shared.language).failureFormat,
                          (error as NSError).localizedDescription)
        }
    }
}
