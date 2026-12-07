// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct MeetingModelRatingStrings {
    let quality, speed, notRated, disclaimer, reference: String
    let basic, good, high, veryHigh, slow, moderate, fast, veryFast: String

    func qualityLabel(_ value: MeetingSpeechModel.Guidance.Quality) -> String {
        switch value {
        case .basic: return basic
        case .good: return good
        case .high: return high
        case .veryHigh: return veryHigh
        }
    }

    func speedLabel(_ value: MeetingSpeechModel.Guidance.Speed) -> String {
        switch value {
        case .slow: return slow
        case .moderate: return moderate
        case .fast: return fast
        case .veryFast: return veryFast
        }
    }
}

struct MeetingModelStrings {
    let title, select, download, downloaded, integrated, use, delete: String
    let privacy, appleInfo, whisperInfo, runtime, install, refresh: String
    let tiny, base, small, turbo, large, unavailable, integrity, locked, restart, restartWarning: String

    func description(for id: String) -> String {
        switch id {
        case "apple-speech": return appleInfo
        case "whisper-tiny": return tiny
        case "whisper-base": return base
        case "whisper-small": return small
        case "whisper-turbo": return turbo
        case "whisper-large-v3": return large
        default: return unavailable
        }
    }
}

extension FeatureStrings {
    static func meetingModelRatings(_ language: AppLanguage) -> MeetingModelRatingStrings {
        switch language {
        case .enUS:
            return .init(quality: "Quality", speed: "Speed", notRated: "Not rated",
                disclaimer: "Indicative tiers among these models, not a benchmark of this Mac. Results vary with language, audio, hardware and quantization. Apple Speech is not rated.",
                reference: "Whisper reference",
                basic: "Basic", good: "Good", high: "High", veryHigh: "Very high",
                slow: "Slow", moderate: "Moderate", fast: "Fast", veryFast: "Very fast")
        case .fr:
            return .init(quality: "Qualité", speed: "Rapidité", notRated: "Non évaluée",
                disclaimer: "Repères indicatifs entre ces modèles, pas un benchmark de ce Mac. Les résultats varient selon la langue, le son, le matériel et la quantification. Apple Speech n’est pas évalué.",
                reference: "Référence Whisper",
                basic: "Basique", good: "Bonne", high: "Élevée", veryHigh: "Très élevée",
                slow: "Lente", moderate: "Modérée", fast: "Rapide", veryFast: "Très rapide")
        case .ptBR:
            return .init(quality: "Qualidade", speed: "Velocidade", notRated: "Não avaliada",
                disclaimer: "Níveis indicativos entre estes modelos, não um teste deste Mac. Os resultados variam conforme idioma, áudio, hardware e quantização. Apple Speech não é avaliado.",
                reference: "Referência Whisper",
                basic: "Básica", good: "Boa", high: "Alta", veryHigh: "Muito alta",
                slow: "Lenta", moderate: "Moderada", fast: "Rápida", veryFast: "Muito rápida")
        case .es:
            return .init(quality: "Calidad", speed: "Velocidad", notRated: "Sin evaluar",
                disclaimer: "Niveles orientativos entre estos modelos, no una prueba de este Mac. Los resultados varían según idioma, audio, hardware y cuantización. Apple Speech no se evalúa.",
                reference: "Referencia Whisper",
                basic: "Básica", good: "Buena", high: "Alta", veryHigh: "Muy alta",
                slow: "Lenta", moderate: "Moderada", fast: "Rápida", veryFast: "Muy rápida")
        case .de:
            return .init(quality: "Qualität", speed: "Tempo", notRated: "Nicht bewertet",
                disclaimer: "Ungefähre Stufen innerhalb dieser Modelle, kein Benchmark dieses Mac. Ergebnisse hängen von Sprache, Audio, Hardware und Quantisierung ab. Apple Speech ist nicht bewertet.",
                reference: "Whisper-Referenz",
                basic: "Einfach", good: "Gut", high: "Hoch", veryHigh: "Sehr hoch",
                slow: "Langsam", moderate: "Mittel", fast: "Schnell", veryFast: "Sehr schnell")
        case .it:
            return .init(quality: "Qualità", speed: "Velocità", notRated: "Non valutata",
                disclaimer: "Livelli indicativi tra questi modelli, non un test di questo Mac. I risultati variano con lingua, audio, hardware e quantizzazione. Apple Speech non è valutato.",
                reference: "Riferimento Whisper",
                basic: "Base", good: "Buona", high: "Alta", veryHigh: "Molto alta",
                slow: "Lenta", moderate: "Moderata", fast: "Rapida", veryFast: "Molto rapida")
        case .tr:
            return .init(quality: "Kalite", speed: "Hız", notRated: "Değerlendirilmedi",
                disclaimer: "Bu modeller arasında yaklaşık seviyelerdir, bu Mac için ölçüm değildir. Sonuçlar dil, ses, donanım ve kuantizasyona göre değişir. Apple Speech değerlendirilmez.",
                reference: "Whisper kaynağı",
                basic: "Temel", good: "İyi", high: "Yüksek", veryHigh: "Çok yüksek",
                slow: "Yavaş", moderate: "Orta", fast: "Hızlı", veryFast: "Çok hızlı")
        case .ru:
            return .init(quality: "Качество", speed: "Скорость", notRated: "Нет оценки",
                disclaimer: "Ориентировочные уровни среди этих моделей, не тест этого Mac. Результат зависит от языка, звука, оборудования и квантизации. Apple Speech не оценивается.",
                reference: "Сведения о Whisper",
                basic: "Базовое", good: "Хорошее", high: "Высокое", veryHigh: "Очень высокое",
                slow: "Медленная", moderate: "Средняя", fast: "Быстрая", veryFast: "Очень быстрая")
        case .uk:
            return .init(quality: "Якість", speed: "Швидкість", notRated: "Без оцінки",
                disclaimer: "Орієнтовні рівні серед цих моделей, не тест цього Mac. Результат залежить від мови, звуку, обладнання та квантування. Apple Speech не оцінюється.",
                reference: "Відомості про Whisper",
                basic: "Базова", good: "Добра", high: "Висока", veryHigh: "Дуже висока",
                slow: "Повільна", moderate: "Помірна", fast: "Швидка", veryFast: "Дуже швидка")
        case .sk:
            return .init(quality: "Kvalita", speed: "Rýchlosť", notRated: "Nehodnotené",
                disclaimer: "Orientačné úrovne medzi týmito modelmi, nie meranie tohto Macu. Výsledky závisia od jazyka, zvuku, hardvéru a kvantizácie. Apple Speech nie je hodnotený.",
                reference: "Referencie Whisper",
                basic: "Základná", good: "Dobrá", high: "Vysoká", veryHigh: "Veľmi vysoká",
                slow: "Pomalá", moderate: "Stredná", fast: "Rýchla", veryFast: "Veľmi rýchla")
        case .ja:
            return .init(quality: "品質", speed: "速度", notRated: "未評価",
                disclaimer: "これらのモデル間の目安であり、このMacでの測定値ではありません。結果は言語、音声、ハードウェア、量子化によって異なります。Apple Speechは未評価です。",
                reference: "Whisperの参考資料",
                basic: "基本", good: "良好", high: "高い", veryHigh: "非常に高い",
                slow: "遅い", moderate: "中程度", fast: "速い", veryFast: "非常に速い")
        case .ko:
            return .init(quality: "품질", speed: "속도", notRated: "미평가",
                disclaimer: "모델 간 참고용 등급이며 이 Mac에서 측정한 값이 아닙니다. 결과는 언어, 오디오, 하드웨어 및 양자화에 따라 다릅니다. Apple Speech는 평가하지 않습니다.",
                reference: "Whisper 참고 자료",
                basic: "기본", good: "양호", high: "높음", veryHigh: "매우 높음",
                slow: "느림", moderate: "보통", fast: "빠름", veryFast: "매우 빠름")
        case .zhHans:
            return .init(quality: "质量", speed: "速度", notRated: "未评估",
                disclaimer: "这些模型间的参考等级，并非在此 Mac 上测得的基准。结果因语言、音频、硬件和量化而异。Apple Speech 未评估。",
                reference: "Whisper 参考资料",
                basic: "基础", good: "良好", high: "高", veryHigh: "很高",
                slow: "慢", moderate: "适中", fast: "快", veryFast: "很快")
        case .zhTW:
            return .init(quality: "品質", speed: "速度", notRated: "未評估",
                disclaimer: "這些模型間的參考等級，並非在此 Mac 上測得的基準。結果因語言、音訊、硬體和量化而異。Apple Speech 未評估。",
                reference: "Whisper 參考資料",
                basic: "基本", good: "良好", high: "高", veryHigh: "很高",
                slow: "慢", moderate: "適中", fast: "快", veryFast: "很快")
        case .zhHK:
            return .init(quality: "品質", speed: "速度", notRated: "未評估",
                disclaimer: "這些模型間的參考等級，並非在此 Mac 上測得的基準。結果因語言、音訊、硬件和量化而異。Apple Speech 未評估。",
                reference: "Whisper 參考資料",
                basic: "基本", good: "良好", high: "高", veryHigh: "很高",
                slow: "慢", moderate: "適中", fast: "快", veryFast: "很快")
        }
    }

