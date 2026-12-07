// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Speech
import SwiftUI

struct MeetingView: View {
    @ObservedObject private var service = MeetingService.shared
    @ObservedObject private var l10n = L10n.shared
    @State private var title = ""
    @AppStorage(DefaultsKey.meetingSpokenLocale) private var locale = Locale.current.identifier
    @AppStorage(DefaultsKey.meetingOllamaModel) private var model = ""
    @AppStorage(DefaultsKey.meetingSummaryEngine) private var summaryEngine = MeetingSummaryEngine.apple
    @State private var question = ""
    @State private var selectedTab = 0
    @State private var confirmingDelete = false
    @State private var showingModels = false
    @AppStorage(DefaultsKey.meetingTranscriptionModel) private var speechModelID = MeetingSpeechModel.apple.id
    @State private var showingOptions = false
    @State private var pendingSpeechModelID: String?
    @State private var catalogSelection: String?
    @State private var catalogForNewMeeting = true
    @ObservedObject private var speechModels = MeetingModelManager.shared
    @State private var visualEnabled = false
    @State private var visualWindowID: CGWindowID?
    @State private var borderColor: MeetingVisualEvidence.BorderColor = .automatic

    private var text: MeetingStrings { FeatureStrings.meetings(l10n.language) }
    private var recorder: RecorderFeatureStrings { FeatureStrings.recorder(l10n.language) }
    private var visual: MeetingVisualStrings { FeatureStrings.meetingVisuals(l10n.language) }
    private var models: MeetingModelStrings { FeatureStrings.meetingModels(l10n.language) }
    private var flow: MeetingFlowStrings { FeatureStrings.meetingFlow(l10n.language) }
    private var summary: MeetingSummaryStrings { FeatureStrings.meetingSummary(l10n.language) }
    private var visualWindow: MeetingWindowCapture.Window? {
        service.visualWindows.first { $0.id == visualWindowID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                if service.phase == .idle {
                    TextField(MeetingWindowCapture.meetingTitle(manual: "", window: visualWindow,
                        fallback: flow.optionalTitle), text: $title)
                } else {
                    Text(service.selected?.title ?? text.title).font(.headline).lineLimit(1)
                    Spacer()
                }
                recordingControl
            }
            if service.phase == .idle {
                MeetingWindowPicker(selectedID: $visualWindowID)
                Text(flow.consentNotice).font(.caption).foregroundStyle(.secondary)
            }
            if service.phase == .idle {
                DisclosureGroup(isExpanded: $showingOptions) {
                    captureOptions
                } label: {
                    HStack {
                        Text(flow.options)
                        Spacer()
                        Text((Locale.current.localizedString(forIdentifier: locale) ?? locale) + " · "
                            + (MeetingSpeechModel.all.first { $0.id == speechModelID }?.name ?? models.unavailable))
                            .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                if speechModels.busyID == nil,
                   !speechModels.installed.contains(speechModelID) {
                    Button(models.unavailable) { catalogForNewMeeting = true; showingModels = true }
                        .font(.caption).foregroundStyle(.orange)
                } else if speechModelID != MeetingSpeechModel.apple.id && !speechModels.engineAvailable {
                    Button(models.runtime) { catalogForNewMeeting = true; showingModels = true }
                        .font(.caption).foregroundStyle(.orange)
                }
                if let window = visualWindow {
                    Label(window.label, systemImage: "viewfinder")
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            if service.isBusy {
                HStack {
                    if service.phase == .recording {
                        Label(flow.recording, systemImage: "record.circle.fill").foregroundStyle(.red)
                        if let started = service.recordingStartedAt {
                            Text(started, style: .timer).monospacedDigit()
                        }
                    } else {
                        ProgressView().controlSize(.small)
                        Text(statusText + " " + service.progress)
                    }
                }
            }
            if let error = service.errorMessage {
                Text(error).font(.callout).foregroundStyle(.red).textSelection(.enabled)
            }
            if let error = speechModels.errorMessage {
                Text(error).font(.callout).foregroundStyle(.red).textSelection(.enabled)
            }
            if let status = service.visualStatus {
                Label(status, systemImage: "viewfinder").font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            HSplitView {
                List(selection: $service.selectedID) {
                    ForEach(service.documents) { document in
                        VStack(alignment: .leading) {
                            Text(document.title).lineLimit(1)
                            Text(document.startedAt, format: .dateTime.day().month().hour().minute())
                                .font(.caption).foregroundStyle(.secondary)
                        }.tag(document.id)
                    }
                }
                .frame(minWidth: 180, idealWidth: 210, maxWidth: 260)
                .disabled(service.isBusy)
                if let document = service.selected {
                    detail(document).frame(minWidth: 450, maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ContentUnavailableView(text.title, systemImage: "waveform",
                        description: Text(service.phase == .recording ? flow.afterStop
                            : service.isBusy ? statusText : flow.empty))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .padding(18)
        .onChange(of: service.selectedID) { _, _ in
            selectedTab = 0
            question = ""
        }
        .onChange(of: service.selected?.state) { _, current in
            if current != .ready { selectedTab = 0 }
        }
        .onChange(of: service.phase) { previous, current in
            if current == .starting || current == .transcribing { selectedTab = 0 }
            if current == .idle || current == .transcribing,
               previous == .starting || previous == .recording || previous == .stopping {
                visualEnabled = false
                visualWindowID = nil
            }
        }
        .onAppear {
            speechModels.refresh()
            let supported = SFSpeechRecognizer.supportedLocales()
            if !supported.contains(where: { $0.identifier == locale }),
               let match = supported.sorted(by: { $0.identifier < $1.identifier })
                .first(where: { $0.language.languageCode == Locale.current.language.languageCode }) {
                locale = match.identifier
            }
        }
        .alert(text.delete, isPresented: $confirmingDelete) {
            Button(text.delete, role: .destructive) { service.deleteSelected() }
            Button(recorder.cancelButton, role: .cancel) {}
        }
        .sheet(isPresented: $showingModels, onDismiss: {
            if let id = catalogSelection {
                catalogSelection = nil
                if catalogForNewMeeting { speechModelID = id }
                else { selectSpeechModel(id) }
            }
        }) {
            MeetingModelCatalog(selectedID: catalogForNewMeeting
                ? speechModelID : (service.selected?.effectiveTranscriptionModelID ?? speechModelID)) { id in
                catalogSelection = id
                showingModels = false
            }
        }
        .alert(models.restart, isPresented: Binding(
            get: { pendingSpeechModelID != nil },
            set: { if !$0 { pendingSpeechModelID = nil } })) {
            Button(models.restart, role: .destructive) {
                if let id = pendingSpeechModelID {
                    service.selectTranscriptionModel(id, restarting: true)
                    pendingSpeechModelID = nil
                }
            }
            Button(recorder.cancelButton, role: .cancel) { pendingSpeechModelID = nil }
        } message: { Text(models.restartWarning) }
    }

    @ViewBuilder private var recordingControl: some View {
        switch service.phase {
        case .idle:
            Button(flow.start) {
                service.record(title: title, locale: locale, transcriptionModelID: speechModelID,
                    selectedWindow: visualWindow,
                    visualWindow: visualEnabled ? visualWindow : nil, borderColor: borderColor)
            }
            .buttonStyle(.borderedProminent)
            .help(flow.consentNotice)
            .disabled((visualEnabled && visualWindow == nil) || speechModels.busyID != nil
                || !speechModels.installed.contains(speechModelID)
                || (speechModelID != MeetingSpeechModel.apple.id && !speechModels.engineAvailable))
        case .recording:
            Button(flow.stopAndTranscribe) { service.stop(transcribeAfterwards: true) }
                .buttonStyle(.borderedProminent).tint(.red)
        case .starting:
            Button(recorder.cancelButton) { service.stop() }
        case .transcribing, .chatting:
            Button(recorder.cancelButton) { service.cancelWork() }
        case .stopping:
            EmptyView()
        }
    }

    private var statusText: String {
        switch service.phase {
        case .starting: return flow.starting
        case .stopping: return flow.saving
        case .transcribing: return flow.transcribing
        case .chatting where !service.progress.isEmpty: return ""
        default: return text.busy
        }
    }

    private var captureOptions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(text.description).font(.caption).foregroundStyle(.secondary)
            HStack {
                Picker(text.language, selection: $locale) {
                    ForEach(SFSpeechRecognizer.supportedLocales().sorted { $0.identifier < $1.identifier },
                            id: \.identifier) { language in
                        Text(Locale.current.localizedString(forIdentifier: language.identifier)
                            ?? language.identifier).tag(language.identifier)
                    }
                }.frame(maxWidth: 250)
                Picker(models.select, selection: $speechModelID) {
                    ForEach(MeetingSpeechModel.all) { model in
                        Text(model.name).tag(model.id).disabled(!speechModels.installed.contains(model.id))
                    }
                }.disabled(speechModels.busyID != nil)
                Button {
                    catalogForNewMeeting = true
                    showingModels = true
                } label: { Image(systemName: "arrow.down.circle") }.help(models.title)
            }
            Toggle(visual.enable, isOn: $visualEnabled)
            if visualEnabled {
                Text(visual.explanation).font(.caption).foregroundStyle(.secondary)
                Picker(visual.border, selection: $borderColor) {
                    Text(visual.automatic).tag(MeetingVisualEvidence.BorderColor.automatic)
                                Text(visual.purple).tag(MeetingVisualEvidence.BorderColor.purple)
                    Text(visual.blue).tag(MeetingVisualEvidence.BorderColor.blue)
                    Text(visual.green).tag(MeetingVisualEvidence.BorderColor.green)
                }
            }
        }.padding(.top, 8).disabled(service.isBusy)
    }

    private func selectSpeechModel(_ id: String) {
        if let document = service.selected, !document.transcribedChunks.isEmpty,
           document.effectiveTranscriptionModelID != id {
            pendingSpeechModelID = id
        } else {
            if service.selected != nil { service.selectTranscriptionModel(id) }
        }
    }

    private func detail(_ document: MeetingDocument) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Locale.current.localizedString(forIdentifier: document.locale) ?? document.locale)
                .font(.caption).foregroundStyle(.secondary)
            HStack {
                Text(document.title).font(.headline)
                Spacer()
                if !service.isBusy && document.state != .recording
                    && (document.state != .ready || document.segments.isEmpty) {
                    Button(text.transcribe) { service.transcribeSelected() }
                        .buttonStyle(.borderedProminent)
                        .disabled(service.isBusy || speechModels.busyID != nil
                            || !speechModels.installed.contains(document.effectiveTranscriptionModelID)
                            || (document.effectiveTranscriptionModelID != MeetingSpeechModel.apple.id
                                && !speechModels.engineAvailable))
                }
                Menu {
                    Button(text.export) { service.exportSelected() }.disabled(document.segments.isEmpty)
                    Button(text.reveal) { service.revealSelected() }
                    Button(text.delete, role: .destructive) { confirmingDelete = true }
                        .disabled(service.isBusy)
                } label: { Image(systemName: "ellipsis.circle") }
            }
            DisclosureGroup(flow.sessionOptions) {
                HStack {
                    Picker(models.select, selection: Binding(
                        get: { document.effectiveTranscriptionModelID },
                        set: { selectSpeechModel($0) })) {
                        ForEach(MeetingSpeechModel.all) { model in
                            Text(model.name).tag(model.id)
                                .disabled(!speechModels.installed.contains(model.id))
                        }
                    }.disabled(service.isBusy || speechModels.busyID != nil)
                    Button {
                        catalogForNewMeeting = false
                        showingModels = true
                    } label: { Image(systemName: "arrow.down.circle") }
                        .help(models.title).disabled(service.isBusy)
                }
            }
            if speechModels.busyID == nil,
               !speechModels.installed.contains(document.effectiveTranscriptionModelID) {
                Text(models.unavailable).font(.caption).foregroundStyle(.orange)
            }
            if document.effectiveTranscriptionModelID != MeetingSpeechModel.apple.id,
               !speechModels.engineAvailable {
                Text(models.runtime).font(.caption).foregroundStyle(.orange)
            }
            if let issue = document.captureIssue {
                Text(issue).font(.caption).foregroundStyle(.orange).textSelection(.enabled)
            }
            if let issue = document.visualIssue {
                Text(issue).font(.caption).foregroundStyle(.orange).textSelection(.enabled)
            }
            let suggestions = document.visualSuggestions
            TabView(selection: $selectedTab) {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 12) {
                        if !suggestions.isEmpty {
                            Button(String(format: visual.applyAllFormat, suggestions.count)) {
                                service.applyVisualSuggestions()
                            }
                            .disabled(service.isBusy)
                        }
                        if document.segments.isEmpty {
                            Text(service.phase == .stopping ? flow.saving
                                : service.phase == .transcribing ? flow.transcribing
                                : document.state == .recording ? flow.afterStop
                                : document.state == .ready ? flow.noSpeech : text.speechExplanation)
                                .font(.callout).foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        ForEach(document.segments) { segment in
                            MeetingSegmentRow(segment: segment, text: text, visual: visual,
                                suggestion: suggestions[segment.id])
                                .disabled(service.isBusy)
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading).padding(10)
                }.tabItem { Text(text.title) }.tag(0)
                if document.state == .ready && !document.segments.isEmpty {
                    summaryTab(document)
                        .padding(10)
                        .tabItem { Text(summary.tab) }.tag(1)
                    VStack {
                        localModelField
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 12) {
                                ForEach(document.messages) { message in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(message.role == "user" ? text.selfVoice : "Ollama").font(.caption.bold())
                                        Text(message.content).textSelection(.enabled)
                                    }.frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }.padding(10)
                        }
                        HStack {
                            TextField(text.question, text: $question, axis: .vertical)
                                .lineLimit(1...4).disabled(service.isBusy)
                            Button(text.ask) { service.ask(question, model: model) }
                                .disabled(service.isBusy
                                    || question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                    || model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    .padding(10)
                    .tabItem { Text(text.ask) }.tag(2)
                }
            }
        }.padding(.leading, 12)
    }

    private var localModelField: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text.localModel).font(.caption).foregroundStyle(.secondary)
            TextField(text.model, text: $model).disabled(service.isBusy)
        }
    }

    private func summaryTab(_ document: MeetingDocument) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker(summary.engine, selection: $summaryEngine) {
                Text(summary.appleEngine).tag(MeetingSummaryEngine.apple)
                Text(summary.ollamaEngine).tag(MeetingSummaryEngine.ollama)
            }
            .pickerStyle(.segmented).fixedSize().disabled(service.isBusy)
            let appleIssue = summaryEngine == .apple
                ? summary.message(for: MeetingAppleSummarizer.status(locale: document.locale)) : nil
            if summaryEngine == .ollama {
                localModelField
            } else if let appleIssue {
                Text(appleIssue).font(.caption).foregroundStyle(.orange)
            }
            HStack {
                Button(document.summary == nil ? summary.generate : summary.regenerate) {
                    service.summarize(engine: summaryEngine, model: model)
                }
                .buttonStyle(.borderedProminent)
                .disabled(service.isBusy || (summaryEngine == .apple ? appleIssue != nil
                    : model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty))
                Spacer()
                if let generated = document.summary {
                    Text(String(format: summary.generatedFormat, generated.model) + " · "
                        + generated.createdAt.formatted(.dateTime.day().month().hour().minute()))
                        .font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            if document.summaryIsStale {
                Text(summary.stale).font(.caption).foregroundStyle(.orange)
            }
            ScrollView {
                if let generated = document.summary {
                    Text((try? AttributedString(markdown: generated.text, options: .init(
                        interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(generated.text))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                } else {
                    Text(summary.explanation).font(.callout).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(10)
                }
            }
        }
    }
}

private struct MeetingSegmentRow: View {
    let segment: MeetingDocument.Segment
    let text: MeetingStrings
    let visual: MeetingVisualStrings
    let suggestion: String?
    @State private var speaker = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(MeetingDocument.timestamp(segment.start)).font(.caption.monospacedDigit())
                TextField(segment.source == .microphone ? text.selfVoice : text.remoteVoice, text: $speaker)
                    .textFieldStyle(.plain)
                    .onSubmit { MeetingService.shared.setSpeaker(speaker, segmentID: segment.id) }
            }.foregroundStyle(.secondary)
            Text(segment.text).textSelection(.enabled)
            if let suggestion {
                HStack {
                    Text(String(format: visual.suggestionFormat, suggestion))
                        .font(.caption).foregroundStyle(.secondary)
                    Button(visual.confirm) { MeetingService.shared.confirmVisualSpeaker(segmentID: segment.id) }
                    Button(FeatureStrings.recorder(L10n.shared.language).cancelButton) {
                        MeetingService.shared.dismissVisualSpeaker(segmentID: segment.id)
                    }
                }
            }
        }
        .onAppear { speaker = segment.speaker }
        .onChange(of: segment.speaker) { _, value in speaker = value }
    }
}
