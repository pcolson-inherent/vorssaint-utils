// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct PanelMeetingView: View {
    @ObservedObject private var service = MeetingService.shared
    @ObservedObject private var speechModels = MeetingModelManager.shared
    @ObservedObject private var l10n = L10n.shared
    @AppStorage(DefaultsKey.meetingSpokenLocale) private var locale = Locale.current.identifier
    @AppStorage(DefaultsKey.meetingTranscriptionModel) private var speechModelID = MeetingSpeechModel.apple.id
    @State private var title = ""
    @State private var showingOptions = false
    @State private var selectedWindowID: CGWindowID?
    @State private var visualEnabled = false
    @State private var borderColor: MeetingVisualEvidence.BorderColor = .automatic
    private var selectedWindow: MeetingWindowCapture.Window? {
        service.visualWindows.first { $0.id == selectedWindowID }
    }
    private var visual: MeetingVisualStrings { FeatureStrings.meetingVisuals(l10n.language) }
    var onClose: () -> Void

    private var text: MeetingStrings { FeatureStrings.meetings(l10n.language) }
    private var flow: MeetingFlowStrings { FeatureStrings.meetingFlow(l10n.language) }
    private var models: MeetingModelStrings { FeatureStrings.meetingModels(l10n.language) }
    private var cancel: String { FeatureStrings.recorder(l10n.language).cancelButton }
    private var canStart: Bool {
        !service.isBusy && speechModels.busyID == nil
            && (!visualEnabled || selectedWindow != nil)
            && speechModels.installed.contains(speechModelID)
            && (speechModelID == MeetingSpeechModel.apple.id || speechModels.engineAvailable)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label(text.title, systemImage: "waveform.badge.mic")
                    .font(.system(size: 12, weight: .semibold))
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "chevron.left.circle.fill").foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help(SettingsNavigationStrings.localized(l10n.language).back)
                .accessibilityLabel(SettingsNavigationStrings.localized(l10n.language).back)
            }
            VStack(alignment: .leading, spacing: 8) {
                recordingControls
                if service.phase == .idle {
                    Text((Locale.current.localizedString(forIdentifier: locale) ?? locale) + " · "
                        + (MeetingSpeechModel.all.first { $0.id == speechModelID }?.name ?? models.unavailable))
                        .font(.system(size: 10)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    DisclosureGroup(flow.options, isExpanded: $showingOptions) {
                        Picker(models.select, selection: $speechModelID) {
                            ForEach(MeetingSpeechModel.all) { model in
                                Text(model.name).tag(model.id)
                                    .disabled(!speechModels.installed.contains(model.id))
                            }
                        }
                        .labelsHidden()
                        .disabled(speechModels.busyID != nil)
                        Toggle(visual.enable, isOn: $visualEnabled)
                        if visualEnabled {
                            Text(visual.explanation).font(.system(size: 10)).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            Picker(visual.border, selection: $borderColor) {
                                Text(visual.automatic).tag(MeetingVisualEvidence.BorderColor.automatic)
                                Text(visual.purple).tag(MeetingVisualEvidence.BorderColor.purple)
                                Text(visual.blue).tag(MeetingVisualEvidence.BorderColor.blue)
                                Text(visual.green).tag(MeetingVisualEvidence.BorderColor.green)
                            }
                        }
                    }
                    .font(.system(size: 10.5))
                    if speechModels.busyID != nil {
                        ProgressView().controlSize(.small)
                    } else if !speechModels.installed.contains(speechModelID) {
                        Text(models.unavailable).font(.system(size: 10)).foregroundStyle(.orange)
                    } else if speechModelID != MeetingSpeechModel.apple.id && !speechModels.engineAvailable {
                        Text(models.runtime).font(.system(size: 10)).foregroundStyle(.orange)
                    }
                }
            }
            .panelCard()
            if let error = service.errorMessage {
                Text(error).font(.system(size: 10.5)).foregroundStyle(.red).textSelection(.enabled)
            }
            if let error = speechModels.errorMessage {
                Text(error).font(.system(size: 10.5)).foregroundStyle(.red).textSelection(.enabled)
            }
            if !service.documents.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text(flow.recent).font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                    ForEach(Array(service.documents.prefix(3))) { document in
                        Button {
                            service.selectedID = document.id
                            openWindow()
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(document.title).font(.system(size: 11)).lineLimit(1)
                                Text(document.startedAt, format: .dateTime.day().month().hour().minute())
                                    .font(.system(size: 9.5)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(service.isBusy)
                    }
                }
                .panelCard()
            }
            Button(action: openWindow) {
                Label(text.open, systemImage: "arrow.up.forward.app")
                    .font(.system(size: 11))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: service.phase) { previous, current in
            if current == .idle || current == .transcribing,
               previous == .starting || previous == .recording || previous == .stopping {
                selectedWindowID = nil
                visualEnabled = false
            }
        }
        .onAppear {
            service.refreshDocuments()
            if !service.isBusy { speechModels.refresh() }
        }
    }

    @ViewBuilder private var recordingControls: some View {
        switch service.phase {
        case .idle:
            TextField(MeetingWindowCapture.meetingTitle(manual: "", window: selectedWindow,
                fallback: flow.optionalTitle), text: $title)
                .textFieldStyle(.roundedBorder).font(.system(size: 11))
            MeetingWindowPicker(selectedID: $selectedWindowID)
            Text(flow.consentNotice).font(.system(size: 10.5)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(flow.start) { startRecording() }
                .buttonStyle(.borderedProminent).controlSize(.small).disabled(!canStart)
        case .recording:
            HStack {
                Label(flow.recording, systemImage: "record.circle.fill").foregroundStyle(.red)
                Spacer()
                if let started = service.recordingStartedAt {
                    Text(started, style: .timer).monospacedDigit()
                }
            }.font(.system(size: 11, weight: .medium))
            Text(flow.afterStop).font(.system(size: 10)).foregroundStyle(.secondary)
            Button(flow.stopAndTranscribe) { service.stop(transcribeAfterwards: true) }
                .buttonStyle(.borderedProminent).tint(.red).controlSize(.small)
        case .starting, .stopping, .transcribing, .chatting:
            HStack {
                ProgressView().controlSize(.small)
                Text(service.phase == .starting ? flow.starting
                    : service.phase == .stopping ? flow.saving
                    : service.phase == .transcribing ? flow.transcribing : text.busy)
                    .font(.system(size: 10.5))
            }
            if service.phase == .transcribing && !service.progress.isEmpty {
                Text(service.progress).font(.system(size: 10)).foregroundStyle(.secondary)
            }
            if service.phase == .starting {
                Button(cancel) { service.stop() }.controlSize(.small)
            } else if service.phase == .transcribing || service.phase == .chatting {
                Button(cancel) { service.cancelWork() }.controlSize(.small)
            }
        }
    }

    private func startRecording() {
        guard canStart else { return }
        service.record(title: title, locale: locale, transcriptionModelID: speechModelID,
            selectedWindow: selectedWindow, visualWindow: visualEnabled ? selectedWindow : nil,
            borderColor: borderColor)
    }

    private func openWindow() {
        appDelegate()?.closePopover()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { service.show() }
    }
}