    static func meetingModels(_ language: AppLanguage) -> MeetingModelStrings {
        switch language {
        case .enUS:
            return .init(title: "Local transcription models", select: "Transcription model",
                download: "Download", downloaded: "Downloaded", integrated: "System-managed",
                use: "Use", delete: "Delete model",
                privacy: "Only model downloads contact Hugging Face. Audio is transcribed on this Mac, never uploaded. These are speech models, not Ollama chat models.",
                appleInfo: "Built into macOS. Local language assets are managed by Apple, not downloaded here. Requires on-device support for the chosen language; no cloud fallback.",
                whisperInfo: "Multilingual, including French. Requires the local whisper.cpp engine, installed separately through Homebrew. No automatic installation.",
                runtime: "Install whisper.cpp with Homebrew, then refresh. Models alone do not include the engine.",
                install: "Install engine with Homebrew", refresh: "Refresh",
                tiny: "Smallest download; fast, with lower accuracy.",
                base: "Lightweight multilingual transcription.",
                small: "A balance between resource use and transcription quality.",
                turbo: "Larger multilingual model, quantized to reduce disk and memory use.",
                large: "Full, unquantized Large v3. Slower and more memory-intensive than Turbo; better recognition of technical terms is not guaranteed.",
                unavailable: "Download and select an available transcription model.",
                integrity: "A model is incomplete or failed SHA-256 verification. Download it again.",
                locked: "Resuming keeps the original model. Explicitly restart transcription to change it.",
                restart: "Restart transcription?",
                restartWarning: "Changing the model removes this meeting’s transcript, speaker corrections and chat. Audio and visual evidence are kept. You can then transcribe again.")
        case .fr:
            return .init(title: "Modèles de transcription locaux", select: "Modèle de transcription",
                download: "Télécharger", downloaded: "Téléchargé", integrated: "Géré par macOS",
                use: "Utiliser", delete: "Supprimer le modèle",
                privacy: "Seuls les téléchargements de modèles contactent Hugging Face. Le son est transcrit sur ce Mac, jamais envoyé. Ces modèles vocaux sont distincts du modèle de chat Ollama.",
                appleInfo: "Intégré à macOS. Les ressources de langue locales sont gérées par Apple, pas téléchargées ici. Nécessite la reconnaissance locale de la langue choisie ; aucun repli cloud.",
                whisperInfo: "Multilingue, français inclus. Nécessite le moteur local whisper.cpp, installé séparément avec Homebrew. Aucune installation automatique.",
                runtime: "Installez whisper.cpp avec Homebrew, puis actualisez. Les modèles seuls ne contiennent pas le moteur.",
                install: "Installer le moteur avec Homebrew", refresh: "Actualiser",
                tiny: "Téléchargement minimal ; rapide, mais moins précis.",
                base: "Transcription multilingue légère.",
                small: "Un compromis entre ressources et qualité de transcription.",
                turbo: "Modèle multilingue plus volumineux, quantifié pour réduire le stockage et la mémoire.",
                large: "Large v3 complet, non quantifié. Plus lent et gourmand en mémoire que Turbo ; aucun gain garanti sur le vocabulaire technique.",
                unavailable: "Téléchargez et sélectionnez un modèle de transcription disponible.",
                integrity: "Un modèle est incomplet ou sa vérification SHA-256 a échoué. Téléchargez-le à nouveau.",
                locked: "La reprise conserve le modèle initial. Recommencez explicitement la transcription pour en changer.",
                restart: "Recommencer la transcription ?",
                restartWarning: "Changer de modèle supprime la transcription, les corrections de noms et le chat de cette réunion. Le son et les indices visuels sont conservés. Vous pourrez ensuite retranscrire.")
        case .ptBR:
            return .init(title: "Modelos locais de transcrição", select: "Modelo de transcrição",
                download: "Baixar", downloaded: "Baixado", integrated: "Gerenciado pelo macOS",
                use: "Usar", delete: "Excluir modelo",
                privacy: "Apenas downloads de modelos acessam o Hugging Face. Áudio transcrito neste Mac, nunca enviado. Estes modelos de voz são separados do chat Ollama.",
                appleInfo: "Integrado ao macOS. Recursos locais de idioma gerenciados pela Apple, não baixados aqui. Exige suporte local ao idioma; sem alternativa na nuvem.",
                whisperInfo: "Multilíngue, incluindo francês. Exige o mecanismo local whisper.cpp, instalado separadamente pelo Homebrew. Nada é instalado automaticamente.",
                runtime: "Instale whisper.cpp pelo Homebrew e atualize. Os modelos não incluem o mecanismo.",
                install: "Instalar mecanismo pelo Homebrew", refresh: "Atualizar",
                tiny: "Menor download; rápido, com menor precisão.", base: "Transcrição multilíngue leve.",
                small: "Equilíbrio entre recursos e qualidade.", turbo: "Modelo multilíngue maior, quantizado para reduzir disco e memória.",
                large: "Large v3 completo, sem quantização. Mais lento e exige mais memória que Turbo; sem garantia de melhora em termos técnicos.",
                unavailable: "Baixe e selecione um modelo disponível.",
                integrity: "Um modelo está incompleto ou falhou na verificação SHA-256. Baixe novamente.",
                locked: "A retomada mantém o modelo original. Reinicie a transcrição para trocar.",
                restart: "Reiniciar transcrição?",
                restartWarning: "Trocar o modelo remove transcrição, correções de nomes e chat desta reunião. Áudio e evidências visuais são mantidos. Depois, transcreva novamente.")
        case .es:
            return .init(title: "Modelos locales de transcripción", select: "Modelo de transcripción",
                download: "Descargar", downloaded: "Descargado", integrated: "Gestionado por macOS",
                use: "Usar", delete: "Eliminar modelo",
                privacy: "Solo las descargas de modelos contactan Hugging Face. El audio se transcribe en este Mac, nunca se envía. Estos modelos de voz son distintos del chat Ollama.",
                appleInfo: "Integrado en macOS. Apple gestiona los recursos locales de idioma; no se descargan aquí. Requiere soporte local del idioma, sin alternativa en la nube.",
                whisperInfo: "Multilingüe, incluido francés. Requiere whisper.cpp local, instalado aparte con Homebrew. Nada se instala automáticamente.",
                runtime: "Instala whisper.cpp con Homebrew y actualiza. Los modelos no incluyen el motor.",
                install: "Instalar motor con Homebrew", refresh: "Actualizar",
                tiny: "Descarga mínima; rápido, menos preciso.", base: "Transcripción multilingüe ligera.",
                small: "Equilibrio entre recursos y calidad.", turbo: "Modelo multilingüe mayor, cuantizado para reducir disco y memoria.",
                large: "Large v3 completo, sin cuantizar. Más lento y requiere más memoria que Turbo; sin garantía de mejora en términos técnicos.",
                unavailable: "Descarga y selecciona un modelo disponible.",
                integrity: "Un modelo está incompleto o falló la verificación SHA-256. Descárgalo de nuevo.",
                locked: "La reanudación conserva el modelo original. Reinicia la transcripción para cambiarlo.",
                restart: "¿Reiniciar transcripción?",
                restartWarning: "Cambiar el modelo elimina la transcripción, correcciones de nombres y chat de esta reunión. Se conservan audio e indicios visuales. Después podrás transcribir de nuevo.")
        case .de:
            return .init(title: "Lokale Transkriptionsmodelle", select: "Transkriptionsmodell",
                download: "Laden", downloaded: "Geladen", integrated: "Von macOS verwaltet",
                use: "Verwenden", delete: "Modell löschen",
                privacy: "Nur Modelldownloads kontaktieren Hugging Face. Audio wird auf diesem Mac transkribiert, nie hochgeladen. Diese Sprachmodelle sind vom Ollama-Chat getrennt.",
                appleInfo: "In macOS integriert. Apple verwaltet lokale Sprachdaten; kein Download hier. Lokale Erkennung der gewählten Sprache erforderlich, ohne Cloud-Ausweichlösung.",
                whisperInfo: "Mehrsprachig, auch Französisch. Benötigt die lokale whisper.cpp-Engine, separat über Homebrew installiert. Keine automatische Installation.",
                runtime: "Installieren Sie whisper.cpp mit Homebrew und aktualisieren Sie. Modelle enthalten die Engine nicht.",
                install: "Engine mit Homebrew installieren", refresh: "Aktualisieren",
                tiny: "Kleinster Download; schnell, weniger genau.", base: "Ressourcensparende mehrsprachige Transkription.",
                small: "Ausgewogenes Verhältnis von Ressourcen und Qualität.", turbo: "Größeres mehrsprachiges Modell, für weniger Speicherbedarf quantisiert.",
                large: "Vollständiges, unquantisiertes Large v3. Langsamer und speicherintensiver als Turbo; keine garantierte Verbesserung bei Fachbegriffen.",
                unavailable: "Laden und wählen Sie ein verfügbares Modell.",
                integrity: "Ein Modell ist unvollständig oder hat die SHA-256-Prüfung nicht bestanden. Erneut laden.",
                locked: "Fortsetzen behält das ursprüngliche Modell. Zum Wechsel die Transkription ausdrücklich neu starten.",
                restart: "Transkription neu starten?",
                restartWarning: "Ein Modellwechsel entfernt Transkript, Namenskorrekturen und Chat dieser Besprechung. Audio und visuelle Hinweise bleiben erhalten. Danach erneut transkribieren.")
        case .it:
            return .init(title: "Modelli locali di trascrizione", select: "Modello di trascrizione",
                download: "Scarica", downloaded: "Scaricato", integrated: "Gestito da macOS",
                use: "Usa", delete: "Elimina modello",
                privacy: "Solo i download dei modelli contattano Hugging Face. Audio trascritto su questo Mac, mai inviato. Questi modelli vocali sono separati dalla chat Ollama.",
                appleInfo: "Integrato in macOS. Apple gestisce le risorse linguistiche locali, non scaricate qui. Richiede supporto locale alla lingua, senza ripiego cloud.",
                whisperInfo: "Multilingue, francese incluso. Richiede whisper.cpp locale, installato separatamente con Homebrew. Nessuna installazione automatica.",
                runtime: "Installa whisper.cpp con Homebrew e aggiorna. I modelli non includono il motore.",
                install: "Installa motore con Homebrew", refresh: "Aggiorna",
                tiny: "Download minimo; veloce, meno preciso.", base: "Trascrizione multilingue leggera.",
                small: "Equilibrio tra risorse e qualità.", turbo: "Modello multilingue maggiore, quantizzato per ridurre disco e memoria.",
                large: "Large v3 completo, non quantizzato. Più lento e richiede più memoria di Turbo; nessun miglioramento garantito sui termini tecnici.",
                unavailable: "Scarica e scegli un modello disponibile.",
                integrity: "Modello incompleto o verifica SHA-256 fallita. Scaricalo nuovamente.",
                locked: "La ripresa conserva il modello originale. Riavvia la trascrizione per cambiarlo.",
                restart: "Riavviare la trascrizione?",
                restartWarning: "Cambiare modello elimina trascrizione, correzioni dei nomi e chat della riunione. Audio e indizi visivi restano. Potrai quindi trascrivere di nuovo.")
        case .tr:
            return .init(title: "Yerel transkripsiyon modelleri", select: "Transkripsiyon modeli",
                download: "İndir", downloaded: "İndirildi", integrated: "macOS yönetir",
                use: "Kullan", delete: "Modeli sil",
                privacy: "Yalnız model indirmeleri Hugging Face ile iletişim kurar. Ses bu Mac üzerinde yazıya dökülür, yüklenmez. Bu ses modelleri Ollama sohbetinden ayrıdır.",
                appleInfo: "macOS yerleşik özelliği. Yerel dil verilerini Apple yönetir, buradan indirilmez. Seçilen dil için yerel destek gerekir; bulut alternatifi yoktur.",
                whisperInfo: "Fransızca dahil çok dilli. Homebrew ile ayrıca kurulan yerel whisper.cpp motorunu gerektirir. Otomatik kurulum yoktur.",
                runtime: "Homebrew ile whisper.cpp kurup yenileyin. Modeller motoru içermez.",
                install: "Motoru Homebrew ile kur", refresh: "Yenile",
                tiny: "En küçük indirme; hızlı, daha az doğru.", base: "Hafif çok dilli transkripsiyon.",
                small: "Kaynak kullanımı ve kalite dengesi.", turbo: "Disk ve bellek için kuantize edilmiş büyük çok dilli model.",
                large: "Tam, kuantize edilmemiş Large v3. Turbo’dan yavaş ve daha fazla bellek gerektirir; teknik terimlerde iyileşme garantisi yoktur.",
                unavailable: "Kullanılabilir bir model indirip seçin.",
                integrity: "Model eksik veya SHA-256 doğrulaması başarısız. Yeniden indirin.",
                locked: "Devam etmek ilk modeli korur. Değiştirmek için transkripsiyonu yeniden başlatın.",
                restart: "Transkripsiyon yeniden başlatılsın mı?",
                restartWarning: "Model değişikliği bu toplantının metnini, ad düzeltmelerini ve sohbetini siler. Ses ve görsel kanıtlar korunur. Ardından yeniden yazıya dökebilirsiniz.")
        case .ru:
            return .init(title: "Локальные модели транскрипции", select: "Модель транскрипции",
                download: "Скачать", downloaded: "Скачано", integrated: "Управляется macOS",
                use: "Использовать", delete: "Удалить модель",
                privacy: "Только загрузка моделей обращается к Hugging Face. Звук обрабатывается на этом Mac и не отправляется. Эти речевые модели не относятся к чату Ollama.",
                appleInfo: "Встроено в macOS. Локальными языковыми ресурсами управляет Apple; здесь они не скачиваются. Нужна локальная поддержка языка, без облачной замены.",
                whisperInfo: "Многоязычная модель, включая французский. Нужен локальный whisper.cpp, установленный отдельно через Homebrew. Автоматической установки нет.",
                runtime: "Установите whisper.cpp через Homebrew и обновите. Модели не включают движок.",
                install: "Установить движок через Homebrew", refresh: "Обновить",
                tiny: "Минимальная загрузка; быстро, но менее точно.", base: "Лёгкая многоязычная транскрипция.",
                small: "Баланс ресурсов и качества.", turbo: "Более крупная многоязычная модель с квантизацией для экономии диска и памяти.",
                large: "Полная модель Large v3 без квантизации. Медленнее Turbo и требует больше памяти; улучшение технических терминов не гарантируется.",
                unavailable: "Скачайте и выберите доступную модель.",
                integrity: "Модель неполная или не прошла проверку SHA-256. Скачайте заново.",
                locked: "Продолжение сохраняет исходную модель. Для смены явно начните транскрипцию заново.",
                restart: "Начать транскрипцию заново?",
                restartWarning: "Смена модели удалит текст, исправления имён и чат этой встречи. Звук и визуальные данные сохранятся. Затем можно транскрибировать снова.")
        case .uk:
            return .init(title: "Локальні моделі транскрипції", select: "Модель транскрипції",
                download: "Завантажити", downloaded: "Завантажено", integrated: "Керується macOS",
                use: "Використати", delete: "Видалити модель",
                privacy: "Лише завантаження моделей звертається до Hugging Face. Звук обробляється на цьому Mac і не надсилається. Ці мовленнєві моделі окремі від чату Ollama.",
                appleInfo: "Вбудовано в macOS. Локальними мовними ресурсами керує Apple; тут вони не завантажуються. Потрібна локальна підтримка мови, без хмарної заміни.",
                whisperInfo: "Багатомовна модель, включно з французькою. Потрібен локальний whisper.cpp, встановлений окремо через Homebrew. Автоматичного встановлення немає.",
                runtime: "Встановіть whisper.cpp через Homebrew та оновіть. Моделі не містять рушія.",
                install: "Встановити рушій через Homebrew", refresh: "Оновити",
                tiny: "Мінімальне завантаження; швидко, але менш точно.", base: "Легка багатомовна транскрипція.",
                small: "Баланс ресурсів і якості.", turbo: "Більша багатомовна модель із квантуванням для економії диска й пам’яті.",
                large: "Повна модель Large v3 без квантування. Повільніша за Turbo та потребує більше пам’яті; покращення технічних термінів не гарантоване.",
                unavailable: "Завантажте й виберіть доступну модель.",
                integrity: "Модель неповна або не пройшла перевірку SHA-256. Завантажте знову.",
                locked: "Продовження зберігає початкову модель. Для зміни явно почніть транскрипцію заново.",
                restart: "Почати транскрипцію заново?",
                restartWarning: "Зміна моделі видалить текст, виправлення імен і чат зустрічі. Звук і візуальні дані збережуться. Потім можна транскрибувати знову.")
        case .sk:
            return .init(title: "Lokálne modely prepisu", select: "Model prepisu",
                download: "Stiahnuť", downloaded: "Stiahnuté", integrated: "Spravuje macOS",
                use: "Použiť", delete: "Odstrániť model",
                privacy: "Iba sťahovanie modelov kontaktuje Hugging Face. Zvuk sa prepisuje na tomto Macu, nikdy sa neodosiela. Tieto hlasové modely sú oddelené od chatu Ollama.",
                appleInfo: "Súčasť macOS. Lokálne jazykové dáta spravuje Apple, nesťahujú sa tu. Vyžaduje lokálnu podporu jazyka, bez náhrady v cloude.",
                whisperInfo: "Viacjazyčný, aj francúzština. Vyžaduje lokálny whisper.cpp, nainštalovaný osobitne cez Homebrew. Žiadna automatická inštalácia.",
                runtime: "Nainštalujte whisper.cpp cez Homebrew a obnovte. Modely neobsahujú nástroj.",
                install: "Nainštalovať nástroj cez Homebrew", refresh: "Obnoviť",
                tiny: "Najmenšie sťahovanie; rýchle, menej presné.", base: "Nenáročný viacjazyčný prepis.",
                small: "Rovnováha zdrojov a kvality.", turbo: "Väčší viacjazyčný model, kvantizovaný na úsporu disku a pamäte.",
                large: "Úplný nekvantizovaný Large v3. Pomalší a náročnejší na pamäť než Turbo; zlepšenie odborných výrazov nie je zaručené.",
                unavailable: "Stiahnite a vyberte dostupný model.",
                integrity: "Model je neúplný alebo neprešiel kontrolou SHA-256. Stiahnite ho znova.",
                locked: "Pokračovanie zachová pôvodný model. Na zmenu výslovne začnite prepis odznova.",
                restart: "Začať prepis odznova?",
                restartWarning: "Zmena modelu odstráni prepis, opravy mien a chat schôdze. Zvuk a vizuálne údaje zostanú. Potom môžete prepis zopakovať.")
        case .ja:
            return .init(title: "ローカル文字起こしモデル", select: "文字起こしモデル",
                download: "ダウンロード", downloaded: "ダウンロード済み", integrated: "macOSが管理",
                use: "使用", delete: "モデルを削除",
                privacy: "Hugging Faceへの接続はモデルのダウンロード時のみです。音声はこのMacで処理され、送信されません。Ollamaチャットとは別の音声モデルです。",
                appleInfo: "macOS標準機能です。ローカル言語データはAppleが管理し、ここではダウンロードしません。選択言語の端末内対応が必要で、クラウドには切り替えません。",
                whisperInfo: "フランス語を含む多言語対応。Homebrewで別途導入するローカルwhisper.cppが必要です。自動インストールはしません。",
                runtime: "Homebrewでwhisper.cppを導入して更新してください。モデルには実行エンジンが含まれません。",
                install: "Homebrewでエンジンを導入", refresh: "更新",
                tiny: "最小のダウンロード。高速ですが精度は低めです。", base: "軽量な多言語文字起こし。",
                small: "リソース使用量と品質のバランス。", turbo: "ディスクとメモリを節約する量子化済み大型多言語モデル。",
                large: "量子化していない完全版Large v3。Turboより低速で多くのメモリを使います。専門用語の認識改善は保証されません。",
                unavailable: "利用可能なモデルをダウンロードして選択してください。",
                integrity: "モデルが不完全かSHA-256検証に失敗しました。再ダウンロードしてください。",
                locked: "再開時は元のモデルを使います。変更するには文字起こしを最初からやり直してください。",
                restart: "文字起こしをやり直しますか？",
                restartWarning: "モデルを変更すると、この会議の文字起こし、話者名の修正、チャットが削除されます。音声と視覚情報は保持され、再度文字起こしできます。")
        case .ko:
            return .init(title: "로컬 전사 모델", select: "전사 모델",
                download: "다운로드", downloaded: "다운로드됨", integrated: "macOS에서 관리",
                use: "사용", delete: "모델 삭제",
                privacy: "모델 다운로드만 Hugging Face에 연결합니다. 오디오는 이 Mac에서 전사되며 전송되지 않습니다. Ollama 채팅과 별개의 음성 모델입니다.",
                appleInfo: "macOS 내장 기능입니다. 로컬 언어 자료는 Apple에서 관리하며 여기서 다운로드하지 않습니다. 선택한 언어의 기기 내 지원이 필요하며 클라우드로 전환하지 않습니다.",
                whisperInfo: "프랑스어를 포함한 다국어 지원. Homebrew로 별도 설치하는 로컬 whisper.cpp 엔진이 필요합니다. 자동 설치하지 않습니다.",
                runtime: "Homebrew로 whisper.cpp를 설치한 후 새로 고치세요. 모델에는 엔진이 포함되지 않습니다.",
                install: "Homebrew로 엔진 설치", refresh: "새로 고침",
                tiny: "최소 다운로드. 빠르지만 정확도는 낮습니다.", base: "가벼운 다국어 전사.",
                small: "자원 사용량과 품질의 균형.", turbo: "디스크와 메모리를 절약하도록 양자화한 대형 다국어 모델.",
                large: "양자화하지 않은 전체 Large v3. Turbo보다 느리고 메모리가 더 필요합니다. 전문 용어의 인식 개선은 보장되지 않습니다.",
                unavailable: "사용 가능한 모델을 다운로드하고 선택하세요.",
                integrity: "모델이 불완전하거나 SHA-256 검증에 실패했습니다. 다시 다운로드하세요.",
                locked: "이어하기는 기존 모델을 유지합니다. 변경하려면 전사를 처음부터 다시 시작하세요.",
                restart: "전사를 다시 시작할까요?",
                restartWarning: "모델 변경 시 이 회의의 전사, 이름 수정 및 채팅이 삭제됩니다. 오디오와 시각적 자료는 보존되며 다시 전사할 수 있습니다.")
        case .zhHans:
            return .init(title: "本地转录模型", select: "转录模型",
                download: "下载", downloaded: "已下载", integrated: "由 macOS 管理",
                use: "使用", delete: "删除模型",
                privacy: "仅下载模型时连接 Hugging Face。音频在此 Mac 上转录，从不上传。这些语音模型与 Ollama 聊天模型不同。",
                appleInfo: "macOS 内置。本地语言资源由 Apple 管理，不在此下载。所选语言必须支持设备端识别，不会回退到云端。",
                whisperInfo: "多语言，包含法语。需要通过 Homebrew 单独安装本地 whisper.cpp 引擎。不会自动安装。",
                runtime: "请通过 Homebrew 安装 whisper.cpp，然后刷新。模型不包含运行引擎。",
                install: "通过 Homebrew 安装引擎", refresh: "刷新",
                tiny: "下载最小；速度快，准确度较低。", base: "轻量多语言转录。",
                small: "平衡资源使用与转录质量。", turbo: "较大的多语言模型，经过量化以节省磁盘和内存。",
                large: "未量化的完整 Large v3。比 Turbo 更慢且需要更多内存；不保证改善技术术语识别。",
                unavailable: "请下载并选择可用的转录模型。",
                integrity: "模型不完整或 SHA-256 验证失败。请重新下载。",
                locked: "继续转录会保留原模型。更换模型需要明确重新开始转录。",
                restart: "重新开始转录？",
                restartWarning: "更换模型会删除此会议的转录、姓名修正及聊天。音频与视觉线索会保留，之后可以重新转录。")
        case .zhTW:
            return .init(title: "本機轉錄模型", select: "轉錄模型",
                download: "下載", downloaded: "已下載", integrated: "由 macOS 管理",
                use: "使用", delete: "刪除模型",
                privacy: "僅下載模型時連接 Hugging Face。音訊在此 Mac 上轉錄，絕不上傳。這些語音模型與 Ollama 聊天模型不同。",
                appleInfo: "macOS 內建。本機語言資源由 Apple 管理，不在此下載。所選語言必須支援裝置端辨識，不會改用雲端。",
                whisperInfo: "多語言，包含法語。需要透過 Homebrew 另外安裝本機 whisper.cpp 引擎。不會自動安裝。",
                runtime: "請透過 Homebrew 安裝 whisper.cpp，然後重新整理。模型不包含執行引擎。",
                install: "透過 Homebrew 安裝引擎", refresh: "重新整理",
                tiny: "下載最小；速度快，準確度較低。", base: "輕量多語言轉錄。",
                small: "平衡資源使用與轉錄品質。", turbo: "較大的多語言模型，經量化以節省磁碟與記憶體。",
                large: "未量化的完整 Large v3。比 Turbo 更慢且需要更多記憶體；不保證改善專業術語辨識。",
                unavailable: "請下載並選擇可用的轉錄模型。",
                integrity: "模型不完整或 SHA-256 驗證失敗。請重新下載。",
                locked: "繼續轉錄會保留原模型。更換模型需要明確重新開始轉錄。",
                restart: "重新開始轉錄？",
                restartWarning: "更換模型會刪除此會議的轉錄、姓名修正與聊天。音訊及視覺線索會保留，之後可重新轉錄。")
        case .zhHK:
            return .init(title: "本機轉錄模型", select: "轉錄模型",
                download: "下載", downloaded: "已下載", integrated: "由 macOS 管理",
                use: "使用", delete: "刪除模型",
                privacy: "僅下載模型時連接 Hugging Face。音訊在此 Mac 上轉錄，絕不上傳。這些語音模型與 Ollama 聊天模型不同。",
                appleInfo: "macOS 內建。本機語言資源由 Apple 管理，不在此下載。所選語言必須支援裝置端辨識，不會改用雲端。",
                whisperInfo: "多語言，包含法語。需要透過 Homebrew 另外安裝本機 whisper.cpp 引擎。不會自動安裝。",
                runtime: "請透過 Homebrew 安裝 whisper.cpp，然後重新整理。模型不包含執行引擎。",
                install: "透過 Homebrew 安裝引擎", refresh: "重新整理",
                tiny: "下載最小；速度快，準確度較低。", base: "輕量多語言轉錄。",
                small: "平衡資源使用與轉錄品質。", turbo: "較大的多語言模型，經量化以節省磁碟與記憶體。",
                large: "未量化的完整 Large v3。比 Turbo 更慢且需要更多記憶體；不保證改善專業術語辨識。",
                unavailable: "請下載並選擇可用的轉錄模型。",
                integrity: "模型不完整或 SHA-256 驗證失敗。請重新下載。",
                locked: "繼續轉錄會保留原模型。更換模型需要明確重新開始轉錄。",
                restart: "重新開始轉錄？",
                restartWarning: "更換模型會刪除此會議的轉錄、姓名修正與聊天。音訊及視覺線索會保留，之後可重新轉錄。")
        }
    }
}
