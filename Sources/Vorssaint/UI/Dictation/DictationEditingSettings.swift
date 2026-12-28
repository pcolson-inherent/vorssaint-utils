// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import SwiftUI

struct DictationEditingSettings: View {
    let french: Bool
    @ObservedObject private var workspace = DictationWorkspace.shared
    @State private var key = ""
    @State private var keyFeedback = ""
    @State private var confirmClear = false
    private var options: DictationEditing { workspace.options }
    private func t(_ fr: String, _ en: String) -> String { french ? fr : en }

    var body: some View {
        Section {
            Toggle(t("Afficher l’état dans la Dynamic Island", "Show status in Dynamic Island"),
                   isOn: $workspace.options.island)
            Text(t("Activez la Dynamic Island. Cliquez dessus pour arrêter en mode bascule ou annuler en mode maintien.",
                   "Requires Dynamic Island. Click to stop in toggle mode or cancel in hold mode."))
                .font(.caption).foregroundStyle(.secondary)
            editor(t("Dictionnaire personnel", "Personal dictionary"), $workspace.options.dictionary,
                   t("Une correction par ligne, même sans IA. Exemple", "One replacement per line, even without AI. Example")
                   + " · voice ink => VoiceInk")
            if workspace.storageFailed {
                Text(t("Échec de l’enregistrement local. Vérifiez le disque.", "Local save failed. Check disk access."))
                    .foregroundStyle(.orange)
            }
        } header: { Text(t("Personnalisation", "Customization")) }

        Section {
            Picker(t("Correction et reformulation", "Proofreading and rewriting"), selection: $workspace.options.provider) {
                Text(t("Désactivées", "Off")).tag(DictationEditing.Provider.off)
                Text(options.model(for: .codex) + " · Codex CLI").tag(DictationEditing.Provider.codex)
                Text(options.model(for: .claude) + " · Claude Code").tag(DictationEditing.Provider.claude)
                Text(options.model(for: .opencode) + " · OpenCode").tag(DictationEditing.Provider.opencode)
                Text(options.ollamaModel + " · Ollama").tag(DictationEditing.Provider.ollama)
                Text(options.remoteModel + " · API compatible OpenAI").tag(DictationEditing.Provider.compatible)
            }
            if let example = options.provider.defaultCLIModel {
                TextField(t("Nom exact du modèle", "Exact model name"), text: $workspace.options.cliModel,
                          prompt: Text(example))
                Text(t("Installez et connectez le CLI sur ce Mac. Il reçoit la dictée et le contexte activé. Son fournisseur peut facturer les requêtes et conserver le texte.",
                       "Install and sign in to the CLI on this Mac. It receives the dictation and enabled context. Its provider may charge for requests and retain text."))
                    .font(.caption).foregroundStyle(.secondary)
                if options.provider == .opencode {
                    Text(t("Format fournisseur/modèle. OpenCode peut conserver une session locale.",
                           "Use provider/model. OpenCode may retain a local session."))
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else if options.provider == .ollama {
                TextField(t("Modèle installé", "Installed model"), text: $workspace.options.ollamaModel)
                Text(t("Lancez Ollama sur ce Mac avec un modèle local. Le texte est envoyé à 127.0.0.1:11434.",
                       "Run Ollama on this Mac with a local model. Text is sent to 127.0.0.1:11434."))
                    .font(.caption).foregroundStyle(.secondary)
            } else if options.provider == .compatible {
                remoteSettings
            }
            if options.provider != .off {
                editor(t("Consigne par défaut", "Default instructions"), $workspace.options.instruction,
                       t("Sans consigne, l’IA corrige la grammaire et la ponctuation.",
                         "Leave empty for grammar and punctuation corrections."))
                editor(t("Profils automatiques", "Automatic profiles"), $workspace.options.profiles,
                       t("Une ligne par nom d’app, identifiant de bundle ou préfixe d’URL. Le premier site correspondant prime si Accessibilité fournit son URL. Seule la consigne est envoyée.",
                         "One app name, bundle ID or URL prefix per line. The first matching site wins when Accessibility exposes its URL. Only the instruction is sent.")
                       + "\n" + t("Slack => Reste concis et informel.\nhttps://mail.google.com/ => Rédige un e-mail professionnel.",
                                   "Slack => Keep it short and informal.\nhttps://mail.google.com/ => Write a professional email."))
                Toggle(t("Inclure le titre de la fenêtre et la sélection", "Include window title and selected text"),
                       isOn: $workspace.options.screen)
                Toggle(t("Inclure le texte du presse-papiers", "Include clipboard text"), isOn: $workspace.options.clipboard)
                Text(t("Le contexte activé peut contenir des données privées. Il accompagne chaque dictée envoyée au modèle choisi. Échap annule l’attente.",
                       "Enabled context may contain private data. It accompanies every dictation sent to the selected model. Escape cancels the wait."))
                    .font(.caption).foregroundStyle(.secondary)
            }
        } header: { Text(t("Enrichissement IA", "AI enhancement")) }
        .onChange(of: options.provider) { _, _ in
            workspace.options.screen = false
            workspace.options.clipboard = false
            key = ""
            keyFeedback = ""
        }

        history
    }

    private var remoteSettings: some View {
        Group {
            Text(t("Le service reçoit la transcription et les consignes, jamais le son. Vérifiez l’adresse avant de dicter.",
                   "The service receives the transcript and instructions, never the audio. Check the URL before dictating."))
                .font(.caption).foregroundStyle(.orange)
            TextField("HTTPS · Chat Completions", text: $workspace.options.endpoint)
                .onChange(of: options.endpoint) { _, _ in
                    key = ""
                    keyFeedback = ""
                    workspace.options.screen = false
                    workspace.options.clipboard = false
                }
            TextField(t("Modèle", "Model"), text: $workspace.options.remoteModel)
            if let url = options.destination {
                SecureField(t("Clé API facultative", "Optional API key"), text: $key)
                HStack {
                    Button(t("Enregistrer dans le Trousseau", "Save in Keychain")) { saveKey(key, url) }
                        .disabled(key.isEmpty)
                    Button(t("Supprimer la clé", "Delete key"), role: .destructive) { saveKey("", url) }
                    Text(keyFeedback).font(.caption)
                }
            } else {
                Text(t("Adresse HTTPS complète requise, sans paramètres.", "Enter a full HTTPS URL without query parameters."))
                    .foregroundStyle(.orange)
            }
        }
    }

    private func saveKey(_ value: String, _ url: URL) {
        let saved = DictationWorkspace.store(value, for: url)
        keyFeedback = saved ? t("Terminé", "Done") : t("Échec du Trousseau", "Keychain error")
        if saved { key = "" }
    }

    private func editor(_ label: String, _ value: Binding<String>, _ help: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
            TextEditor(text: value).font(.body).frame(minHeight: 62)
                .accessibilityLabel(label)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(.secondary.opacity(0.25)))
            Text(help).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }

    private var history: some View {
        Section {
            Toggle(t("Conserver les 50 dernières dictées sur ce Mac", "Keep the last 50 dictations on this Mac"),
                   isOn: $workspace.options.history)
            Text(t("Le texte original et le résultat sont enregistrés en clair. Désactiver l’historique efface la liste.",
                   "Original and edited text are saved as plain text. Turning history off clears the list."))
                .font(.caption).foregroundStyle(.secondary)
            if !workspace.entries.isEmpty {
                Button(t("Effacer l’historique", "Clear history"), role: .destructive) { confirmClear = true }
                    .confirmationDialog(t("Effacer les dictées ?", "Clear dictations?"), isPresented: $confirmClear) {
                        Button(t("Effacer", "Clear"), role: .destructive) { workspace.clear() }
                    }
                ForEach(workspace.entries) { item in
                    DisclosureGroup {
                        Text(item.result).textSelection(.enabled)
                        if item.original != item.result {
                            Text(item.original).foregroundStyle(.secondary).textSelection(.enabled)
                        }
                        Button(t("Copier le résultat", "Copy result")) {
                            GeneralPasteboardAccess.shared.async {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(item.result, forType: .string)
                            }
                        }
                    } label: {
                        Text(item.app + " · " + item.date.formatted() + " · " + item.result).lineLimit(1)
                    }
                }
            }
        } header: { Text(t("Historique local", "Local history")) }
    }
}
