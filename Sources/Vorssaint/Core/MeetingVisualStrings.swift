// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import Foundation

struct MeetingVisualStrings {
    let enable, explanation, window, refresh, border, purple, blue, green, automatic: String
    let waiting, suggestionFormat, confirm, unavailable, permission: String
    let showAllWindows, windowFilterHint, noMeetingWindows: String
    let applyAllFormat: String
}

extension FeatureStrings {
    static func meetingVisuals(_ language: AppLanguage) -> MeetingVisualStrings {
        switch language {
        case .enUS:
            return MeetingVisualStrings(
                enable: "Suggest speakers from a meeting window (beta)",
                explanation: "During recording, reads names inside a highlighted speaker tile in the selected window, locally. Auto (default) checks purple, blue and green borders; choose a color only to override it. Images are never saved or sent to AI. Suggestions require confirmation; this is not voice diarization.",
                window: "Meeting window", refresh: "Refresh windows", border: "Speaking border",
                purple: "Purple", blue: "Blue", green: "Green", automatic: "Auto",
                waiting: "No unambiguous highlighted name detected.",
                suggestionFormat: "Possible speaker: %@", confirm: "Confirm speaker",
                unavailable: "Visual suggestions stopped. Keep the selected meeting window open and visible, with names and speaking borders shown. Audio recording continues.",
                permission: "Allow Screen Recording in macOS to list window titles or use visual suggestions, then refresh windows. If macOS asks, quit and reopen the app. Recording without selecting a window does not need it.",
                showAllWindows: "Show all windows",
                windowFilterHint: "Prefiltered for meeting apps and recognizable browser titles. This only filters the list, not recorded audio.",
                noMeetingWindows: "No likely meeting window found. Show all windows or refresh after opening the meeting.",
                applyAllFormat: "Apply all %ld speaker suggestions")
        case .fr:
            return MeetingVisualStrings(
                enable: "Suggérer les interlocuteurs depuis une fenêtre de réunion (bêta)",
                explanation: "Pendant l’enregistrement, lit localement le nom dans la vignette surlignée de la fenêtre choisie. Auto (par défaut) détecte les contours violets, bleus et verts ; choisissez une couleur pour forcer ce réglage. Aucune image conservée ou envoyée à l’IA. Suggestions à confirmer ; ce n’est pas une diarisation vocale.",
                window: "Fenêtre de réunion", refresh: "Actualiser les fenêtres", border: "Contour de parole",
                purple: "Violet", blue: "Bleu", green: "Vert", automatic: "Auto",
                waiting: "Aucun nom surligné détecté sans ambiguïté.",
                suggestionFormat: "Interlocuteur possible : %@", confirm: "Confirmer l’interlocuteur",
                unavailable: "Suggestions visuelles arrêtées. Gardez la fenêtre choisie ouverte et visible, avec les noms et contours de parole affichés. L’enregistrement audio continue.",
                permission: "Autorisez Enregistrement de l’écran dans macOS pour lister les titres des fenêtres ou utiliser les suggestions visuelles, puis actualisez. Si macOS le demande, quittez et rouvrez l’app. Enregistrer sans sélectionner de fenêtre n’en a pas besoin.",
                showAllWindows: "Afficher toutes les fenêtres",
                windowFilterHint: "Liste préfiltrée par application de réunion et titre reconnaissable dans le navigateur. Ce filtre ne limite pas l’audio enregistré.",
                noMeetingWindows: "Aucune fenêtre de réunion probable trouvée. Affichez toutes les fenêtres ou actualisez après avoir ouvert la réunion.",
                applyAllFormat: "Appliquer les %ld suggestions d’interlocuteur")
        case .ptBR:
            return MeetingVisualStrings(
                enable: "Sugerir interlocutores pela janela da reunião (beta)",
                explanation: "Durante a gravação, lê localmente o nome no quadro destacado da janela escolhida. Automático (padrão) verifica bordas roxas, azuis e verdes; escolha uma cor apenas para substituir esse modo. Imagens não são salvas nem enviadas à IA. Confirme as sugestões; não é diarização de voz.",
                window: "Janela da reunião", refresh: "Atualizar janelas", border: "Borda de fala",
                purple: "Roxo", blue: "Azul", green: "Verde", automatic: "Automático",
                waiting: "Nenhum nome destacado sem ambiguidade.",
                suggestionFormat: "Possível interlocutor: %@", confirm: "Confirmar interlocutor",
                unavailable: "Sugestões visuais interrompidas. Mantenha a janela escolhida aberta e visível, com nomes e bordas de fala. A gravação de áudio continua.",
                permission: "Permita Gravação de Tela no macOS para listar títulos de janelas ou usar sugestões visuais e atualize as janelas. Se o macOS solicitar, encerre e reabra o app. Gravar sem selecionar uma janela não exige essa permissão.",
                showAllWindows: "Mostrar todas as janelas",
                windowFilterHint: "Lista filtrada por apps de reunião e títulos reconhecíveis no navegador. Isso não limita o áudio gravado.",
                noMeetingWindows: "Nenhuma provável janela de reunião encontrada. Mostre todas as janelas ou atualize após abrir a reunião.",
                applyAllFormat: "Aplicar as %ld sugestões de participante")
        case .es:
            return MeetingVisualStrings(
                enable: "Sugerir interlocutores desde la ventana de reunión (beta)",
                explanation: "Durante la grabación, lee localmente el nombre del recuadro resaltado de la ventana elegida. Automático (predeterminado) comprueba bordes morados, azules y verdes; elige un color solo para anular ese modo. No guarda imágenes ni las envía a la IA. Confirma las sugerencias; no es diarización de voz.",
                window: "Ventana de reunión", refresh: "Actualizar ventanas", border: "Borde de voz",
                purple: "Morado", blue: "Azul", green: "Verde", automatic: "Automático",
                waiting: "No se detectó un nombre resaltado sin ambigüedad.",
                suggestionFormat: "Posible interlocutor: %@", confirm: "Confirmar interlocutor",
                unavailable: "Sugerencias visuales detenidas. Mantén la ventana abierta y visible, con nombres y bordes de voz. La grabación de audio continúa.",
                permission: "Permite Grabación de pantalla en macOS para listar títulos de ventanas o usar sugerencias visuales y actualiza las ventanas. Si macOS lo solicita, cierra y vuelve a abrir la app. Grabar sin seleccionar una ventana no requiere ese permiso.",
                showAllWindows: "Mostrar todas las ventanas",
                windowFilterHint: "Lista filtrada por aplicaciones de reunión y títulos reconocibles del navegador. No limita el audio grabado.",
                noMeetingWindows: "No se encontró una ventana de reunión probable. Muestra todas las ventanas o actualiza después de abrir la reunión.",
                applyAllFormat: "Aplicar las %ld sugerencias de interlocutor")
        case .de:
            return MeetingVisualStrings(
                enable: "Sprecher aus dem Besprechungsfenster vorschlagen (Beta)",
                explanation: "Liest während der Aufnahme Namen in hervorgehobenen Kacheln des gewählten Fensters lokal. Automatisch (Standard) prüft violette, blaue und grüne Rahmen; wählen Sie eine Farbe nur zum Überschreiben dieses Modus. Bilder werden weder gespeichert noch an KI gesendet. Vorschläge müssen bestätigt werden; keine automatische Unterscheidung der Stimmen.",
                window: "Besprechungsfenster", refresh: "Fenster aktualisieren", border: "Sprechrahmen",
                purple: "Violett", blue: "Blau", green: "Grün", automatic: "Automatisch",
                waiting: "Kein eindeutig hervorgehobener Name erkannt.",
                suggestionFormat: "Möglicher Sprecher: %@", confirm: "Sprecher bestätigen",
                unavailable: "Visuelle Vorschläge gestoppt. Lassen Sie das Fenster mit Namen und Sprechrahmen geöffnet und sichtbar. Die Audioaufnahme läuft weiter.",
                permission: "Erlauben Sie Bildschirmaufnahme in macOS, um Fenstertitel aufzulisten oder visuelle Vorschläge zu nutzen, und aktualisieren Sie die Fenster. Falls macOS dazu auffordert, beenden und öffnen Sie die App erneut. Eine Aufnahme ohne Fensterauswahl benötigt dies nicht.",
                showAllWindows: "Alle Fenster anzeigen",
                windowFilterHint: "Nach Besprechungs-Apps und erkennbaren Browsertiteln vorgefiltert. Dies filtert nur die Liste, nicht die Audioaufnahme.",
                noMeetingWindows: "Kein wahrscheinliches Besprechungsfenster gefunden. Zeigen Sie alle Fenster an oder aktualisieren Sie nach dem Öffnen der Besprechung.",
                applyAllFormat: "Alle %ld Sprechervorschläge übernehmen")
        case .it:
            return MeetingVisualStrings(
                enable: "Suggerisci interlocutori dalla finestra riunione (beta)",
                explanation: "Durante la registrazione legge localmente il nome nel riquadro evidenziato della finestra scelta. Automatico (predefinito) controlla i bordi viola, blu e verdi; scegli un colore solo per sostituire questa modalità. Le immagini non sono salvate né inviate all’IA. Conferma i suggerimenti; non è diarizzazione vocale.",
                window: "Finestra riunione", refresh: "Aggiorna finestre", border: "Bordo di parola",
                purple: "Viola", blue: "Blu", green: "Verde", automatic: "Automatico",
                waiting: "Nessun nome evidenziato rilevato senza ambiguità.",
                suggestionFormat: "Possibile interlocutore: %@", confirm: "Conferma interlocutore",
                unavailable: "Suggerimenti visivi interrotti. Tieni la finestra aperta e visibile, con nomi e bordi di parola. La registrazione audio continua.",
                permission: "Consenti Registrazione schermo in macOS per elencare i titoli delle finestre o usare i suggerimenti visivi, poi aggiorna le finestre. Se macOS lo richiede, chiudi e riapri l’app. Registrare senza selezionare una finestra non richiede questo permesso.",
                showAllWindows: "Mostra tutte le finestre",
                windowFilterHint: "Elenco filtrato per app di riunione e titoli riconoscibili del browser. Non limita l’audio registrato.",
                noMeetingWindows: "Nessuna probabile finestra di riunione trovata. Mostra tutte le finestre o aggiorna dopo aver aperto la riunione.",
                applyAllFormat: "Applica tutti i %ld suggerimenti di interlocutore")
        case .tr:
            return MeetingVisualStrings(
                enable: "Toplantı penceresinden konuşmacı öner (beta)",
                explanation: "Kayıt sırasında seçilen penceredeki vurgulu kutunun adını yerel olarak okur. Otomatik (varsayılan), mor, mavi ve yeşil kenarlıkları denetler; yalnızca bu modu geçersiz kılmak için bir renk seçin. Görüntüler kaydedilmez veya yapay zekâya gönderilmez. Önerileri onaylayın; ses ayrıştırması değildir.",
                window: "Toplantı penceresi", refresh: "Pencereleri yenile", border: "Konuşma kenarlığı",
                purple: "Mor", blue: "Mavi", green: "Yeşil", automatic: "Otomatik",
                waiting: "Kesin olarak vurgulanmış bir ad algılanmadı.",
                suggestionFormat: "Olası konuşmacı: %@", confirm: "Konuşmacıyı onayla",
                unavailable: "Görsel öneriler durdu. Seçilen pencereyi adlar ve konuşma kenarlıklarıyla açık ve görünür tutun. Ses kaydı devam ediyor.",
                permission: "Pencere başlıklarını listelemek veya görsel önerileri kullanmak için macOS Ekran Kaydı iznini verip pencereleri yenileyin. macOS isterse uygulamadan çıkıp yeniden açın. Pencere seçmeden kayıt yapmak bu izni gerektirmez.",
                showAllWindows: "Tüm pencereleri göster",
                windowFilterHint: "Toplantı uygulamaları ve tanınabilir tarayıcı başlıkları önceden filtrelenir. Bu yalnızca listeyi filtreler, kaydedilen sesi değil.",
                noMeetingWindows: "Olası toplantı penceresi bulunamadı. Tüm pencereleri gösterin veya toplantıyı açtıktan sonra yenileyin.",
                applyAllFormat: "%ld konuşmacı önerisinin tümünü uygula")
        case .ja:
            return MeetingVisualStrings(
                enable: "会議ウインドウから話者を提案（ベータ）",
                explanation: "録音中、選択したウインドウで強調表示された枠内の名前をローカルで読み取ります。自動（既定）では紫・青・緑の枠を確認します。手動で指定する場合のみ色を選んでください。画像は保存せず、AIにも送りません。提案は確認が必要です。音声による話者分離ではありません。",
                window: "会議ウインドウ", refresh: "ウインドウを更新", border: "発言中の枠",
                purple: "紫", blue: "青", green: "緑", automatic: "自動",
                waiting: "明確に強調された名前がありません。",
                suggestionFormat: "話者候補：%@", confirm: "話者を確認",
                unavailable: "視覚的な提案を停止しました。名前と発言枠が表示された会議ウインドウを開いたままにしてください。録音は続行します。",
                permission: "ウインドウのタイトル一覧や視覚的な提案には、macOSの画面収録を許可し、ウインドウを更新してください。macOSに求められた場合はアプリを終了して開き直してください。ウインドウを選択せずに録音する場合は不要です。",
                showAllWindows: "すべてのウインドウを表示",
                windowFilterHint: "会議アプリと判別できるブラウザのタイトルで一覧を絞り込みます。録音対象の音声は変わりません。",
                noMeetingWindows: "会議と思われるウインドウがありません。すべて表示するか、会議を開いてから更新してください。",
                applyAllFormat: "話者の候補をすべて適用（%ld 件）")
        case .zhHans:
            return MeetingVisualStrings(
                enable: "从会议窗口建议发言人（测试版）",
                explanation: "录音期间，在本机读取所选窗口高亮边框内的姓名。自动（默认）会检查紫色、蓝色和绿色边框；仅在需要手动覆盖时选择颜色。图片不会保存或发送给 AI。建议需要确认；这不是声纹说话人分离。",
                window: "会议窗口", refresh: "刷新窗口", border: "发言边框",
                purple: "紫色", blue: "蓝色", green: "绿色", automatic: "自动",
                waiting: "未检测到明确高亮的姓名。",
                suggestionFormat: "可能的发言人：%@", confirm: "确认发言人",
                unavailable: "视觉建议已停止。请保持所选窗口打开并可见，显示姓名和发言边框。音频录制继续进行。",
                permission: "请在 macOS 中允许屏幕录制，以列出窗口标题或使用视觉建议，然后刷新窗口。如果 macOS 提示，请退出并重新打开应用。不选择窗口的录音不需要此权限。",
                showAllWindows: "显示所有窗口",
                windowFilterHint: "按会议应用和可识别的浏览器标题筛选列表。此筛选不限制录制的音频。",
                noMeetingWindows: "未找到可能的会议窗口。请显示所有窗口，或打开会议后刷新。",
                applyAllFormat: "应用全部 %ld 条发言人建议")
        case .zhTW:
            return MeetingVisualStrings(
                enable: "從會議視窗建議發言者（測試版）",
                explanation: "錄音期間，在本機讀取所選視窗高亮外框內的姓名。自動（預設）會檢查紫色、藍色和綠色外框；僅在需要手動覆寫時選擇顏色。圖片不會儲存或傳給 AI。建議需要確認；這不是聲紋說話者分離。",
                window: "會議視窗", refresh: "重新整理視窗", border: "發言外框",
                purple: "紫色", blue: "藍色", green: "綠色", automatic: "自動",
                waiting: "未偵測到明確高亮的姓名。",
                suggestionFormat: "可能的發言者：%@", confirm: "確認發言者",
                unavailable: "視覺建議已停止。請保持所選視窗開啟且可見，顯示姓名和發言外框。音訊錄製會繼續。",
                permission: "請在 macOS 允許螢幕錄製，以列出視窗標題或使用視覺建議，然後重新整理視窗。如果 macOS 提示，請結束並重新開啟應用程式。不選擇視窗的錄音不需要此權限。",
                showAllWindows: "顯示所有視窗",
                windowFilterHint: "依會議應用程式及可辨識的瀏覽器標題篩選清單。此篩選不限制錄製的音訊。",
                noMeetingWindows: "找不到可能的會議視窗。請顯示所有視窗，或開啟會議後重新整理。",
                applyAllFormat: "套用全部 %ld 項發言者建議")
        case .zhHK:
            return MeetingVisualStrings(
                enable: "從會議視窗建議發言者（測試版）",
                explanation: "錄音期間，在本機讀取所選視窗高亮外框內的姓名。自動（預設）會檢查紫色、藍色和綠色外框；僅在需要手動覆寫時選擇顏色。圖片不會儲存或傳給 AI。建議需要確認；這不是聲紋說話者分離。",
                window: "會議視窗", refresh: "重新整理視窗", border: "發言外框",
                purple: "紫色", blue: "藍色", green: "綠色", automatic: "自動",
                waiting: "未偵測到明確高亮的姓名。",
                suggestionFormat: "可能的發言者：%@", confirm: "確認發言者",
                unavailable: "視覺建議已停止。請保持所選視窗開啟且可見，顯示姓名和發言外框。音訊錄製會繼續。",
                permission: "請在 macOS 允許螢幕錄製，以列出視窗標題或使用視覺建議，然後重新整理視窗。如果 macOS 提示，請結束並重新開啟應用程式。不選擇視窗的錄音不需要此權限。",
                showAllWindows: "顯示所有視窗",
                windowFilterHint: "依會議應用程式及可辨識的瀏覽器標題篩選清單。此篩選不限制錄製的音訊。",
                noMeetingWindows: "找不到可能的會議視窗。請顯示所有視窗，或開啟會議後重新整理。",
                applyAllFormat: "套用全部 %ld 項發言者建議")
        case .ko:
            return MeetingVisualStrings(
                enable: "회의 창에서 발언자 제안 (베타)",
                explanation: "녹음 중 선택한 창의 강조된 타일에서 이름을 로컬로 읽습니다. 자동(기본값)은 보라색, 파란색, 초록색 테두리를 확인합니다. 수동으로 지정할 때만 색상을 선택하세요. 이미지는 저장하거나 AI에 전송하지 않습니다. 제안을 확인해야 하며 음성 화자 분리는 아닙니다.",
                window: "회의 창", refresh: "창 새로 고침", border: "발언 테두리",
                purple: "보라색", blue: "파란색", green: "초록색", automatic: "자동",
                waiting: "명확하게 강조된 이름이 감지되지 않았습니다.",
                suggestionFormat: "발언자 후보: %@", confirm: "발언자 확인",
                unavailable: "시각적 제안이 중지되었습니다. 이름과 발언 테두리가 표시된 창을 열어 두세요. 오디오 녹음은 계속됩니다.",
                permission: "창 제목을 나열하거나 시각적 제안을 사용하려면 macOS 화면 기록을 허용한 후 창을 새로 고치세요. macOS에서 요청하면 앱을 종료하고 다시 여세요. 창을 선택하지 않고 녹음할 때는 이 권한이 필요하지 않습니다.",
                showAllWindows: "모든 창 표시",
                windowFilterHint: "회의 앱과 식별 가능한 브라우저 제목으로 목록을 필터링합니다. 녹음되는 오디오는 제한하지 않습니다.",
                noMeetingWindows: "회의로 추정되는 창이 없습니다. 모든 창을 표시하거나 회의를 연 후 새로 고치세요.",
                applyAllFormat: "화자 제안 %ld개 모두 적용")
        case .ru:
            return MeetingVisualStrings(
                enable: "Предлагать участников по окну встречи (бета)",
                explanation: "Во время записи локально читает имя в выделенной рамке выбранного окна. Авто (по умолчанию) проверяет фиолетовые, синие и зелёные рамки; выбирайте цвет только для ручной замены этого режима. Изображения не сохраняются и не отправляются ИИ. Подтверждайте предложения; это не разделение голосов.",
                window: "Окно встречи", refresh: "Обновить окна", border: "Рамка говорящего",
                purple: "Фиолетовая", blue: "Синяя", green: "Зелёная", automatic: "Авто",
                waiting: "Однозначно выделенное имя не обнаружено.",
                suggestionFormat: "Возможный участник: %@", confirm: "Подтвердить участника",
                unavailable: "Визуальные предложения остановлены. Оставьте выбранное окно открытым и видимым, с именами и рамками говорящих. Запись звука продолжается.",
                permission: "Разрешите запись экрана в macOS для списка заголовков окон или визуальных предложений, затем обновите окна. Если macOS попросит, завершите и снова откройте приложение. Запись без выбора окна не требует этого разрешения.",
                showAllWindows: "Показать все окна",
                windowFilterHint: "Список отфильтрован по приложениям встреч и узнаваемым заголовкам браузера. Это не ограничивает записываемый звук.",
                noMeetingWindows: "Вероятное окно встречи не найдено. Покажите все окна или обновите список после открытия встречи.",
                applyAllFormat: "Применить все предложения говорящих (%ld)")
        case .uk:
            return MeetingVisualStrings(
                enable: "Пропонувати учасників із вікна зустрічі (бета)",
                explanation: "Під час запису локально читає ім’я у виділеній рамці вибраного вікна. Авто (типово) перевіряє фіолетові, сині й зелені рамки; вибирайте колір лише для ручної заміни цього режиму. Зображення не зберігаються й не надсилаються ШІ. Підтверджуйте пропозиції; це не розділення голосів.",
                window: "Вікно зустрічі", refresh: "Оновити вікна", border: "Рамка мовця",
                purple: "Фіолетова", blue: "Синя", green: "Зелена", automatic: "Авто",
                waiting: "Однозначно виділене ім’я не виявлено.",
                suggestionFormat: "Можливий учасник: %@", confirm: "Підтвердити учасника",
                unavailable: "Візуальні пропозиції зупинено. Залиште вибране вікно відкритим і видимим, з іменами та рамками мовців. Запис звуку триває.",
                permission: "Дозвольте запис екрана в macOS для списку заголовків вікон або візуальних пропозицій, потім оновіть вікна. Якщо macOS попросить, завершіть і знову відкрийте застосунок. Запис без вибору вікна не потребує цього дозволу.",
                showAllWindows: "Показати всі вікна",
                windowFilterHint: "Список відфільтровано за застосунками зустрічей і впізнаваними заголовками браузера. Це не обмежує записуваний звук.",
                noMeetingWindows: "Імовірне вікно зустрічі не знайдено. Покажіть усі вікна або оновіть список після відкриття зустрічі.",
                applyAllFormat: "Застосувати всі пропозиції мовців (%ld)")
        case .sk:
            return MeetingVisualStrings(
                enable: "Navrhovať účastníkov z okna schôdze (beta)",
                explanation: "Počas nahrávania lokálne číta meno vo zvýraznenej dlaždici vybraného okna. Automaticky (predvolené) kontroluje fialové, modré a zelené rámy; farbu vyberte len na manuálne prepísanie tohto režimu. Obrázky sa neukladajú ani neposielajú AI. Návrhy treba potvrdiť; nejde o rozlíšenie hlasov.",
                window: "Okno schôdze", refresh: "Obnoviť okná", border: "Rám hovoriaceho",
                purple: "Fialový", blue: "Modrý", green: "Zelený", automatic: "Automaticky",
                waiting: "Nenašlo sa jednoznačne zvýraznené meno.",
                suggestionFormat: "Možný účastník: %@", confirm: "Potvrdiť účastníka",
                unavailable: "Vizuálne návrhy sa zastavili. Nechajte vybrané okno otvorené a viditeľné, s menami a rámami hovoriacich. Nahrávanie zvuku pokračuje.",
                permission: "Povoľte nahrávanie obrazovky v macOS na zobrazenie názvov okien alebo vizuálne návrhy a obnovte okná. Ak to macOS vyžaduje, ukončite a znova otvorte aplikáciu. Nahrávanie bez výberu okna toto povolenie nepotrebuje.",
                showAllWindows: "Zobraziť všetky okná",
                windowFilterHint: "Zoznam je filtrovaný podľa aplikácií na schôdze a rozpoznateľných názvov v prehliadači. Filter neobmedzuje nahrávaný zvuk.",
                noMeetingWindows: "Nenašlo sa pravdepodobné okno schôdze. Zobrazte všetky okná alebo obnovte zoznam po otvorení schôdze.",
                applyAllFormat: "Použiť všetky návrhy rečníkov (%ld)")
        }
    }
}
