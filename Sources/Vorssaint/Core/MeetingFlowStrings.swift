// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct MeetingFlowStrings {
    let start, consentNotice, optionalTitle, options, sessionOptions: String
    let starting, saving, recording, transcribing, afterStop, empty, noSpeech, stopAndTranscribe: String
    let recent, audioOnly: String
}

extension FeatureStrings {
    static func meetingFlow(_ language: AppLanguage) -> MeetingFlowStrings {
        switch language {
        case .enUS:
            return .init(start: "Participants informed — start",
                consentNotice: "Records all other apps’ sound and your microphone. By starting, you confirm that participants have been informed and the required consent obtained.",
                optionalTitle: "Meeting name (optional)", options: "Recording options", sessionOptions: "This meeting’s model",
                starting: "Checking microphone permission and preparing recording…", saving: "Finalizing audio…",
                recording: "Recording", transcribing: "Transcribing locally…",
                afterStop: "Audio is being recorded. Text is generated after Stop and transcribe, not live.",
                empty: "Start a meeting, then stop to get its local transcript.",
                noSpeech: "No speech was recognized. Audio was kept; check the tracks or choose another model.",
                stopAndTranscribe: "Stop and transcribe",
                recent: "Recent meetings", audioOnly: "Audio-only recording here. Configure optional visual suggestions in the full meeting window.")
        case .fr:
            return .init(start: "Participants informés — démarrer",
                consentNotice: "Enregistre le son de toutes les autres apps et le micro. En démarrant, vous confirmez avoir informé les participants et obtenu le consentement requis.",
                optionalTitle: "Nom de la réunion (facultatif)", options: "Options d’enregistrement", sessionOptions: "Modèle de cette réunion",
                starting: "Vérification du micro et préparation de l’enregistrement…", saving: "Finalisation de l’audio…",
                recording: "Enregistrement en cours", transcribing: "Transcription locale en cours…",
                afterStop: "Le son est enregistré. Le texte sera généré après « Arrêter et transcrire », pas en direct.",
                empty: "Démarrez une réunion, puis arrêtez pour obtenir sa transcription locale.",
                noSpeech: "Aucune parole reconnue. Le son est conservé ; vérifiez les pistes ou choisissez un autre modèle.",
                stopAndTranscribe: "Arrêter et transcrire",
                recent: "Réunions récentes", audioOnly: "Enregistrement audio seul ici. Réglez les suggestions visuelles facultatives dans la fenêtre complète.")
        case .ptBR:
            return .init(start: "Participantes informados — iniciar",
                consentNotice: "Grava o som de todos os outros apps e seu microfone. Ao iniciar, você confirma que informou os participantes e obteve o consentimento necessário.",
                optionalTitle: "Nome da reunião (opcional)", options: "Opções de gravação", sessionOptions: "Modelo desta reunião",
                starting: "Verificando permissão do microfone e preparando gravação…", saving: "Finalizando áudio…",
                recording: "Gravando", transcribing: "Transcrevendo localmente…",
                afterStop: "O áudio está sendo gravado. O texto é gerado após Parar e transcrever, não ao vivo.",
                empty: "Inicie uma reunião e pare para obter a transcrição local.",
                noSpeech: "Nenhuma fala reconhecida. Áudio mantido; verifique as faixas ou escolha outro modelo.",
                stopAndTranscribe: "Parar e transcrever",
                recent: "Reuniões recentes", audioOnly: "Aqui, gravação apenas de áudio. Configure sugestões visuais opcionais na janela completa.")
        case .es:
            return .init(start: "Participantes informados — iniciar",
                consentNotice: "Graba el sonido de las demás apps y tu micrófono. Al iniciar, confirmas que has informado a los participantes y obtenido el consentimiento necesario.",
                optionalTitle: "Nombre de reunión (opcional)", options: "Opciones de grabación", sessionOptions: "Modelo de esta reunión",
                starting: "Comprobando permiso del micrófono y preparando grabación…", saving: "Finalizando audio…",
                recording: "Grabando", transcribing: "Transcribiendo localmente…",
                afterStop: "Se está grabando audio. El texto se genera tras Detener y transcribir, no en directo.",
                empty: "Inicia una reunión y detén para obtener su transcripción local.",
                noSpeech: "No se reconoció voz. Audio conservado; revisa las pistas o elige otro modelo.",
                stopAndTranscribe: "Detener y transcribir",
                recent: "Reuniones recientes", audioOnly: "Aquí se graba solo audio. Configura las sugerencias visuales opcionales en la ventana completa.")
        case .de:
            return .init(start: "Teilnehmer informiert — starten",
                consentNotice: "Nimmt den Ton aller anderen Apps und Ihr Mikrofon auf. Mit dem Start bestätigen Sie, dass die Teilnehmer informiert wurden und die erforderliche Zustimmung vorliegt.",
                optionalTitle: "Besprechungsname (optional)", options: "Aufnahmeoptionen", sessionOptions: "Modell dieser Besprechung",
                starting: "Mikrofonberechtigung prüfen und Aufnahme vorbereiten…", saving: "Audio abschließen…",
                recording: "Aufnahme läuft", transcribing: "Lokale Transkription läuft…",
                afterStop: "Audio wird aufgenommen. Text entsteht nach Stoppen und transkribieren, nicht live.",
                empty: "Besprechung starten und dann stoppen, um die lokale Transkription zu erhalten.",
                noSpeech: "Keine Sprache erkannt. Audio bleibt erhalten; prüfen Sie die Spuren oder wählen Sie ein anderes Modell.",
                stopAndTranscribe: "Stoppen und transkribieren",
                recent: "Letzte Besprechungen", audioOnly: "Hier wird nur Audio aufgenommen. Optionale visuelle Vorschläge im vollständigen Fenster einstellen.")
        case .it:
            return .init(start: "Partecipanti informati — avvia",
                consentNotice: "Registra l’audio delle altre app e il microfono. Avviando confermi di aver informato i partecipanti e ottenuto il consenso necessario.",
                optionalTitle: "Nome riunione (facoltativo)", options: "Opzioni di registrazione", sessionOptions: "Modello della riunione",
                starting: "Verifica del permesso microfono e preparazione…", saving: "Finalizzazione audio…",
                recording: "Registrazione in corso", transcribing: "Trascrizione locale in corso…",
                afterStop: "Audio in registrazione. Il testo viene generato dopo Ferma e trascrivi, non dal vivo.",
                empty: "Avvia una riunione e fermala per ottenere la trascrizione locale.",
                noSpeech: "Nessun parlato riconosciuto. Audio conservato; verifica le tracce o scegli un altro modello.",
                stopAndTranscribe: "Ferma e trascrivi",
                recent: "Riunioni recenti", audioOnly: "Qui si registra solo l’audio. Configura i suggerimenti visivi facoltativi nella finestra completa.")
        case .tr:
            return .init(start: "Katılımcılar bilgilendirildi — başlat",
                consentNotice: "Diğer tüm uygulamaların sesini ve mikrofonunuzu kaydeder. Başlatarak katılımcıları bilgilendirdiğinizi ve gerekli onayı aldığınızı doğrularsınız.",
                optionalTitle: "Toplantı adı (isteğe bağlı)", options: "Kayıt seçenekleri", sessionOptions: "Bu toplantının modeli",
                starting: "Mikrofon izni kontrol ediliyor ve kayıt hazırlanıyor…", saving: "Ses tamamlanıyor…",
                recording: "Kayıt sürüyor", transcribing: "Yerel transkripsiyon sürüyor…",
                afterStop: "Ses kaydediliyor. Metin, Durdur ve yazıya dök sonrasında oluşturulur; canlı değildir.",
                empty: "Toplantı başlatıp durdurarak yerel metnini alın.",
                noSpeech: "Konuşma tanınmadı. Ses korundu; kanalları kontrol edin veya başka model seçin.",
                stopAndTranscribe: "Durdur ve yazıya dök",
                recent: "Son toplantılar", audioOnly: "Burada yalnız ses kaydedilir. İsteğe bağlı görsel önerileri tam toplantı penceresinde ayarlayın.")
        case .ru:
            return .init(start: "Участники уведомлены — начать",
                consentNotice: "Записываются звук всех других приложений и микрофон. Начиная запись, вы подтверждаете уведомление участников и получение необходимого согласия.",
                optionalTitle: "Название встречи (необязательно)", options: "Параметры записи", sessionOptions: "Модель этой встречи",
                starting: "Проверка доступа к микрофону и подготовка записи…", saving: "Завершение аудио…",
                recording: "Идёт запись", transcribing: "Локальная транскрипция…",
                afterStop: "Звук записывается. Текст появится после остановки и транскрипции, не в реальном времени.",
                empty: "Начните встречу и остановите запись для локальной транскрипции.",
                noSpeech: "Речь не распознана. Звук сохранён; проверьте дорожки или выберите другую модель.",
                stopAndTranscribe: "Остановить и транскрибировать",
                recent: "Последние встречи", audioOnly: "Здесь записывается только звук. Необязательные визуальные подсказки настраиваются в полном окне.")
        case .uk:
            return .init(start: "Учасники повідомлені — почати",
                consentNotice: "Записуються звук усіх інших програм і мікрофон. Починаючи запис, ви підтверджуєте повідомлення учасників і отримання необхідної згоди.",
                optionalTitle: "Назва зустрічі (необов’язково)", options: "Параметри запису", sessionOptions: "Модель цієї зустрічі",
                starting: "Перевірка дозволу мікрофона та підготовка запису…", saving: "Завершення аудіо…",
                recording: "Триває запис", transcribing: "Локальна транскрипція…",
                afterStop: "Звук записується. Текст з’явиться після зупинки й транскрипції, не наживо.",
                empty: "Почніть зустріч і зупиніть запис для локальної транскрипції.",
                noSpeech: "Мовлення не розпізнано. Звук збережено; перевірте доріжки або виберіть іншу модель.",
                stopAndTranscribe: "Зупинити й транскрибувати",
                recent: "Останні зустрічі", audioOnly: "Тут записується лише звук. Необов’язкові візуальні підказки налаштовуються в повному вікні.")
        case .sk:
            return .init(start: "Účastníci informovaní — spustiť",
                consentNotice: "Nahráva zvuk všetkých ostatných aplikácií a mikrofón. Spustením potvrdzujete informovanie účastníkov a získanie potrebného súhlasu.",
                optionalTitle: "Názov schôdze (voliteľné)", options: "Možnosti nahrávania", sessionOptions: "Model tejto schôdze",
                starting: "Kontrola oprávnenia mikrofónu a príprava nahrávania…", saving: "Dokončovanie zvuku…",
                recording: "Nahrávanie prebieha", transcribing: "Lokálny prepis prebieha…",
                afterStop: "Zvuk sa nahráva. Text vznikne po zastavení a prepise, nie naživo.",
                empty: "Spustite schôdzu a zastavte ju na získanie lokálneho prepisu.",
                noSpeech: "Reč nebola rozpoznaná. Zvuk zostal uložený; skontrolujte stopy alebo vyberte iný model.",
                stopAndTranscribe: "Zastaviť a prepísať",
                recent: "Nedávne schôdze", audioOnly: "Tu sa nahráva iba zvuk. Voliteľné vizuálne návrhy nastavte v úplnom okne schôdze.")
        case .ja:
            return .init(start: "参加者に通知済み — 開始",
                consentNotice: "他のすべてのアプリの音声とマイクを録音します。開始すると、参加者に通知し必要な同意を得たことを確認します。",
                optionalTitle: "会議名（任意）", options: "録音オプション", sessionOptions: "この会議のモデル",
                starting: "マイクの許可を確認し録音を準備中…", saving: "音声を保存中…",
                recording: "録音中", transcribing: "ローカルで文字起こし中…",
                afterStop: "音声を録音中です。文字起こしは停止後に作成され、リアルタイムではありません。",
                empty: "会議を開始し、停止するとローカルで文字起こしします。",
                noSpeech: "発話を認識できませんでした。音声は保存されています。トラックを確認するか別のモデルを選んでください。",
                stopAndTranscribe: "停止して文字起こし",
                recent: "最近の会議", audioOnly: "ここでは音声のみ録音します。任意の視覚的な提案は会議の全体ウインドウで設定してください。")
        case .ko:
            return .init(start: "참가자에게 알림 — 시작",
                consentNotice: "다른 모든 앱의 소리와 마이크를 녹음합니다. 시작하면 참가자에게 알리고 필요한 동의를 받았음을 확인합니다.",
                optionalTitle: "회의 이름(선택 사항)", options: "녹음 옵션", sessionOptions: "이 회의의 모델",
                starting: "마이크 권한 확인 및 녹음 준비 중…", saving: "오디오 저장 중…",
                recording: "녹음 중", transcribing: "로컬 전사 중…",
                afterStop: "오디오가 녹음 중입니다. 텍스트는 중지 후 생성되며 실시간이 아닙니다.",
                empty: "회의를 시작한 다음 중지하면 로컬 전사가 생성됩니다.",
                noSpeech: "음성을 인식하지 못했습니다. 오디오는 보존되었습니다. 트랙을 확인하거나 다른 모델을 선택하세요.",
                stopAndTranscribe: "중지 및 전사",
                recent: "최근 회의", audioOnly: "여기서는 오디오만 녹음합니다. 선택적인 시각적 제안은 전체 회의 창에서 설정하세요.")
        case .zhHans:
            return .init(start: "已告知参与者 — 开始",
                consentNotice: "录制其他所有应用的声音和麦克风。开始即确认已告知参与者并取得必要同意。",
                optionalTitle: "会议名称（可选）", options: "录音选项", sessionOptions: "此会议的模型",
                starting: "正在检查麦克风权限并准备录音…", saving: "正在完成音频保存…",
                recording: "正在录音", transcribing: "正在本地转录…",
                afterStop: "正在录音。文本将在停止并转录后生成，并非实时转录。",
                empty: "开始会议，然后停止即可获取本地转录。",
                noSpeech: "未识别到语音。音频已保留，请检查音轨或选择其他模型。",
                stopAndTranscribe: "停止并转录",
                recent: "最近的会议", audioOnly: "此处仅录制音频。请在完整会议窗口中配置可选的视觉建议。")
        case .zhTW:
            return .init(start: "已告知參與者 — 開始",
                consentNotice: "錄製其他所有 App 的聲音和麥克風。開始即確認已告知參與者並取得必要同意。",
                optionalTitle: "會議名稱（選填）", options: "錄音選項", sessionOptions: "此會議的模型",
                starting: "正在檢查麥克風權限並準備錄音…", saving: "正在完成音訊儲存…",
                recording: "正在錄音", transcribing: "正在本機轉錄…",
                afterStop: "正在錄音。文字將在停止並轉錄後產生，並非即時轉錄。",
                empty: "開始會議，然後停止即可取得本機轉錄。",
                noSpeech: "未辨識到語音。音訊已保留，請檢查音軌或選擇其他模型。",
                stopAndTranscribe: "停止並轉錄",
                recent: "最近的會議", audioOnly: "此處僅錄製音訊。請在完整會議視窗中設定選用的視覺建議。")
        case .zhHK:
            return .init(start: "已告知參與者 — 開始",
                consentNotice: "錄製其他所有 App 的聲音和咪高峰。開始即確認已告知參與者並取得必要同意。",
                optionalTitle: "會議名稱（選填）", options: "錄音選項", sessionOptions: "此會議的模型",
                starting: "正在檢查咪高峰權限並準備錄音…", saving: "正在完成音訊儲存…",
                recording: "正在錄音", transcribing: "正在本機轉錄…",
                afterStop: "正在錄音。文字將在停止並轉錄後產生，並非即時轉錄。",
                empty: "開始會議，然後停止即可取得本機轉錄。",
                noSpeech: "未辨識到語音。音訊已保留，請檢查音軌或選擇其他模型。",
                stopAndTranscribe: "停止並轉錄",
                recent: "最近的會議", audioOnly: "此處僅錄製音訊。請在完整會議視窗中設定選用的視覺建議。")
        }
    }
}
