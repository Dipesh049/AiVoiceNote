# AiVoiceNote

SwiftUI iOS app that turns voice memos into editable, diff-friendly transcripts. The experience focuses on a frictionless “press record, edit, diff, ship” loop powered by Core Data persistence and live speech recognition.

## Highlights

- Real-time speech-to-text that streams partial transcripts and audio amplitude visualization while recording.
- Core Data–backed timeline of notes with relative timestamps and duration formatting.
- GitHub-style diff tooling over transcripts.
- Navigation-stack friendly floating recorder UI that expands inline inside detail screens.

## Architecture

```
AiVoiceNote 2/
├── AiVoiceNote/                # App sources
│   ├── Views/                  # SwiftUI screens & components
│   ├── ViewModels/             # RecorderViewModel, NoteListViewmodel
│   ├── Services/               # SpeechAnalyzerService 
│   ├── Persistence/            # Core Data stack
│   ├── Models/                 # VoiceNote NSManagedObject
│   ├── Theme/                  # Colors, fonts, strings
│   └── Extensions/             # Date, TimeInterval
└── AiVoiceNote.xcodeproj       # Xcode project & workspace data
```

## Run It Locally

1. Install Xcode 16 (or newer) with the iOS 17+ SDK.
2. `open AiVoiceNote.xcodeproj` (or open the folder in Xcode).
3. Select the `AiVoiceNote` scheme, pick an iOS Simulator (iPhone 15 Pro recommended), and press **Run**.
4. On first launch grant Microphone & Speech Recognition permissions; the app will gracefully surface `AppStrings.permissionDeniedMessage` if revoked.

> Tip: Recording requires a hardware mic. On Simulator, forward your Mac microphone via `Features ▸ Audio Input`.

## Screenshots
<img src="https://github.com/user-attachments/assets/80bde302-4383-4376-a051-28e7742ccd2e" height="400px" /> <img src="https://github.com/user-attachments/assets/581feeb2-e426-4a57-9432-bbece4ec479b" height="400px" /> <img src="https://github.com/user-attachments/assets/86e47f6d-86a4-4317-981a-5c14ff25250a" height="400px" />

## Testing Status

- ✅ Manual happy-path testing on iOS Simulator (record → edit → diff → save, delete, re-open note).
- ✅ Permission denial scenario (microphone disabled) verified via `Settings ▸ Privacy`.
- ✅ working even when moved to background

  
## Key Trade-offs

1. Several approaches were attempted inside SpeechAnalyzerService to support reliable speech-to-text in the iOS Simulator—including different audio session configurations, recognition request strategies, and microphone-routing setups. Despite this, the Simulator often fails to provide stable real-time audio input, making it difficult to achieve a fully working STT pipeline there. As a result, most validation and tuning had to be done on a physical device.
2. **Inline UITextView diffing** – using UIKit wrapper ensures precise attributed styling, though it adds complexity versus pure SwiftUI and only highlights insertions in the editable view to avoid cursor glitches.

## Edge Cases Covered

- **One recording at a time** – `SpeechAnalyzerService` throws `alreadyRecognizing`, preventing overlapping audio sessions.
- **Permissions & availability** – microphone permission and `SFSpeechRecognizer` availability are checked before each run, with user-friendly error copy.

- ** Recording Permision** - If you deny permission  from setting it will prompt you to allow permission in settings.

- **Navigation safety** – back navigation while recording prompts a confirmation before discarding audio.

- **Diff safety** – diff UI keeps deletions read-only to avoid cursor jumps and uses lookahead matching to avoid false positives in line-based diffing.

- **Memory Leak** - he audio session and its buffers weren’t being released immediately after stopping, causing temporary memory growth. This has now been fully resolved by explicitly deactivating the session and clearing transient buffers after use.


## Known Gaps & Next Steps

- No persistence of the original audio file; transcripts cannot be re-generated or shared with audio context.
- Occasionally the recording takes a moment to start, causing the audio visualizer to stay idle briefly. This can be optimized with a faster session setup or pre-warming the recording pipeline.
- The stored duration is only meaningful during the initial recording. Once the note is edited, the duration no longer reflects the transcript’s state and is not reused.


