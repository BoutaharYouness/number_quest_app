# 🎧 NumberQuest

> A Flutter quiz app that helps Arabic speakers improve their ability to understand spoken numbers in French, English, and Arabic.

---

## 📱 Features

| Feature | Details |
|---|---|
| TTS Quiz | Auto-plays numbers via flutter_tts on each question |
| 3 Languages | French 🇫🇷 · English 🇬🇧 · Arabic 🇸🇦 |
| 3 UI Languages | Full AR/FR/EN localisation with RTL support |
| Speed Control | Slow / Normal / Fast speech rate |
| Range Config | Set any min–max number range (0–9999) |
| Inline Feedback | Correct/incorrect shown instantly after each answer |
| Results Screen | Score badge + full answer breakdown |
| Score History | Last 50 sessions saved locally |
| Dark Mode | System-aware, with manual toggle + persistence |
| Haptic Feedback | Subtle pulses for correct/wrong/complete |
| Animations | Entry animations on every screen via flutter_animate |
| Splash Screen | Animated launch screen cycling AR/FR/EN taglines |

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/app_constants.dart   # Enums, magic values, TTS codes
│   ├── theme/app_theme.dart           # Material 3 light/dark themes + AppColors extension
│   └── utils/app_localizations.dart  # Inline AR/FR/EN strings + localeProvider
│
├── data/
│   └── services/
│       ├── tts_service.dart           # flutter_tts wrapper (ITtsService interface)
│       ├── history_service.dart       # SharedPreferences JSON persistence
│       ├── sound_service.dart         # Haptic feedback service
│       └── theme_service.dart         # Dark mode persistence
│
├── domain/
│   ├── entities/
│   │   ├── quiz_config.dart           # Pure config data class with validation
│   │   └── quiz_entities.dart         # QuizQuestion, QuestionResult, QuizResult, QuizStatus
│   └── providers/
│       ├── quiz_provider.dart         # StateNotifier quiz state machine
│       └── config_provider.dart       # Home screen config state
│
└── presentation/
    ├── screens/
    │   ├── splash_screen.dart         # Animated launch screen
    │   ├── home_screen.dart           # Quiz configuration
    │   ├── quiz_screen.dart           # Active quiz flow
    │   ├── result_screen.dart         # Score + answer breakdown
    │   └── history_screen.dart        # Past quiz sessions
    └── widgets/
        └── app_widgets.dart           # SectionCard, ChipGroup, SpeakButton, ScoreBadge, etc.
```

**Pattern:** Clean Architecture (Data / Domain / Presentation) + Riverpod state management.

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0 ([install](https://docs.flutter.dev/get-started/install))
- A physical device or emulator with audio output (TTS requires audio)

### 1. Clone / copy the project

```bash
# If you cloned from git:
cd number_quest
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Platform setup

#### Android
No extra setup needed. Ensure your emulator/device has audio enabled.

#### iOS
Add to `ios/Runner/Info.plist` inside the root `<dict>`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Used for text-to-speech audio playback</string>
```

Run on a real device for best TTS experience (simulators sometimes have limited TTS voices).

### 4. Run

```bash
flutter run
```

For a specific device:
```bash
flutter devices           # list connected devices
flutter run -d <deviceId>
```

---

## 🔧 Configuration

Edit `lib/core/constants/app_constants.dart` to change:

| Constant | Default | Description |
|---|---|---|
| `defaultMinNumber` | 1 | Default range start |
| `defaultMaxNumber` | 100 | Default range end |
| `defaultQuestionCount` | 10 | Default questions per session |
| `questionCountOptions` | [5,10,15,20] | Chip options shown on home screen |
| `absoluteMax` | 9999 | Hard upper bound for number input |
| `speedSlow/Normal/Fast` | 0.4/0.6/0.9 | TTS speech rate values |

---

## 📦 Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | ^2.4.9 | State management |
| `flutter_tts` | ^4.0.2 | Text-to-speech engine |
| `shared_preferences` | ^2.2.2 | Local history persistence |
| `google_fonts` | ^6.1.0 | Poppins font |
| `flutter_animate` | ^4.5.0 | Declarative animations |
| `gap` | ^3.0.1 | Spacing widget |
| `uuid` | ^4.3.3 | Unique session IDs |

---

## 🐛 Known Limitations

- TTS voice quality depends on the device's installed TTS engine and language packs. Install additional language packs via device Settings → Accessibility → TTS for best Arabic/French pronunciation.
- Score history stores summaries only (correct/total/language/date), not full answer detail, to keep storage minimal.
- The `assets/sounds/` directory is reserved for future mp3 sound effects (correct/wrong chimes). Currently haptic feedback is used instead.

---

## 🧪 Running Tests

```bash
flutter test
```

Unit test stubs are in `test/`. The architecture's separation of concerns makes each layer independently testable.

---

## 📄 License

MIT — free to use, modify, and distribute.
