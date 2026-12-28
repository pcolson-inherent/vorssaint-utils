// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct DictationSettings: View {
    @State private var showAllModels = false
    @ObservedObject private var l10n = L10n.shared
    @ObservedObject private var dictation = DictationService.shared
    @AppStorage(DefaultsKey.dictationShortcutEnabled) private var shortcutEnabled = true
    @AppStorage(DefaultsKey.dictationModelVariant) private var modelVariant =
        DictationSupport.ModelChoice.base.rawValue
    @AppStorage(DefaultsKey.dictationLanguageMode) private var languageMode =
        DictationSupport.LanguageMode.matchApp.rawValue
    @AppStorage(DefaultsKey.dictationActivationMode) private var activationModeRaw =
        DictationSupport.ActivationMode.hold.rawValue
    @AppStorage(DefaultsKey.dictationAutomaticPunctuation) private var automaticPunctuation = true

    private var strings: DictationFeatureStrings { FeatureStrings.dictation(l10n.language) }

    var body: some View {
        Form {
            Section {
                Text(strings.settingsIntro)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Toggle(strings.shortcutToggle, isOn: $shortcutEnabled)
                    .onChange(of: shortcutEnabled) { _, _ in
                        DictationService.shared.syncWithPreferences()
                    }
                ShortcutPreferenceRow(role: .dictation, isEnabled: shortcutEnabled) {
                    DictationService.shared.syncWithPreferences()
                }
                if shortcutEnabled, dictation.shortcutRegistrationFailed {
                    Text(l10n.s.shortcutUnavailable)
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            } header: {
                Text(strings.shortcutSection)
            }

            Section {
                Text(strings.activationCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Picker(selection: $activationModeRaw) {
                    Text(strings.activationHold)
                        .tag(DictationSupport.ActivationMode.hold.rawValue)
                    Text(strings.activationToggle)
                        .tag(DictationSupport.ActivationMode.toggle.rawValue)
                } label: {
                    Text(strings.activationSection)
                }
                .pickerStyle(.inline)
                .onChange(of: activationModeRaw) { _, _ in
                    DictationService.shared.syncWithPreferences()
                }

                Text(activationModeRaw == DictationSupport.ActivationMode.toggle.rawValue
                     ? strings.activationToggleDetail
                     : strings.activationHoldDetail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(strings.activationSection)
            }

            Section {
                if dictation.selectedVariant.isMultilingual {
                    Toggle(strings.detectLanguage, isOn: Binding(
                        get: { languageMode == DictationSupport.LanguageMode.detect.rawValue },
                        set: { languageMode = ($0 ? DictationSupport.LanguageMode.detect : .matchApp).rawValue }
                    ))
                }
                Toggle(strings.automaticPunctuation, isOn: $automaticPunctuation)
                Text(strings.automaticPunctuationCaption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text(strings.transcriptSection)
            }

            DictationEditingSettings(french: l10n.language == .fr)

            Section {
                ForEach(visibleModels) { choice in
                    modelRow(choice)
                }
                HStack {
                    Spacer()
                    Button {
                        showAllModels.toggle()
                    } label: {
                        Label(showAllModels
                              ? (l10n.language == .fr ? "Afficher moins" : "Show less")
                              : (l10n.language == .fr ? "Afficher tous les modèles" : "Show all models"),
                              systemImage: showAllModels ? "chevron.up" : "chevron.down")
                    }
                    .buttonStyle(.link)
                    Spacer()
                }

                if case .loading = dictation.modelState {
                    Label(strings.modelLoading, systemImage: "arrow.triangle.2.circlepath")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Button(strings.clearModels, role: .destructive) {
                    DictationService.shared.clearDownloadedModels()
                }
                .disabled(dictation.modelState.isBusy || dictation.downloadedVariants.isEmpty)
            } header: {
                Text(strings.modelSection)
            }

            Section {
                PermissionRow(kind: .microphone)
                PermissionRow(kind: .accessibility)
                Text(strings.privacyNote)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } header: {
                Text(strings.permissionsSection)
            }
        }
        .formStyle(.grouped)
        .onAppear {
            DictationService.shared.refreshDownloadedVariants()
        }
    }

    private var visibleModels: [DictationSupport.ModelChoice] {
        let models: [DictationSupport.ModelChoice] = [
            .base, .largeTurbo, .small, .tiny, .tinyEn, .baseEn, .smallEn, .medium, .mediumEn, .large
        ]
        return models.filter {
            showAllModels || $0 == dictation.selectedVariant || dictation.isModelDownloaded($0)
                || [.base, .largeTurbo, .small].contains($0)
        }
    }

    private func modelRow(_ choice: DictationSupport.ModelChoice) -> some View {
        let selected = dictation.selectedVariant == choice
        let downloaded = dictation.isModelDownloaded(choice)
        let downloading = dictation.activeDownloadVariant == choice
        let language = choice.isMultilingual ? strings.modelMultilingualBadge : strings.modelEnglishBadge
        return HStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 16, weight: .medium))
                .frame(width: 32, height: 32)
                .background(.background, in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.15)))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(choice.displayName).font(.body.weight(.semibold))
                Text("OpenAI · WhisperKit · " + language)
                    .font(.caption).foregroundStyle(.secondary)
                if selected && !choice.isMultilingual && l10n.language != .enUS {
                    Text(strings.modelEnglishOnlyWarning).font(.caption).foregroundStyle(.orange)
                }
            }
            .help(dictation.detail(for: choice, strings: strings))
            Spacer(minLength: 4)
            Text(choice.approximateDownloadSize).foregroundStyle(.secondary).monospacedDigit()
            Group {
                if downloading {
                    ProgressView(value: dictation.downloadProgress)
                        .accessibilityLabel(strings.modelDownloading)
                } else if downloaded && selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(strings.modelInUse)
                        .help(strings.modelInUse)
                } else {
                    Button(downloaded ? strings.modelUse : strings.downloadModel) {
                        modelVariant = choice.rawValue
                        dictation.selectModel(choice, loadIfPresent: downloaded)
                        if !downloaded { dictation.prepareModel(choice, download: true) }
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.capsule)
                    .controlSize(.small)
                    .disabled(dictation.modelState.isBusy)
                }
            }
            .frame(width: 110, alignment: .trailing)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .contain)
    }
}
