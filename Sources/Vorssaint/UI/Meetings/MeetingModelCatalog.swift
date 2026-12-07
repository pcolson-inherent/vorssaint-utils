// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct MeetingModelCatalog: View {
    let selectedID: String
    let onUse: (String) -> Void
    @ObservedObject private var manager = MeetingModelManager.shared
    @ObservedObject private var brew = HomebrewManager.shared
    @ObservedObject private var l10n = L10n.shared
    @Environment(\.dismiss) private var dismiss
    @State private var deleting: MeetingSpeechModel?
    @State private var showDetails = false
    @State private var requestedEngine = false
    private var text: MeetingModelStrings { FeatureStrings.meetingModels(l10n.language) }
    private var ratings: MeetingModelRatingStrings { FeatureStrings.meetingModelRatings(l10n.language) }
    private var cancel: String { FeatureStrings.recorder(l10n.language).cancelButton }
    private let runtime = HomebrewPackage(kind: .formula, name: "whisper.cpp",
        displayName: "whisper.cpp", desc: nil, installedVersion: nil, stableVersion: nil, homepage: nil)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(text.title, systemImage: "waveform").font(.title2.bold())
                Spacer()
                Button { dismiss() } label: { Image(systemName: "xmark.circle") }
                    .accessibilityLabel(cancel)
                    .keyboardShortcut(.cancelAction)
            }
            Text(text.privacy).font(.callout).foregroundStyle(.secondary)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(ratings.disclaimer).font(.caption).foregroundStyle(.secondary)
                    Link(ratings.reference, destination: MeetingSpeechModel.guidanceSource).font(.caption)
                    ForEach(MeetingSpeechModel.all) { model in card(model) }
                    Divider()
                    Text(text.whisperInfo).font(.callout)
                    if !manager.engineAvailable {
                        Text(text.runtime).font(.caption).foregroundStyle(.secondary)
                        Text("brew install whisper.cpp").font(.caption.monospaced()).textSelection(.enabled)
                        if brew.brewPath != nil {
                            Button(text.install) {
                                requestedEngine = true
                                brew.install(runtime)
                            }.disabled(brew.isBusy)
                        } else {
                            Button(l10n.s.homebrewInstallHomebrew) {
                                requestedEngine = true
                                brew.openHomebrewInstaller()
                            }
                            Text(brew.didOpenInstaller
                                ? l10n.s.homebrewInstallHomebrewOpened : l10n.s.homebrewInstallHomebrewCaption)
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    if let status = brew.operationStatus, status.package?.id == runtime.id {
                        HomebrewOperationStatusView(status: status, log: brew.log,
                            terminalFallbackCommand: brew.terminalFallbackCommand, compact: true,
                            showDetails: $showDetails,
                            onCancel: {
                                if brew.operation?.package?.id == runtime.id { brew.cancelOperation() }
                            },
                            onClear: { brew.clearLog() },
                            onOpenTerminal: { brew.openTerminalFallback() })
                    }
                    if let error = brew.errorMessage,
                       requestedEngine || brew.operationStatus?.package?.id == runtime.id {
                        Text(error).font(.caption).foregroundStyle(.red).textSelection(.enabled)
                    }
                }.padding(2)
            }
            if let error = manager.errorMessage {
                Text(error).font(.caption).foregroundStyle(.red).textSelection(.enabled)
            }
            HStack {
                if manager.busyID == "" {
                    ProgressView().controlSize(.small)
                    Button(cancel) { manager.cancel() }
                }
                Spacer()
                Button(text.refresh) {
                    brew.refreshAvailability()
                    manager.refresh()
                }.disabled(manager.busyID != nil)
            }
        }
        .padding(22)
        .frame(width: 650, height: 680)
        .onAppear { brew.refreshAvailability(); manager.refresh() }
        .onChange(of: brew.operationStatus?.result) { _, _ in
            if brew.operationStatus?.package?.id == runtime.id { manager.refresh() }
        }
        .alert(text.delete, isPresented: Binding(
            get: { deleting != nil }, set: { if !$0 { deleting = nil } })) {
            Button(text.delete, role: .destructive) {
                if let model = deleting { manager.delete(model) }
                deleting = nil
            }
            Button(cancel, role: .cancel) { deleting = nil }
        } message: { Text(deleting?.name ?? "") }
    }

    private func card(_ model: MeetingSpeechModel) -> some View {
        let installed = manager.installed.contains(model.id)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(model.name).font(.headline)
                if model.id == selectedID { Image(systemName: "checkmark.circle.fill").foregroundStyle(.tint) }
                Spacer()
                if model == .apple {
                    Text(text.integrated).font(.caption).foregroundStyle(.secondary)
                } else {
                    Text(ByteCountFormatter.string(fromByteCount: model.bytes, countStyle: .file))
                        .font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
            }
            Text(text.description(for: model.id)).font(.callout).foregroundStyle(.secondary)
            HStack(alignment: .top, spacing: 24) {
                rating(ratings.quality, level: model.guidance?.quality.rawValue,
                    value: model.guidance.map { ratings.qualityLabel($0.quality) } ?? ratings.notRated)
                rating(ratings.speed, level: model.guidance?.speed.rawValue,
                    value: model.guidance.map { ratings.speedLabel($0.speed) } ?? ratings.notRated)
            }.padding(.vertical, 4)
            HStack {
                if manager.busyID == model.id {
                    ProgressView(value: manager.progress)
                    Text(manager.progress, format: .percent.precision(.fractionLength(0)))
                        .font(.caption.monospacedDigit())
                    Button(cancel) { manager.cancel() }
                } else if installed {
                    if model != .apple {
                        Label(text.downloaded, systemImage: "checkmark.circle")
                            .font(.caption).foregroundStyle(.secondary)
                        Button(text.delete, role: .destructive) { deleting = model }
                            .disabled(manager.busyID != nil || manager.inUseID == model.id)
                    }
                    Spacer()
                    Button(text.use) { onUse(model.id) }.disabled(manager.busyID != nil)
                } else {
                    Button(text.download) { manager.download(model) }.disabled(manager.busyID != nil)
                }
            }
        }
        .padding(14)
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10)
            .stroke(model.id == selectedID ? Color.accentColor : Color.secondary.opacity(0.2)))
    }

    private func rating(_ title: String, level: Int?, value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(title).foregroundStyle(.secondary)
                Spacer(minLength: 0)
                Text(value).fontWeight(.medium)
            }.font(.caption)
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { step in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(level.map { step <= $0 } == true
                            ? Color.accentColor : Color.secondary.opacity(0.15))
                        .frame(height: 5)
                }
            }.accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}
