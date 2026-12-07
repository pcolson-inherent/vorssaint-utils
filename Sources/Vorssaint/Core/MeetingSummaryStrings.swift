// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct MeetingSummaryStrings {
    let tab, generate, regenerate, generating, explanation, stale, generatedFormat: String
    let engine, appleEngine, ollamaEngine: String
    let appleUnsupported, appleNotEligible, appleNotEnabled, appleNotReady, appleLanguage, appleRefused: String
}

extension FeatureStrings {
    static func meetingSummary(_ language: AppLanguage) -> MeetingSummaryStrings {
        switch language {
        case .enUS:
            return .init(tab: "Summary", generate: "Summarize locally", regenerate: "Regenerate summary",
                generating: "Summarizing locally…",
                explanation: "Generates minutes (summary, decisions, action items, open questions) on this Mac. The transcript never leaves it. Long meetings are summarized section by section, then merged.",
                stale: "Speaker names changed since this summary. Regenerate it to include them.",
                generatedFormat: "Generated with %@",
                engine: "Model", appleEngine: "Apple Intelligence (built in)", ollamaEngine: "Ollama (advanced)",
                appleUnsupported: "The built-in model requires macOS 26 or newer. Use Ollama instead.",
                appleNotEligible: "This Mac does not support Apple Intelligence. Use Ollama instead.",
                appleNotEnabled: "Turn on Apple Intelligence in System Settings to use the built-in model.",
                appleNotReady: "The Apple Intelligence model is still downloading or preparing. Try again later.",
                appleLanguage: "The built-in model does not support this meeting’s language. Use Ollama instead.",
                appleRefused: "The built-in model declined this content. Try Ollama for this meeting.")
        case .fr:
            return .init(tab: "Résumé", generate: "Résumer localement", regenerate: "Régénérer le résumé",
                generating: "Résumé local en cours…",
                explanation: "Génère un compte rendu (résumé, décisions, actions, questions ouvertes) sur ce Mac. La transcription ne le quitte jamais. Les longues réunions sont résumées par sections, puis fusionnées.",
                stale: "Les noms des intervenants ont changé depuis ce résumé. Régénérez-le pour les inclure.",
                generatedFormat: "Généré avec %@",
                engine: "Modèle", appleEngine: "Apple Intelligence (intégré)", ollamaEngine: "Ollama (avancé)",
                appleUnsupported: "Le modèle intégré nécessite macOS 26 ou plus récent. Utilisez Ollama.",
                appleNotEligible: "Ce Mac ne prend pas en charge Apple Intelligence. Utilisez Ollama.",
                appleNotEnabled: "Activez Apple Intelligence dans Réglages Système pour utiliser le modèle intégré.",
                appleNotReady: "Le modèle Apple Intelligence est encore en téléchargement ou en préparation. Réessayez plus tard.",
                appleLanguage: "Le modèle intégré ne prend pas en charge la langue de cette réunion. Utilisez Ollama.",
                appleRefused: "Le modèle intégré a refusé ce contenu. Essayez Ollama pour cette réunion.")
        case .ptBR:
            return .init(tab: "Resumo", generate: "Resumir localmente", regenerate: "Gerar resumo novamente",
                generating: "Resumindo localmente…",
                explanation: "Gera uma ata (resumo, decisões, ações, questões em aberto) neste Mac. A transcrição nunca sai dele. Reuniões longas são resumidas por partes e depois combinadas.",
                stale: "Os nomes dos participantes mudaram desde este resumo. Gere-o novamente para incluí-los.",
                generatedFormat: "Gerado com %@",
                engine: "Modelo", appleEngine: "Apple Intelligence (integrado)", ollamaEngine: "Ollama (avançado)",
                appleUnsupported: "O modelo integrado requer macOS 26 ou posterior. Use o Ollama.",
                appleNotEligible: "Este Mac não é compatível com Apple Intelligence. Use o Ollama.",
                appleNotEnabled: "Ative a Apple Intelligence nos Ajustes do Sistema para usar o modelo integrado.",
                appleNotReady: "O modelo da Apple Intelligence ainda está sendo baixado ou preparado. Tente mais tarde.",
                appleLanguage: "O modelo integrado não suporta o idioma desta reunião. Use o Ollama.",
                appleRefused: "O modelo integrado recusou este conteúdo. Tente o Ollama para esta reunião.")
        case .es:
            return .init(tab: "Resumen", generate: "Resumir localmente", regenerate: "Regenerar resumen",
                generating: "Resumiendo localmente…",
                explanation: "Genera un acta (resumen, decisiones, tareas, preguntas abiertas) en este Mac. La transcripción nunca sale de él. Las reuniones largas se resumen por partes y luego se combinan.",
                stale: "Los nombres de los participantes cambiaron desde este resumen. Regénéralo para incluirlos.",
                generatedFormat: "Generado con %@",
                engine: "Modelo", appleEngine: "Apple Intelligence (integrado)", ollamaEngine: "Ollama (avanzado)",
                appleUnsupported: "El modelo integrado requiere macOS 26 o posterior. Usa Ollama.",
                appleNotEligible: "Este Mac no es compatible con Apple Intelligence. Usa Ollama.",
                appleNotEnabled: "Activa Apple Intelligence en Ajustes del Sistema para usar el modelo integrado.",
                appleNotReady: "El modelo de Apple Intelligence aún se está descargando o preparando. Inténtalo más tarde.",
                appleLanguage: "El modelo integrado no admite el idioma de esta reunión. Usa Ollama.",
                appleRefused: "El modelo integrado rechazó este contenido. Prueba Ollama para esta reunión.")
        case .de:
            return .init(tab: "Zusammenfassung", generate: "Lokal zusammenfassen", regenerate: "Zusammenfassung neu erstellen",
                generating: "Lokale Zusammenfassung läuft…",
                explanation: "Erstellt ein Protokoll (Zusammenfassung, Entscheidungen, Aufgaben, offene Fragen) auf diesem Mac. Das Transkript verlässt ihn nie. Lange Besprechungen werden abschnittsweise zusammengefasst und dann zusammengeführt.",
                stale: "Sprechernamen wurden seit dieser Zusammenfassung geändert. Erstellen Sie sie neu, um sie einzubeziehen.",
                generatedFormat: "Erstellt mit %@",
                engine: "Modell", appleEngine: "Apple Intelligence (integriert)", ollamaEngine: "Ollama (erweitert)",
                appleUnsupported: "Das integrierte Modell erfordert macOS 26 oder neuer. Verwenden Sie Ollama.",
                appleNotEligible: "Dieser Mac unterstützt Apple Intelligence nicht. Verwenden Sie Ollama.",
                appleNotEnabled: "Aktivieren Sie Apple Intelligence in den Systemeinstellungen, um das integrierte Modell zu nutzen.",
                appleNotReady: "Das Apple-Intelligence-Modell wird noch geladen oder vorbereitet. Versuchen Sie es später erneut.",
                appleLanguage: "Das integrierte Modell unterstützt die Sprache dieser Besprechung nicht. Verwenden Sie Ollama.",
                appleRefused: "Das integrierte Modell hat diesen Inhalt abgelehnt. Versuchen Sie Ollama für diese Besprechung.")
        case .it:
            return .init(tab: "Riepilogo", generate: "Riassumi in locale", regenerate: "Rigenera riepilogo",
                generating: "Riepilogo locale in corso…",
                explanation: "Genera un verbale (riepilogo, decisioni, azioni, domande aperte) su questo Mac. La trascrizione non lo lascia mai. Le riunioni lunghe vengono riassunte per sezioni e poi unite.",
                stale: "I nomi dei partecipanti sono cambiati da questo riepilogo. Rigeneralo per includerli.",
                generatedFormat: "Generato con %@",
                engine: "Modello", appleEngine: "Apple Intelligence (integrato)", ollamaEngine: "Ollama (avanzato)",
                appleUnsupported: "Il modello integrato richiede macOS 26 o successivo. Usa Ollama.",
                appleNotEligible: "Questo Mac non supporta Apple Intelligence. Usa Ollama.",
                appleNotEnabled: "Attiva Apple Intelligence in Impostazioni di Sistema per usare il modello integrato.",
                appleNotReady: "Il modello di Apple Intelligence è ancora in download o in preparazione. Riprova più tardi.",
                appleLanguage: "Il modello integrato non supporta la lingua di questa riunione. Usa Ollama.",
                appleRefused: "Il modello integrato ha rifiutato questo contenuto. Prova Ollama per questa riunione.")
        case .tr:
            return .init(tab: "Özet", generate: "Yerel olarak özetle", regenerate: "Özeti yeniden oluştur",
                generating: "Yerel olarak özetleniyor…",
                explanation: "Bu Mac’te bir toplantı tutanağı (özet, kararlar, görevler, açık sorular) oluşturur. Transkript bu Mac’ten asla çıkmaz. Uzun toplantılar bölüm bölüm özetlenip birleştirilir.",
                stale: "Bu özetten sonra konuşmacı adları değişti. Dahil etmek için özeti yeniden oluşturun.",
                generatedFormat: "%@ ile oluşturuldu",
                engine: "Model", appleEngine: "Apple Intelligence (yerleşik)", ollamaEngine: "Ollama (gelişmiş)",
                appleUnsupported: "Yerleşik model macOS 26 veya üstünü gerektirir. Ollama kullanın.",
                appleNotEligible: "Bu Mac Apple Intelligence’ı desteklemiyor. Ollama kullanın.",
                appleNotEnabled: "Yerleşik modeli kullanmak için Sistem Ayarları’nda Apple Intelligence’ı açın.",
                appleNotReady: "Apple Intelligence modeli hâlâ indiriliyor veya hazırlanıyor. Daha sonra tekrar deneyin.",
                appleLanguage: "Yerleşik model bu toplantının dilini desteklemiyor. Ollama kullanın.",
                appleRefused: "Yerleşik model bu içeriği reddetti. Bu toplantı için Ollama’yı deneyin.")
        case .ru:
            return .init(tab: "Итоги", generate: "Подвести итоги локально", regenerate: "Пересоздать итоги",
                generating: "Локальное подведение итогов…",
                explanation: "Создаёт протокол (итоги, решения, задачи, открытые вопросы) на этом Mac. Расшифровка его не покидает. Длинные встречи обрабатываются по частям, затем объединяются.",
                stale: "Имена участников изменились после создания итогов. Пересоздайте их, чтобы учесть изменения.",
                generatedFormat: "Создано с %@",
                engine: "Модель", appleEngine: "Apple Intelligence (встроенная)", ollamaEngine: "Ollama (расширенный режим)",
                appleUnsupported: "Встроенной модели нужна macOS 26 или новее. Используйте Ollama.",
                appleNotEligible: "Этот Mac не поддерживает Apple Intelligence. Используйте Ollama.",
                appleNotEnabled: "Включите Apple Intelligence в Системных настройках, чтобы использовать встроенную модель.",
                appleNotReady: "Модель Apple Intelligence ещё загружается или готовится. Повторите попытку позже.",
                appleLanguage: "Встроенная модель не поддерживает язык этой встречи. Используйте Ollama.",
                appleRefused: "Встроенная модель отклонила этот контент. Попробуйте Ollama для этой встречи.")
        case .uk:
            return .init(tab: "Підсумок", generate: "Підсумувати локально", regenerate: "Створити підсумок знову",
                generating: "Локальне підсумовування…",
                explanation: "Створює протокол (підсумок, рішення, завдання, відкриті питання) на цьому Mac. Розшифровка ніколи його не залишає. Довгі зустрічі підсумовуються частинами, а потім об’єднуються.",
                stale: "Імена учасників змінилися після цього підсумку. Створіть його знову, щоб їх урахувати.",
                generatedFormat: "Створено за допомогою %@",
                engine: "Модель", appleEngine: "Apple Intelligence (вбудована)", ollamaEngine: "Ollama (розширений режим)",
                appleUnsupported: "Вбудованій моделі потрібна macOS 26 або новіша. Використовуйте Ollama.",
                appleNotEligible: "Цей Mac не підтримує Apple Intelligence. Використовуйте Ollama.",
                appleNotEnabled: "Увімкніть Apple Intelligence у Системних параметрах, щоб використовувати вбудовану модель.",
                appleNotReady: "Модель Apple Intelligence ще завантажується або готується. Спробуйте пізніше.",
                appleLanguage: "Вбудована модель не підтримує мову цієї зустрічі. Використовуйте Ollama.",
                appleRefused: "Вбудована модель відхилила цей вміст. Спробуйте Ollama для цієї зустрічі.")
        case .sk:
            return .init(tab: "Zhrnutie", generate: "Zhrnúť lokálne", regenerate: "Znova vytvoriť zhrnutie",
                generating: "Prebieha lokálne zhrnutie…",
                explanation: "Vytvorí zápisnicu (zhrnutie, rozhodnutia, úlohy, otvorené otázky) na tomto Macu. Prepis ho nikdy neopustí. Dlhé stretnutia sa zhrnú po častiach a potom spoja.",
                stale: "Mená účastníkov sa od tohto zhrnutia zmenili. Vytvorte ho znova, aby ich zahŕňalo.",
                generatedFormat: "Vytvorené pomocou %@",
                engine: "Model", appleEngine: "Apple Intelligence (vstavaný)", ollamaEngine: "Ollama (pokročilé)",
                appleUnsupported: "Vstavaný model vyžaduje macOS 26 alebo novší. Použite Ollama.",
                appleNotEligible: "Tento Mac nepodporuje Apple Intelligence. Použite Ollama.",
                appleNotEnabled: "Ak chcete použiť vstavaný model, zapnite Apple Intelligence v Nastaveniach systému.",
                appleNotReady: "Model Apple Intelligence sa ešte sťahuje alebo pripravuje. Skúste to neskôr.",
                appleLanguage: "Vstavaný model nepodporuje jazyk tohto stretnutia. Použite Ollama.",
                appleRefused: "Vstavaný model tento obsah odmietol. Pre toto stretnutie skúste Ollama.")
        case .ja:
            return .init(tab: "要約", generate: "ローカルで要約", regenerate: "要約を再生成",
                generating: "ローカルで要約中…",
                explanation: "この Mac 上で議事録（要約、決定事項、アクション、未解決の質問）を作成します。文字起こしがこの Mac の外に出ることはありません。長い会議はセクションごとに要約してから統合します。",
                stale: "この要約の作成後に話者名が変更されました。反映するには再生成してください。",
                generatedFormat: "%@ で生成",
                engine: "モデル", appleEngine: "Apple Intelligence（内蔵）", ollamaEngine: "Ollama（上級者向け）",
                appleUnsupported: "内蔵モデルには macOS 26 以降が必要です。Ollama を使用してください。",
                appleNotEligible: "この Mac は Apple Intelligence に対応していません。Ollama を使用してください。",
                appleNotEnabled: "内蔵モデルを使うには、システム設定で Apple Intelligence をオンにしてください。",
                appleNotReady: "Apple Intelligence のモデルはまだダウンロード中または準備中です。後でもう一度お試しください。",
                appleLanguage: "内蔵モデルはこの会議の言語に対応していません。Ollama を使用してください。",
                appleRefused: "内蔵モデルがこの内容を拒否しました。この会議では Ollama をお試しください。")
        case .ko:
            return .init(tab: "요약", generate: "로컬에서 요약", regenerate: "요약 다시 생성",
                generating: "로컬에서 요약 중…",
                explanation: "이 Mac에서 회의록(요약, 결정 사항, 할 일, 미해결 질문)을 만듭니다. 전사본은 이 Mac을 벗어나지 않습니다. 긴 회의는 구간별로 요약한 뒤 합칩니다.",
                stale: "이 요약 이후 화자 이름이 변경되었습니다. 반영하려면 다시 생성하세요.",
                generatedFormat: "%@(으)로 생성됨",
                engine: "모델", appleEngine: "Apple Intelligence(내장)", ollamaEngine: "Ollama(고급)",
                appleUnsupported: "내장 모델은 macOS 26 이상이 필요합니다. Ollama를 사용하세요.",
                appleNotEligible: "이 Mac은 Apple Intelligence를 지원하지 않습니다. Ollama를 사용하세요.",
                appleNotEnabled: "내장 모델을 사용하려면 시스템 설정에서 Apple Intelligence를 켜세요.",
                appleNotReady: "Apple Intelligence 모델을 아직 다운로드하거나 준비하는 중입니다. 나중에 다시 시도하세요.",
                appleLanguage: "내장 모델이 이 회의의 언어를 지원하지 않습니다. Ollama를 사용하세요.",
                appleRefused: "내장 모델이 이 내용을 거부했습니다. 이 회의에는 Ollama를 사용해 보세요.")
        case .zhHans:
            return .init(tab: "摘要", generate: "本地生成摘要", regenerate: "重新生成摘要",
                generating: "正在本地生成摘要…",
                explanation: "在这台 Mac 上生成会议纪要（摘要、决定、待办事项、未决问题）。转写内容不会离开这台 Mac。较长的会议会分段摘要后再合并。",
                stale: "生成此摘要后发言人名称已更改。请重新生成以包含这些更改。",
                generatedFormat: "由 %@ 生成",
                engine: "模型", appleEngine: "Apple 智能（内置）", ollamaEngine: "Ollama（高级）",
                appleUnsupported: "内置模型需要 macOS 26 或更高版本。请使用 Ollama。",
                appleNotEligible: "这台 Mac 不支持 Apple 智能。请使用 Ollama。",
                appleNotEnabled: "请在系统设置中打开 Apple 智能以使用内置模型。",
                appleNotReady: "Apple 智能模型仍在下载或准备中。请稍后再试。",
                appleLanguage: "内置模型不支持此会议的语言。请使用 Ollama。",
                appleRefused: "内置模型拒绝了此内容。请为此会议尝试 Ollama。")
        case .zhTW:
            return .init(tab: "摘要", generate: "在本機產生摘要", regenerate: "重新產生摘要",
                generating: "正在本機產生摘要…",
                explanation: "在這台 Mac 上產生會議記錄（摘要、決議、待辦事項、未決問題）。逐字稿不會離開這台 Mac。較長的會議會分段摘要後再合併。",
                stale: "產生此摘要後發言者名稱已變更。請重新產生以納入變更。",
                generatedFormat: "由 %@ 產生",
                engine: "模型", appleEngine: "Apple Intelligence（內建）", ollamaEngine: "Ollama（進階）",
                appleUnsupported: "內建模型需要 macOS 26 或以上版本。請使用 Ollama。",
                appleNotEligible: "這台 Mac 不支援 Apple Intelligence。請使用 Ollama。",
                appleNotEnabled: "請在系統設定中開啟 Apple Intelligence 以使用內建模型。",
                appleNotReady: "Apple Intelligence 模型仍在下載或準備中。請稍後再試。",
                appleLanguage: "內建模型不支援此會議的語言。請使用 Ollama。",
                appleRefused: "內建模型拒絕了此內容。請為此會議改用 Ollama。")
        case .zhHK:
            return .init(tab: "摘要", generate: "在本機產生摘要", regenerate: "重新產生摘要",
                generating: "正在本機產生摘要…",
                explanation: "在這部 Mac 上產生會議紀錄（摘要、決議、待辦事項、未決問題）。文字稿不會離開這部 Mac。較長的會議會分段摘要後再合併。",
                stale: "產生此摘要後發言者名稱已更改。請重新產生以包括更改。",
                generatedFormat: "由 %@ 產生",
                engine: "模型", appleEngine: "Apple Intelligence（內置）", ollamaEngine: "Ollama（進階）",
                appleUnsupported: "內置模型需要 macOS 26 或以上版本。請使用 Ollama。",
                appleNotEligible: "這部 Mac 不支援 Apple Intelligence。請使用 Ollama。",
                appleNotEnabled: "請在系統設定中開啟 Apple Intelligence 以使用內置模型。",
                appleNotReady: "Apple Intelligence 模型仍在下載或準備中。請稍後再試。",
                appleLanguage: "內置模型不支援此會議的語言。請使用 Ollama。",
                appleRefused: "內置模型拒絕了此內容。請為此會議改用 Ollama。")
        }
    }
}

extension MeetingSummaryStrings {
    func message(for status: MeetingAppleSummarizer.Status) -> String? {
        switch status {
        case .available: return nil
        case .unsupportedOS: return appleUnsupported
        case .notEligible: return appleNotEligible
        case .notEnabled: return appleNotEnabled
        case .notReady: return appleNotReady
        case .language: return appleLanguage
        }
    }
}
