// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct MeetingStrings {
    let title, open, record, transcribe, ask, question, model, language: String
    let consent, description, busy, selfVoice, remoteVoice: String
    let export, delete, reveal, unsupported, offline, failureFormat: String
    let interrupted, noSystemSound, contextLimit, localModel, speechPermission, speechExplanation: String
}

extension FeatureStrings {
    static func meetings(_ language: AppLanguage) -> MeetingStrings {
        switch language {
        case .enUS:
            return MeetingStrings(
                title: "Meeting notes", open: "Open meetings", record: "Record meeting",
                transcribe: "Transcribe offline", ask: "Ask locally", question: "Ask about this meeting",
                model: "Ollama model", language: "Spoken language",
                consent: "I have informed the participants and obtained the required consent.",
                description: "Records the Mac’s sound and your microphone separately, without changing your output. All apps are captured. Transcription runs locally after recording; remote voices are mixed, not automatically identified. Use headphones to avoid echo.",
                busy: "Working…", selfVoice: "You", remoteVoice: "Remote participants",
                export: "Export transcript", delete: "Delete meeting and audio", reveal: "Show local files",
                unsupported: "Recording requires macOS 14.4 or newer.",
                offline: "Allow Speech Recognition and install the on-device speech model for the selected language in macOS. No cloud fallback is used.",
                failureFormat: "Meeting operation failed: %@",
                interrupted: "Recording was interrupted. Existing audio was kept; check for missing passages.",
                noSystemSound: "No system sound was captured. Check the system audio recording permission and play sound before trying again.",
                contextLimit: "The meeting exceeds the local context budget, or the model supports fewer than 32,768 tokens. No transcript was silently truncated.",
                localModel: "Select an installed local GGUF Ollama model. Cloud models are refused. Start Ollama with OLLAMA_NO_CLOUD=1.",
                speechPermission: "Speech Recognition",
                speechExplanation: "Transcribes recorded meetings on this Mac only, when you request it.")
        case .fr:
            return MeetingStrings(
                title: "Notes de réunion", open: "Ouvrir les réunions", record: "Enregistrer la réunion",
                transcribe: "Transcrire hors ligne", ask: "Demander à l’IA locale", question: "Question sur cette réunion",
                model: "Modèle Ollama", language: "Langue parlée",
                consent: "J’ai informé les participants et obtenu le consentement requis.",
                description: "Enregistre séparément le son du Mac et votre micro, sans changer la sortie. Toutes les apps sont capturées. Transcription locale après l’enregistrement ; les voix distantes sont mélangées, pas identifiées automatiquement. Utilisez un casque pour éviter l’écho.",
                busy: "Traitement…", selfVoice: "Vous", remoteVoice: "Participants distants",
                export: "Exporter la transcription", delete: "Supprimer la réunion et le son", reveal: "Afficher les fichiers locaux",
                unsupported: "L’enregistrement nécessite macOS 14.4 ou ultérieur.",
                offline: "Autorisez Reconnaissance vocale et installez le modèle vocal local de la langue choisie dans macOS. Aucun repli vers le cloud.",
                failureFormat: "Échec de l’opération : %@",
                interrupted: "Enregistrement interrompu. Le son existant est conservé ; vérifiez les passages manquants.",
                noSystemSound: "Aucun son système capturé. Vérifiez l’autorisation d’enregistrement audio système et lancez du son avant de réessayer.",
                contextLimit: "La réunion dépasse le budget de contexte local ou le modèle accepte moins de 32 768 tokens. La transcription n’a pas été tronquée silencieusement.",
                localModel: "Choisissez un modèle GGUF Ollama installé localement. Les modèles cloud sont refusés. Lancez Ollama avec OLLAMA_NO_CLOUD=1.",
                speechPermission: "Reconnaissance vocale",
                speechExplanation: "Transcrit vos réunions uniquement sur ce Mac, à votre demande.")
        case .ptBR:
            return MeetingStrings(
                title: "Notas de reunião", open: "Abrir reuniões", record: "Gravar reunião",
                transcribe: "Transcrever offline", ask: "Perguntar à IA local", question: "Pergunte sobre esta reunião",
                model: "Modelo Ollama", language: "Idioma falado",
                consent: "Informei os participantes e obtive o consentimento necessário.",
                description: "Grava o som do Mac e o microfone separadamente, sem mudar a saída. Captura todos os apps. Transcrição local após a gravação; vozes remotas são misturadas, sem identificação automática. Use fones para evitar eco.",
                busy: "Processando…", selfVoice: "Você", remoteVoice: "Participantes remotos",
                export: "Exportar transcrição", delete: "Excluir reunião e áudio", reveal: "Mostrar arquivos locais",
                unsupported: "A gravação requer macOS 14.4 ou posterior.",
                offline: "Permita o Reconhecimento de Fala e instale o modelo de voz local do idioma no macOS. Não há alternativa na nuvem.",
                failureFormat: "Falha na operação: %@",
                interrupted: "Gravação interrompida. O áudio existente foi mantido; verifique trechos ausentes.",
                noSystemSound: "Nenhum som do sistema capturado. Verifique a permissão de gravação de áudio do sistema e reproduza som antes de tentar novamente.",
                contextLimit: "A reunião excede o contexto local ou o modelo suporta menos de 32.768 tokens. A transcrição não foi truncada silenciosamente.",
                localModel: "Escolha um modelo GGUF Ollama instalado localmente. Modelos de nuvem são recusados. Inicie o Ollama com OLLAMA_NO_CLOUD=1.",
                speechPermission: "Reconhecimento de Fala", speechExplanation: "Transcreve reuniões somente neste Mac, a seu pedido.")
        case .es:
            return MeetingStrings(
                title: "Notas de reunión", open: "Abrir reuniones", record: "Grabar reunión",
                transcribe: "Transcribir sin conexión", ask: "Preguntar a la IA local", question: "Pregunta sobre esta reunión",
                model: "Modelo Ollama", language: "Idioma hablado",
                consent: "He informado a los participantes y obtenido el consentimiento necesario.",
                description: "Graba por separado el sonido del Mac y el micrófono, sin cambiar la salida. Captura todas las apps. Transcripción local tras grabar; las voces remotas se mezclan, sin identificación automática. Usa auriculares para evitar eco.",
                busy: "Procesando…", selfVoice: "Tú", remoteVoice: "Participantes remotos",
                export: "Exportar transcripción", delete: "Eliminar reunión y audio", reveal: "Mostrar archivos locales",
                unsupported: "La grabación requiere macOS 14.4 o posterior.",
                offline: "Permite Reconocimiento de voz e instala el modelo local del idioma en macOS. No se usa la nube como alternativa.",
                failureFormat: "Error en la operación: %@",
                interrupted: "Grabación interrumpida. Se conservó el audio existente; comprueba los pasajes que faltan.",
                noSystemSound: "No se capturó sonido del sistema. Comprueba el permiso de grabación de audio del sistema y reproduce sonido antes de reintentar.",
                contextLimit: "La reunión excede el contexto local o el modelo admite menos de 32.768 tokens. La transcripción no se ha truncado en silencio.",
                localModel: "Elige un modelo GGUF Ollama instalado localmente. Se rechazan modelos de nube. Inicia Ollama con OLLAMA_NO_CLOUD=1.",
                speechPermission: "Reconocimiento de voz", speechExplanation: "Transcribe reuniones solo en este Mac, cuando lo solicitas.")
        case .de:
            return MeetingStrings(
                title: "Besprechungsnotizen", open: "Besprechungen öffnen", record: "Besprechung aufnehmen",
                transcribe: "Offline transkribieren", ask: "Lokale KI fragen", question: "Frage zu dieser Besprechung",
                model: "Ollama-Modell", language: "Gesprochene Sprache",
                consent: "Ich habe die Teilnehmer informiert und die erforderliche Zustimmung eingeholt.",
                description: "Nimmt Mac-Ton und Mikrofon getrennt auf, ohne die Ausgabe zu ändern. Alle Apps werden erfasst. Lokale Transkription nach der Aufnahme; entfernte Stimmen bleiben gemischt, ohne automatische Zuordnung. Kopfhörer vermeiden Echo.",
                busy: "Verarbeitung…", selfVoice: "Sie", remoteVoice: "Entfernte Teilnehmer",
                export: "Transkript exportieren", delete: "Besprechung und Audio löschen", reveal: "Lokale Dateien anzeigen",
                unsupported: "Die Aufnahme erfordert macOS 14.4 oder neuer.",
                offline: "Erlauben Sie Spracherkennung und installieren Sie das lokale Sprachmodell in macOS. Kein Cloud-Ersatz.",
                failureFormat: "Vorgang fehlgeschlagen: %@",
                interrupted: "Aufnahme unterbrochen. Vorhandenes Audio wurde behalten; prüfen Sie fehlende Passagen.",
                noSystemSound: "Kein Systemton erfasst. Prüfen Sie die Berechtigung für Systemaudioaufnahmen und spielen Sie vor dem nächsten Versuch Ton ab.",
                contextLimit: "Die Besprechung überschreitet das lokale Kontextlimit oder das Modell unterstützt weniger als 32.768 Tokens. Das Transkript wurde nicht still gekürzt.",
                localModel: "Wählen Sie ein lokal installiertes GGUF-Ollama-Modell. Cloud-Modelle werden abgelehnt. Starten Sie Ollama mit OLLAMA_NO_CLOUD=1.",
                speechPermission: "Spracherkennung", speechExplanation: "Transkribiert Besprechungen auf Wunsch ausschließlich auf diesem Mac.")
        case .it:
            return MeetingStrings(
                title: "Note riunione", open: "Apri riunioni", record: "Registra riunione",
                transcribe: "Trascrivi offline", ask: "Chiedi all’IA locale", question: "Domanda sulla riunione",
                model: "Modello Ollama", language: "Lingua parlata",
                consent: "Ho informato i partecipanti e ottenuto il consenso necessario.",
                description: "Registra separatamente audio del Mac e microfono senza cambiare l’uscita. Acquisisce tutte le app. Trascrizione locale dopo la registrazione; voci remote mescolate, non identificate automaticamente. Usa cuffie per evitare eco.",
                busy: "Elaborazione…", selfVoice: "Tu", remoteVoice: "Partecipanti remoti",
                export: "Esporta trascrizione", delete: "Elimina riunione e audio", reveal: "Mostra file locali",
                unsupported: "La registrazione richiede macOS 14.4 o successivo.",
                offline: "Consenti Riconoscimento vocale e installa il modello vocale locale della lingua in macOS. Nessun ripiego sul cloud.",
                failureFormat: "Operazione non riuscita: %@",
                interrupted: "Registrazione interrotta. Audio esistente conservato; controlla i passaggi mancanti.",
                noSystemSound: "Nessun audio di sistema acquisito. Controlla il permesso di registrazione audio di sistema e riproduci audio prima di riprovare.",
                contextLimit: "La riunione supera il contesto locale o il modello supporta meno di 32.768 token. La trascrizione non è stata troncata in silenzio.",
                localModel: "Scegli un modello GGUF Ollama installato localmente. Modelli cloud rifiutati. Avvia Ollama con OLLAMA_NO_CLOUD=1.",
                speechPermission: "Riconoscimento vocale", speechExplanation: "Trascrive riunioni solo su questo Mac, su richiesta.")
        case .tr:
            return MeetingStrings(
                title: "Toplantı notları", open: "Toplantıları aç", record: "Toplantıyı kaydet",
                transcribe: "Çevrimdışı yazıya dök", ask: "Yerel yapay zekâya sor", question: "Bu toplantı hakkında soru sor",
                model: "Ollama modeli", language: "Konuşulan dil",
                consent: "Katılımcıları bilgilendirdim ve gerekli onayı aldım.",
                description: "Çıkışı değiştirmeden Mac sesini ve mikrofonu ayrı kaydeder. Tüm uygulamalar yakalanır. Kayıt sonrası yerel döküm; uzak sesler karışıktır, otomatik tanımlanmaz. Yankıyı önlemek için kulaklık kullanın.",
                busy: "İşleniyor…", selfVoice: "Siz", remoteVoice: "Uzak katılımcılar",
                export: "Dökümü dışa aktar", delete: "Toplantıyı ve sesi sil", reveal: "Yerel dosyaları göster",
                unsupported: "Kayıt için macOS 14.4 veya üstü gerekir.",
                offline: "Konuşma Tanıma iznini verin ve dilin yerel ses modelini macOS’te yükleyin. Bulut alternatifi kullanılmaz.",
                failureFormat: "İşlem başarısız: %@",
                interrupted: "Kayıt kesildi. Mevcut ses korundu; eksik bölümleri kontrol edin.",
                noSystemSound: "Sistem sesi yakalanmadı. Sistem sesi kayıt iznini kontrol edin ve yeniden denemeden önce ses çalın.",
                contextLimit: "Toplantı yerel bağlamı aşıyor veya model 32.768’den az belirteç destekliyor. Döküm sessizce kesilmedi.",
                localModel: "Yerel olarak yüklü bir GGUF Ollama modeli seçin. Bulut modelleri reddedilir. Ollama’yı OLLAMA_NO_CLOUD=1 ile başlatın.",
                speechPermission: "Konuşma Tanıma", speechExplanation: "Toplantıları yalnızca bu Mac’te, isteğiniz üzerine yazıya döker.")
        case .ru:
            return MeetingStrings(
                title: "Заметки встреч", open: "Открыть встречи", record: "Записать встречу",
                transcribe: "Расшифровать офлайн", ask: "Спросить локальный ИИ", question: "Вопрос об этой встрече",
                model: "Модель Ollama", language: "Язык речи",
                consent: "Я уведомил участников и получил необходимое согласие.",
                description: "Записывает звук Mac и микрофон отдельно, не меняя выход. Захватываются все приложения. Локальная расшифровка после записи; удалённые голоса смешаны и не определяются автоматически. Используйте наушники против эха.",
                busy: "Обработка…", selfVoice: "Вы", remoteVoice: "Удалённые участники",
                export: "Экспорт расшифровки", delete: "Удалить встречу и аудио", reveal: "Показать локальные файлы",
                unsupported: "Для записи требуется macOS 14.4 или новее.",
                offline: "Разрешите распознавание речи и установите локальную речевую модель языка в macOS. Облачный резерв не используется.",
                failureFormat: "Ошибка операции: %@",
                interrupted: "Запись прервана. Существующее аудио сохранено; проверьте пропущенные фрагменты.",
                noSystemSound: "Системный звук не записан. Проверьте разрешение на запись системного аудио и включите звук перед повтором.",
                contextLimit: "Встреча превышает локальный контекст или модель поддерживает менее 32 768 токенов. Расшифровка не была незаметно обрезана.",
                localModel: "Выберите локально установленную GGUF-модель Ollama. Облачные модели запрещены. Запустите Ollama с OLLAMA_NO_CLOUD=1.",
                speechPermission: "Распознавание речи", speechExplanation: "Расшифровывает встречи только на этом Mac по вашему запросу.")
        case .uk:
            return MeetingStrings(
                title: "Нотатки зустрічей", open: "Відкрити зустрічі", record: "Записати зустріч",
                transcribe: "Розшифрувати офлайн", ask: "Запитати локальний ШІ", question: "Запитання про цю зустріч",
                model: "Модель Ollama", language: "Мова розмови",
                consent: "Я повідомив учасників і отримав необхідну згоду.",
                description: "Записує звук Mac і мікрофон окремо, не змінюючи вихід. Захоплює всі програми. Локальна розшифровка після запису; віддалені голоси змішані, без автоматичного визначення. Використовуйте навушники проти луни.",
                busy: "Обробка…", selfVoice: "Ви", remoteVoice: "Віддалені учасники",
                export: "Експорт розшифровки", delete: "Видалити зустріч і аудіо", reveal: "Показати локальні файли",
                unsupported: "Запис потребує macOS 14.4 або новішої.",
                offline: "Дозвольте розпізнавання мовлення та встановіть локальну мовну модель у macOS. Хмарний резерв не використовується.",
                failureFormat: "Помилка операції: %@",
                interrupted: "Запис перервано. Наявне аудіо збережено; перевірте пропущені фрагменти.",
                noSystemSound: "Системний звук не записано. Перевірте дозвіл на запис системного аудіо та ввімкніть звук перед повтором.",
                contextLimit: "Зустріч перевищує локальний контекст або модель підтримує менш ніж 32 768 токенів. Розшифровку не було непомітно обрізано.",
                localModel: "Виберіть локально встановлену GGUF-модель Ollama. Хмарні моделі відхиляються. Запустіть Ollama з OLLAMA_NO_CLOUD=1.",
                speechPermission: "Розпізнавання мовлення", speechExplanation: "Розшифровує зустрічі лише на цьому Mac на ваш запит.")
        case .sk:
            return MeetingStrings(
                title: "Poznámky zo stretnutí", open: "Otvoriť stretnutia", record: "Nahrať stretnutie",
                transcribe: "Prepísať offline", ask: "Spýtať sa lokálnej AI", question: "Otázka k stretnutiu",
                model: "Model Ollama", language: "Hovorený jazyk",
                consent: "Informoval som účastníkov a získal požadovaný súhlas.",
                description: "Nahráva zvuk Macu a mikrofón oddelene bez zmeny výstupu. Zachytáva všetky aplikácie. Lokálny prepis po nahrávaní; vzdialené hlasy sú zmiešané bez automatického rozlíšenia. Použite slúchadlá proti ozvene.",
                busy: "Spracúva sa…", selfVoice: "Vy", remoteVoice: "Vzdialení účastníci",
                export: "Exportovať prepis", delete: "Vymazať stretnutie a zvuk", reveal: "Zobraziť lokálne súbory",
                unsupported: "Nahrávanie vyžaduje macOS 14.4 alebo novší.",
                offline: "Povoľte rozpoznávanie reči a nainštalujte lokálny hlasový model jazyka v macOS. Bez náhrady v cloude.",
                failureFormat: "Operácia zlyhala: %@",
                interrupted: "Nahrávanie prerušené. Existujúci zvuk bol zachovaný; skontrolujte chýbajúce pasáže.",
                noSystemSound: "Systémový zvuk nebol zachytený. Skontrolujte povolenie nahrávania systémového zvuku a pred opakovaním prehrajte zvuk.",
                contextLimit: "Stretnutie presahuje lokálny kontext alebo model podporuje menej než 32 768 tokenov. Prepis nebol potichu skrátený.",
                localModel: "Vyberte lokálne nainštalovaný GGUF model Ollama. Cloudové modely sú odmietnuté. Spustite Ollama s OLLAMA_NO_CLOUD=1.",
                speechPermission: "Rozpoznávanie reči", speechExplanation: "Prepisuje stretnutia iba na tomto Macu, na vašu žiadosť.")
        case .ja:
            return MeetingStrings(
                title: "会議メモ", open: "会議を開く", record: "会議を録音",
                transcribe: "オフラインで文字起こし", ask: "ローカルAIに質問", question: "この会議について質問",
                model: "Ollamaモデル", language: "会話の言語",
                consent: "参加者に通知し、必要な同意を得ました。",
                description: "出力を変えずにMacの音とマイクを別々に録音します。すべてのアプリの音を収録。録音後にローカルで文字起こしします。相手の声は混合され、自動識別されません。エコー防止にヘッドホンを使用してください。",
                busy: "処理中…", selfVoice: "あなた", remoteVoice: "リモート参加者",
                export: "文字起こしを書き出す", delete: "会議と音声を削除", reveal: "ローカルファイルを表示",
                unsupported: "録音にはmacOS 14.4以降が必要です。",
                offline: "音声認識を許可し、macOSに選択した言語のローカル音声モデルをインストールしてください。クラウドへの切り替えは行いません。",
                failureFormat: "操作に失敗しました：%@",
                interrupted: "録音が中断されました。既存の音声は保存されています。欠落箇所を確認してください。",
                noSystemSound: "システム音を収録できませんでした。システム音声録音の許可を確認し、音を再生してから再試行してください。",
                contextLimit: "会議がローカルのコンテキスト上限を超えるか、モデルが32,768トークン未満にしか対応していません。文字起こしの無通知切り捨ては行いません。",
                localModel: "インストール済みのローカルGGUF Ollamaモデルを選択してください。クラウドモデルは拒否されます。OLLAMA_NO_CLOUD=1でOllamaを起動してください。",
                speechPermission: "音声認識", speechExplanation: "要求したときに、このMac上だけで会議を文字起こしします。")
        case .ko:
            return MeetingStrings(
                title: "회의 메모", open: "회의 열기", record: "회의 녹음",
                transcribe: "오프라인으로 전사", ask: "로컬 AI에 질문", question: "이 회의에 대한 질문",
                model: "Ollama 모델", language: "대화 언어",
                consent: "참가자에게 알리고 필요한 동의를 받았습니다.",
                description: "출력을 변경하지 않고 Mac 소리와 마이크를 따로 녹음합니다. 모든 앱을 캡처합니다. 녹음 후 로컬로 전사하며 원격 음성은 섞여 있어 자동 식별되지 않습니다. 에코 방지를 위해 헤드폰을 사용하세요.",
                busy: "처리 중…", selfVoice: "나", remoteVoice: "원격 참가자",
                export: "전사 내보내기", delete: "회의 및 오디오 삭제", reveal: "로컬 파일 표시",
                unsupported: "녹음에는 macOS 14.4 이상이 필요합니다.",
                offline: "음성 인식을 허용하고 macOS에 선택한 언어의 로컬 음성 모델을 설치하세요. 클라우드 대체 기능은 사용하지 않습니다.",
                failureFormat: "작업 실패: %@",
                interrupted: "녹음이 중단되었습니다. 기존 오디오는 보존되었습니다. 누락된 구간을 확인하세요.",
                noSystemSound: "시스템 소리가 캡처되지 않았습니다. 시스템 오디오 녹음 권한을 확인하고 소리를 재생한 뒤 다시 시도하세요.",
                contextLimit: "회의가 로컬 컨텍스트 한도를 초과하거나 모델이 32,768개 미만의 토큰을 지원합니다. 전사를 몰래 잘라내지 않았습니다.",
                localModel: "로컬에 설치된 GGUF Ollama 모델을 선택하세요. 클라우드 모델은 거부됩니다. OLLAMA_NO_CLOUD=1로 Ollama를 시작하세요.",
                speechPermission: "음성 인식", speechExplanation: "요청할 때 이 Mac에서만 회의를 전사합니다.")
        case .zhHans:
            return MeetingStrings(
                title: "会议笔记", open: "打开会议", record: "录制会议",
                transcribe: "离线转写", ask: "询问本地 AI", question: "关于本次会议的问题",
                model: "Ollama 模型", language: "口语语言",
                consent: "我已通知参与者并取得必要的同意。",
                description: "分别录制 Mac 声音和麦克风，不改变输出设备。捕获所有应用。录制后在本地转写；远端声音混合在一起，不会自动识别。请使用耳机避免回声。",
                busy: "处理中…", selfVoice: "你", remoteVoice: "远端参与者",
                export: "导出转写", delete: "删除会议和音频", reveal: "显示本地文件",
                unsupported: "录制需要 macOS 14.4 或更新版本。",
                offline: "请允许语音识别，并在 macOS 中安装所选语言的本地语音模型。不使用云端后备服务。",
                failureFormat: "操作失败：%@",
                interrupted: "录制已中断。现有音频已保留，请检查缺失片段。",
                noSystemSound: "未捕获系统声音。请检查系统音频录制权限，播放声音后重试。",
                contextLimit: "会议超出本地上下文预算，或模型支持少于 32,768 个令牌。转写没有被静默截断。",
                localModel: "请选择本地安装的 GGUF Ollama 模型。拒绝云端模型。请使用 OLLAMA_NO_CLOUD=1 启动 Ollama。",
                speechPermission: "语音识别", speechExplanation: "仅在你请求时，在此 Mac 上转写会议。")
        case .zhTW:
            return MeetingStrings(
                title: "會議筆記", open: "開啟會議", record: "錄製會議",
                transcribe: "離線轉寫", ask: "詢問本機 AI", question: "關於本次會議的問題",
                model: "Ollama 模型", language: "口語語言",
                consent: "我已通知參與者並取得必要的同意。",
                description: "分別錄製 Mac 聲音和麥克風，不改變輸出裝置。擷取所有 App。錄製後在本機轉寫；遠端聲音混合在一起，不會自動識別。請使用耳機避免回音。",
                busy: "處理中…", selfVoice: "您", remoteVoice: "遠端參與者",
                export: "匯出轉寫", delete: "刪除會議和音訊", reveal: "顯示本機檔案",
                unsupported: "錄製需要 macOS 14.4 或更新版本。",
                offline: "請允許語音辨識，並在 macOS 中安裝所選語言的本機語音模型。不使用雲端備援。",
                failureFormat: "操作失敗：%@",
                interrupted: "錄製已中斷。現有音訊已保留，請檢查遺漏片段。",
                noSystemSound: "未擷取系統聲音。請檢查系統音訊錄製權限，播放聲音後重試。",
                contextLimit: "會議超出本機上下文預算，或模型支援少於 32,768 個 Token。轉寫未被無聲截斷。",
                localModel: "請選擇本機安裝的 GGUF Ollama 模型。拒絕雲端模型。請使用 OLLAMA_NO_CLOUD=1 啟動 Ollama。",
                speechPermission: "語音辨識", speechExplanation: "僅在您要求時，在此 Mac 上轉寫會議。")
        case .zhHK:
            return MeetingStrings(
                title: "會議筆記", open: "開啟會議", record: "錄製會議",
                transcribe: "離線轉寫", ask: "詢問本機 AI", question: "關於這次會議的問題",
                model: "Ollama 模型", language: "口語語言",
                consent: "我已通知參與者並取得所需同意。",
                description: "分別錄製 Mac 聲音和咪高峰，不改變輸出裝置。擷取所有 App。錄製後在本機轉寫；遠端聲音混合在一起，不會自動識別。請使用耳機避免回音。",
                busy: "處理中…", selfVoice: "你", remoteVoice: "遠端參與者",
                export: "匯出轉寫", delete: "刪除會議及音訊", reveal: "顯示本機檔案",
                unsupported: "錄製需要 macOS 14.4 或更新版本。",
                offline: "請允許語音辨識，並在 macOS 安裝所選語言的本機語音模型。不使用雲端後備服務。",
                failureFormat: "操作失敗：%@",
                interrupted: "錄製已中斷。現有音訊已保留，請檢查遺漏片段。",
                noSystemSound: "未擷取系統聲音。請檢查系統音訊錄製權限，播放聲音後重試。",
                contextLimit: "會議超出本機上下文預算，或模型支援少於 32,768 個 Token。轉寫未被靜默截斷。",
                localModel: "請選擇本機安裝的 GGUF Ollama 模型。雲端模型會被拒絕。請使用 OLLAMA_NO_CLOUD=1 啟動 Ollama。",
                speechPermission: "語音辨識", speechExplanation: "只在你要求時，在這部 Mac 上轉寫會議。")
        }
    }
}
