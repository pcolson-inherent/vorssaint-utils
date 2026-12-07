# Meeting notes (beta)

An opt-in native module for macOS 14.4 and later. Install **Meeting notes** in
Settings → Features, then open it from Utilities, Quick Tools settings, or Command
Bar. Nothing records automatically. Inform every participant and obtain whatever
consent your context requires. **Participants informed: start** explicitly
confirms that before recording, without a separate checkbox.

## Two-action workflow

Click **Participants informed: start**, then **Stop and transcribe** when the
meeting ends. The second action finalizes both audio tracks and saves the meeting
before automatically starting local transcription. A recording indicator and an
elapsed timer show that capture is active; preparation, saving and transcription
have distinct status messages. **Text is not generated live during the call.**
Recording settings are shown only while idle, so the active workflow keeps the
stop/cancel action and progress in focus. The transcript is the default view when
switching meetings; local chat becomes available once a nonempty transcript is
ready, rather than presenting an unusable AI form before transcription.

The title is optional: a selected window's actual title becomes the meeting name
at recording start. A manually entered nonblank title takes priority. Untitled
windows fall back to the generic meeting name, never the application label or a
synthetic window number. Later window-title changes do not rename a saved meeting.
Both the compact panel and full window offer an explicit window chooser without
enabling visual analysis. Only pressing the chooser or refresh enumerates windows
and, if necessary, requests Screen Recording permission. Opening either UI does not.
Choosing a window does **not** limit audio: all other apps and the microphone are
still recorded. **Recording options** starts collapsed and shows the
selected language and model in its summary. Those two choices are remembered for
future recordings and app launches. Consent, visual capture enablement and the
selected meeting window are not remembered; visual suggestions still require an
explicit selection for each recording. Saved meetings retain their own model
under **This meeting’s model**, separately from defaults for the next recording.
The main window remains manually resizable; opening the model catalogue does not
expand it to SwiftUI's measured content height or across multiple displays.

In the **Vorssaint menu bar → Utilities → Meeting notes**, a compact panel offers
the same consented start, elapsed time, stop-and-transcribe and cancellation
controls, plus the three most recent meetings and **Open meetings** for the full
library and settings. Model selection sits under collapsed recording options;
availability warnings remain visible without expanding them. It uses the remembered language and an explicitly selected,
installed model; unavailable models/engines are shown rather than silently
replaced. Opening the panel does not start capture or a download.
Optional visual suggestions and border color are available under recording
options in both interfaces. Selecting a window alone never starts screenshots or OCR. Recent-meeting selection is disabled while work is active.
The menu can dismiss normally when returning to the call; recording continues
and the existing red recording item remains available.

Sleep, lock, user-session changes, disabling the feature, quitting and capture
failures stop recording or cancel transcription and local chat, without
automatically starting recognition.
Interrupted/finalization-failed recordings do not chain into transcription.
When quitting, shutdown takes ownership of capture teardown and the final save;
previously suspended work cannot overwrite that snapshot or return the UI to idle.
Existing audio remains available; manually retry **Transcribe offline** after
checking the warning. No model is downloaded and no chat/AI request is sent by
starting or stopping a recording.

## Capture

The existing Core Audio process tap captures the Mac's output, excluding
Vorssaint itself. A separate microphone capture uses the input selected when the
recording starts. There is no virtual speaker, audio driver, administrator
installation, bot joining the call, or change to the default output.

This is independent of the conferencing app: Meet in a browser, Teams, Discord
and other apps reach the same audio path. **All other apps' sound is included**,
not just the meeting. Use headphones: loudspeaker audio reaching the microphone
can appear on both tracks; this module does not perform acoustic echo
cancellation. Bluetooth microphone capture can change headset playback quality.
The tap follows the default output, not a conferencing app's independently
selected output; app-specific routing and AirPlay need separate real-device
verification.

The menu bar has a red recording item with Open and **Stop and transcribe** actions,
even if the meeting window is closed. That action finalizes both sources before
starting local transcription. Disabling the feature,
quitting, sleep, locking the Mac, switching users or an audio-device disconnection
stops/cancels the relevant work;
existing audio is retained. The microphone is not silently switched mid-call.
No system sound produces a warning; macOS can supply silence when system audio
permission is denied, and silence alone cannot distinguish that from a quiet call.

