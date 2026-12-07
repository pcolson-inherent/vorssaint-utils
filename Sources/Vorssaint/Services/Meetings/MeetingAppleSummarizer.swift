// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation
import FoundationModels

/// Summaries with Apple's on-device foundation model. It ships with macOS 26
/// and runs entirely on this Mac: no download, server or extra install.
/// FoundationModels is weak-linked so the app still launches on macOS 14/15.
enum MeetingAppleSummarizer {
    enum Status: Equatable { case available, unsupportedOS, notEligible, notEnabled, notReady, language }

    /// The model's context is 4,096 tokens for instructions, input and answer;
    /// sections stay well below it and shrink further if a request overflows.
    static let sectionBytes = 6_000
    static let maximumResponseTokens = 1_000

    static func status(locale: String) -> Status {
        guard #available(macOS 26, *) else { return .unsupportedOS }
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            return model.supportsLocale(Locale(identifier: locale)) ? .available : .language
        case .unavailable(.deviceNotEligible): return .notEligible
        case .unavailable(.appleIntelligenceNotEnabled): return .notEnabled
        default: return .notReady
        }
    }

    static func summarize(document: MeetingDocument,
                          progress: @escaping (MeetingLocalSummary.Progress) async -> Void) async throws -> String {
        guard #available(macOS 26, *), status(locale: document.locale) == .available else {
            throw MeetingError.appleIntelligenceUnavailable
        }
        return try await MeetingLocalSummary.condense(document: document, budget: sectionBytes,
            maximumRounds: 6, progress: progress) { system, material in
            // A fresh session per request: sections are independent and the
            // transcript must not accumulate in the model's context.
            let session = LanguageModelSession(instructions: system)
            do {
                let response = try await session.respond(to: "<material>\n\(material)\n</material>",
                    options: GenerationOptions(maximumResponseTokens: maximumResponseTokens))
                let text = response.content.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { throw MeetingError.invalidResponse }
                return text
            } catch LanguageModelSession.GenerationError.exceededContextWindowSize {
                throw MeetingLocalSummary.SectionTooLarge()
            } catch LanguageModelSession.GenerationError.guardrailViolation,
                    LanguageModelSession.GenerationError.refusal {
                throw MeetingError.appleIntelligenceRefused
            }
        }
    }
}