## Offline transcription and speakers

Choose the spoken language and **Transcription model** in **Recording options**
before recording; the language is fixed for that recording.
**Stop and transcribe** uses that model. For a retained recording, open
**This meeting’s model** to change it, then **Transcribe offline** to start or
resume processing. The download button opens **Local transcription models**,
separately from Ollama chat:

| Model | Download | Quality guidance | Speed guidance | Runtime |
|---|---:|---|---|---|
| Apple Speech | Managed by macOS, not downloaded here | Not rated | Not rated | Built-in Speech framework |
| Whisper Tiny | 77.7 MB | Basic | Very fast | whisper.cpp |
| Whisper Base | 148 MB | Good | Fast | whisper.cpp |
| Whisper Small | 487.6 MB | High | Moderate | whisper.cpp |
| Whisper Large v3 Turbo Q5 | 574 MB | Very high | Fast | whisper.cpp |
| Whisper Large v3 (full, unquantized) | 3.10 GB | Very high | Slow | whisper.cpp |

Cards show five-segment **Quality** and **Speed** guides with text labels and
accessible descriptions. These are editorial, ordinal comparisons within this
catalogue, **not accuracy percentages or benchmarks of your Mac**. They follow
the [upstream Whisper model-family tradeoffs](https://github.com/openai/whisper#available-models-and-languages);
upstream speed measurements use English speech on an A100, not our Q5 model
on macOS. Language, audio quality, hardware, runtime and quantization can change
the actual ordering. Turbo is not automatically slower than Small because its
download is larger. Apple Speech stays explicitly unrated because its local
implementation and assets are managed by macOS, without a comparable benchmark.

Full Large v3 trades substantially more memory and decoding time for the complete
model rather than Turbo's optimized, quantized version. Both are in the same top
quality tier; this is not a measured improvement on French/English technical
vocabulary. Download and select it explicitly to compare on your recordings.
Adding it to the catalogue does not download 3.10 GB, change your default or
change the model of a saved meeting.

The selector under **Recording options** chooses the model for the next meeting.
Each saved meeting has its own selector and catalogue button under
**This meeting’s model**; managing a future recording does not overwrite an
existing transcript.

Whisper models are multilingual, including French. Click **Download** on a card;
progress, cancellation, downloaded state and deletion are available there.
Downloads come from the [Whisper model repository](https://huggingface.co/ggerganov/whisper.cpp)
on Hugging Face and its HTTPS CDN. Each file is pinned to an
immutable upstream revision, bounded to its expected size and checked with SHA-256
before installation and again before use. Audio is never included in these
requests. Corrupt or incomplete files fail explicitly; there is no cloud fallback.

Whisper also needs the local **whisper.cpp** engine. The catalogue's explicit
**Install engine with Homebrew** action uses Vorssaint's existing Homebrew manager,
with progress, cancellation and error details. Nothing is installed automatically.
Alternatively run `brew install whisper.cpp`, then **Refresh** in the catalogue.
The app detects `whisper-cli` only at `/opt/homebrew/bin` and `/usr/local/bin`.
It does not search `PATH` and does not check the binary's code signature.
If Homebrew is absent, its separate installer action opens the existing installer
flow in your terminal; return after installation and reopen the catalogue.
The engine and model files are separate downloads. Parakeet is not implemented.

For **Apple Speech**, macOS must support on-device recognition for the chosen
locale and have its local assets available. Authorize Speech Recognition when
asked; Whisper does not request that permission. Apple assets are managed by
macOS, not installed by this catalogue. Unsupported languages or missing assets
produce an error instead of sending audio to Apple's servers.

Audio is kept in separate CAF chunks of at most 45 seconds. Each chunk has a
host-clock offset; output sample-rate changes and gaps start a new chunk rather
than shifting subsequent speech. Successful chunks and their timestamps are saved
as transcription progresses; retry resumes from the remaining chunks.

The selected model is saved with each meeting and cannot silently change during
a partial resume. Changing it after progress asks to restart: the transcript,
speaker corrections and chat are removed, while audio and visual evidence stay.
Press **Transcribe offline** again to process the retained recording.

Phrase boundaries at chunk edges can cut words; this first version has no overlapping
decoding or cross-chunk text context. Whisper receives a temporary 16 kHz mono PCM16
conversion, not modified original audio, and the recording's selected language is
passed explicitly (for example, `fr-FR` becomes `-l fr`). Stereo is averaged to
mono; opposite-phase channels can cancel, so unusually quiet converted audio needs
channel-level diagnosis rather than decoder tuning.

The sound-presence check skips digital silence and isolated impulses: at least
10 milliseconds' worth of samples above amplitude 0.0001 must occur in one source
channel, accumulated across read buffers. It does not trim or rewrite recordings,
raise the existing amplitude threshold, or classify speech. Sustained background
noise can still pass; quiet speech and noise are not reliably separable by this
check. Whisper's `-sns` suppresses non-speech **tokens**, not silent audio or
hallucinated text: it is not voice-activity detection. Decoder defaults are left
unchanged; there is no phrase blacklist or measured recognition-quality gain.

**This is source separation, not speaker diarization.** Your microphone is labelled
You; the other track is Remote participants. Conferencing apps mix remote voices
before macOS receives them, so audio alone does not identify participant names or
separate overlapping remote speakers. You can enter a name above a
phrase and press Return to save that attribution. Automated remote-speaker
clustering, live transcription, meeting-platform identity integration and
audio playback in the transcript UI are not implemented.

## Optional names from the meeting window

Before recording, open the window chooser, grant macOS Screen Recording if
necessary and explicitly select the meeting window. Separately enable
**Suggest speakers from a meeting window** under recording options. Leave the
active-speaker border on **Auto** (the default), or explicitly override it with
purple, blue or green.
This needs no Teams/Meet/Discord account access, platform API, bot, Accessibility
grant or tenant administrator approval. Company recording policies and device
management can still prevent capture.

The window picker defaults to likely meeting windows: native Teams, Slack, Zoom,
Discord, Webex, FaceTime and Jitsi Meet, plus recognizable meeting titles or
service domains in supported browsers (including Google Meet). Classification is
local, using only the owning app identifier and window title already supplied by
macOS; no account or browser-tab access is requested. This is a convenience
heuristic, not proof of an active call. Native apps may also show chat or home
windows. Use **Show all windows** for an unrecognized app, browser or title, and
**Refresh windows** after opening the meeting. Filtering never selects a window
or starts capture, and toggling the filter preserves an explicitly selected
window. **It filters only the visual window list, not the recorded audio: all
other apps' sound remains included.**

Missing or blank window titles do not exclude an otherwise eligible window.
The picker then shows the application name and window number, such as
**Discord — #84**, retaining its window and process identifiers for capture.
Untitled browser windows remain available through **Show all windows**, without
guessing that they contain a meeting.

A full-screen meeting window works: it is listed and captured even while it is in
another Space (for example while the Vorssaint window is in front). A minimized
window cannot be read. Only the selected window is captured, at most once a second depending on OCR speed,
at a maximum of 1,280 pixels per side. Window identity includes the owning process.
Each capture and reading is limited to 3 seconds: a failed, slow or stuck frame is
skipped and capture retries the next second, so one bad frame never ends visual
suggestions for the rest of the meeting. If the window is closed, hidden or minimized,
captures keep failing; after five consecutive failures the meeting records an
explanation, and capture resumes if the window comes back. Audio recording is never
affected. Each saved observation records how many highlighted tiles were seen, which
distinguishes "no speaking border" from "border found but name unreadable". A browser tab must stay on the meeting:
the permission selects a window, not a particular tab. Keep participant names and
active-speaker borders visible. Switching the meeting gallery or changing the
border color/theme can prevent detection.

Local pixel analysis looks for a complete rectangular border. **Auto** is the
default and checks purple, blue and green independently; manual color overrides
remain available. Competing rectangles across colors suppress the suggestion;
unsupported colors are not guessed. Apple Vision reads a single confident name
in the unique border's bottom portion.
Multiple highlighted tiles, unreadable names, competing text, isolated frames,
capture delays or missing observations produce no suggestion. Acquisition uses
the same host clock as audio; OCR processing time is not treated as speech time.
After transcription, repeated consistent observations spanning a remote phrase
can display **Possible speaker**. Confirm it for that phrase or dismiss it, or press
**Apply all speaker suggestions** to confirm every current suggestion at once.
Transcription often splits one remote turn into sub-second fragments that are too
short to carry evidence alone. Adjacent unnamed remote phrases (gaps up to one
second) are then judged together as one turn, under the same rules: if the name
changes anywhere in the turn, or observations have a gap, no fragment gets a
suggestion. A named or dismissed phrase splits the turn.
Existing names and microphone segments are never overwritten.

**This is a fallible visual heuristic, not voice diarization or verified speaker
identity.** It does not recognize faces, learn voiceprints, propagate a name to
unobserved speech or reconstruct overlapping voices. Very short isolated turns and
turns containing speaker changes stay unattributed. Even a stable border can
represent a pinned tile or lag behind the audio: confirmation remains required.
Unconfirmed suggestions never enter exported transcripts or Ollama prompts.

Images are processed only in memory and are neither saved nor sent to Ollama.
Timestamped candidate names and visual errors are saved with the meeting; normal
recording shutdown flushes them. An abrupt crash can lose approximately the last
20 observations. Starting audio-only does not itself enumerate or capture windows or request
screen permission. Explicitly opening the window chooser can request permission
to read window metadata even with visual suggestions disabled. The optional switch and selected window are
not retained as preferences or silently enabled for another recording.

## Local summary

Once a transcript is complete, the **Summary** tab offers **Summarize locally**.
Nothing is summarized automatically and nothing runs until you press the button.
Choose the model in that tab (the choice is remembered):

- **Apple Intelligence (built in)**, the default: Apple's on-device foundation
  model, part of macOS 26 and later on Apple Intelligence–capable Macs. Nothing to
  install or download, no server. Apple Intelligence must be enabled in System
  Settings and support the meeting's language (French and English do). Otherwise
  the tab explains why and the button stays disabled. The `FoundationModels`
  framework is weak-linked: the app still runs on macOS 14–15, where only Ollama
  works. The model may decline some content (safety guardrails); the error then
  suggests Ollama.
- **Ollama (advanced)**: a model you run yourself, with the same loopback-only
  client, requirements and refusal of cloud models as **Ask about a transcript**
  below. Useful for a larger model or context.

The result is Markdown minutes written in the meeting's spoken language:
summary, key points, decisions, action items (owner, task, deadline) and open
questions, with timestamps. The model is instructed to write "not stated" rather
than invent owners or deadlines; output is still not guaranteed correct, and the
small built-in model is less precise than larger Ollama models.

Transcripts are split on line boundaries into sections (6 KB for the built-in
model, whose context is 4,096 tokens; 16 KB for Ollama). A meeting that fits one
section is summarized directly; otherwise each section is condensed into
timestamped notes and the notes are merged. If a request overflows the model's
context, sections are halved and the round retried. Every round must shrink the
material, within a bounded number of rounds; otherwise it fails explicitly
rather than truncating. No section is silently dropped. Progress shows each section.

The summary is saved in `meeting.json` with the model name, creation time and a
SHA-256 digest of the transcript it came from. Renaming a speaker afterwards
shows a notice suggesting regeneration; restarting transcription removes the
summary. **Export transcript** writes the summary first, then the transcript.

## Ask about a transcript

Install Ollama and a local GGUF chat model with at least a 32,768-token native
context. Run Ollama with `OLLAMA_NO_CLOUD=1`, and enter the installed model name
in the meeting's local-chat tab. The module neither installs Ollama nor downloads chat
models. The chat client contacts only `http://127.0.0.1:11434`, disables proxy routing and
redirects, and checks `/api/show` for a local model and sufficient context before
sending transcript content. Cloud models, including remote aliases, are refused.
You must trust the local Ollama server and its configuration. The app cannot
see whether that server was started with `OLLAMA_NO_CLOUD=1`; a local server
that later forwards a local-looking model can still receive the transcript.

Requests contain the timestamped transcript, saved conversation and question.
Chat remains disabled until all audio chunks have been transcribed successfully.
The model is instructed to cite timestamps and not invent decisions or speakers.
It has no tools or ability to execute actions. Model answers are not guaranteed
correct. The combined input is limited to 24,000 UTF-8 bytes, including instructions
and conversation, and answers to 2,048 tokens. Oversized input fails explicitly;
there is no silent truncation or retrieval pipeline for long meetings; use
**Summary** for sectioned summarization of long meetings.

## Storage and deletion

Audio, the chunk manifest, transcript, confirmed speaker labels, optional visual
name observations, chat and summary live under
`~/Library/Application Support/<bundle identifier>/Meetings/<meeting UUID>/`.
The Developer app uses its separate bundle identifier. Directories are private
to the current account and files have mode `0600`; this is not application-level
encryption. These files are not included in settings exports, but ordinary Mac
backups can include them. No automatic retention or automatic upload is enabled.

Downloaded speech models are shared between meetings in
`~/Library/Application Support/<bundle identifier>/TranscriptionModels/`.
Delete them individually in the catalogue. Deleting a meeting does not remove
shared models; uninstalling a model does not remove audio or existing transcripts.
The Homebrew-installed engine remains managed separately by Homebrew.
Whisper conversion uses a private temporary directory inside the meeting folder;
normal completion, errors and cancellation remove its WAV and JSON files.
An abrupt app crash can leave these temporary files until that meeting is deleted.

Show local files opens the meeting folder. Export writes the transcript to a text
file you select. Delete meeting and audio asks for confirmation, then removes that
meeting's entire folder; previously exported copies and system backups remain.
An interrupted app recovers the existing chunk manifest on the next open and marks
the recording interrupted rather than claiming it completed.

## Validation and manual acceptance

Automated coverage uses synthetic audio, not a live microphone, and exercises
track separation, the 45-second bound, route sample-rate changes, timestamp gaps,
silence/isolated-click rejection, quiet second-channel audio across read boundaries,
sample-rate-scaled sound-presence thresholds, persisted metadata, deletion, invalid manifests, local model checks and context
limits. Synthetic window images also exercise purple/blue/green borders, offline
OCR, ambiguous frames, coordinate mapping, conservative temporal matching,
backward-compatible documents and image-free persistence.
Window fixtures cover native app identifiers, browser meeting titles, unrelated
pages, identifier/domain lookalikes, empty results and the explicit show-all
fallback, including preservation of an existing selection.
Native window fixtures also exercise the real meeting view and model sheet with
empty, short and long synthetic transcripts, checking bounded window sizes,
stable minimum dimensions and manual resizing.
Compact-menu fixtures press the real localized controls using inert services and
isolated preferences: no capture on open, consent, missing models/engines,
verification in progress, next-meeting model isolation, audio-only start and
phase-specific stop/cancel actions. Library lifecycle fixtures check that opening
the menu cannot reload an active capture, while idle recovery and errors remain
explicit.
Model fixtures also cover exact-size/checksum validation, atomic installation,
private permissions, bounded downloads and HTTPS redirects without network
access, model-locked resumption and explicit restart, 8/48 kHz mono/stereo to
16 kHz PCM16 conversion, millisecond JSON offsets, a synthetic local CLI,
missing output, process failure, cancellation and temporary-file cleanup.
Run `./build.sh --test-suite=meetings`, `./build.sh --dev`, and
`./build/VorssaintDeveloper --selftest`.

Before calling this production-ready, exercise actual Meet, Teams and Discord
calls with informed participants: both voices, granted/denied microphone,
system-audio and speech permissions, installed/missing French and English speech
models, speaker/AirPods/Bluetooth output changes, a disconnected microphone,
sleep, closing the window, disabling the feature and quitting mid-recording.
For visual names, check actual Teams/Meet/Discord galleries in light/dark themes,
multiple highlighted tiles, hidden names, brief turns, pinned tiles, browser tab
changes, window resizing/minimizing/closing, Screen Recording denial/revocation
and locking the Mac. Confirm and dismiss suggestions, reopen the meeting, and
verify that only confirmed names enter exports and local chat. Synthetic fixtures
do not establish compatibility with any particular platform UI.
Check both saved audio tracks and timestamped text, not just the UI. Exercise local
Ollama success, unavailable service, cloud aliases, cancellation, too-small models
and oversized meetings. These hardware, recognition and model scenarios are not
proven by compilation or synthetic fixtures.
Also install the real whisper.cpp engine and download a model explicitly, then
exercise French and English recordings, a cancelled download, a corrupt model,
transcription restart and a quit during Whisper decoding. Synthetic CLI fixtures
do not establish real Whisper recognition quality or Homebrew installation success.
