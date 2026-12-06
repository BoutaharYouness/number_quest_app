# 🎧 NumberQuest — Learn Numbers by Listening

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/State%20Management-Riverpod-purple" />
  <img src="https://img.shields.io/badge/License-MIT-green" />
</p>

<p align="center">
  <b>Train your ears. Master numbers. Learn through listening!</b>
</p>

NumberQuest is a multilingual Flutter application designed to help Arabic speakers improve their ability to recognize and understand spoken numbers in **French, English, and Arabic**.

Using Text-to-Speech technology, interactive quizzes, and customizable difficulty settings, NumberQuest makes learning numbers more engaging, practical, and accessible.

---

## 📲 Download the App

<p align="center">
  <a href="https://play.google.com/store/apps/details?id=com.serin.number_quest">
    <img src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png"
         alt="Get it on Google Play" height="80"/>
  </a>
</p>

<p align="center">
  <b>Available on Google Play</b>
</p>

---

## ✨ Features

| Feature | Description |
|---|---|
| 🔊 Text-to-Speech Quiz | Automatically plays numbers using TTS |
| 🌍 Three Languages | French 🇫🇷, English 🇬🇧 and Arabic 🇸🇦 |
| 🌐 Multilingual Interface | Arabic, French and English UI |
| ↔️ RTL Support | Full right-to-left layout support |
| 🎚️ Speech Speed Control | Slow, Normal and Fast playback |
| 🔢 Custom Number Range | Configure numbers from 0 to 9999 |
| ✅ Instant Feedback | Immediately know whether your answer is correct |
| 🏆 Results Screen | View your score and answer breakdown |
| 📊 Quiz History | Save your last 50 quiz sessions locally |
| 🌙 Dark Mode | System-aware theme with manual switching |
| 📳 Haptic Feedback | Tactile feedback for correct and incorrect answers |
| 🎨 Smooth Animations | Animated transitions and interactive UI |
| 🚀 Animated Splash Screen | Multilingual welcome experience |

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Application programming language |
| Riverpod | State management |
| flutter_tts | Text-to-Speech functionality |
| SharedPreferences | Local data persistence |
| Google Fonts | Typography |
| flutter_animate | UI animations |
| UUID | Unique quiz session identifiers |
| Material 3 | Modern user interface |

---

## 🏗️ Architecture

NumberQuest follows a **Clean Architecture** approach, separating the application into three main layers:

```text
lib/
│
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── app_localizations.dart
│
├── data/
│   └── services/
│       ├── tts_service.dart
│       ├── history_service.dart
│       ├── sound_service.dart
│       └── theme_service.dart
│
├── domain/
│   ├── entities/
│   │   ├── quiz_config.dart
│   │   └── quiz_entities.dart
│   └── providers/
│       ├── quiz_provider.dart
│       └── config_provider.dart
│
└── presentation/
    ├── screens/
    │   ├── splash_screen.dart
    │   ├── home_screen.dart
    │   ├── quiz_screen.dart
    │   ├── result_screen.dart
    │   └── history_screen.dart
    └── widgets/
        └── app_widgets.dart
```

### Architecture Highlights

- **Core:** Application constants, themes and localization.
- **Data:** Services for speech synthesis, local history, haptics and theme preferences.
- **Domain:** Quiz entities, configuration and application state.
- **Presentation:** Screens and reusable UI components.

**State Management:** Riverpod is used to manage quiz state and configuration efficiently.

---

## 🚀 Getting Started

### Prerequisites

Before running the project, make sure you have:

- Flutter SDK 3.0 or higher.
- Dart SDK 3.0 or higher.
- Android Studio or VS Code.
- An Android emulator or physical device.
- Audio output enabled for Text-to-Speech.

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/BoutaharYouness/number_quest_app.git
```

**2. Navigate to the Flutter project**

```bash
cd number_quest_app/number_quest
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Run the application**

```bash
flutter run
```

---

## ⚙️ Customization

You can customize the quiz behavior by editing:

```text
lib/core/constants/app_constants.dart
```

Some configurable options include:

| Setting | Default Value |
|---|---|
| Minimum number | 1 |
| Maximum number | 100 |
| Questions per quiz | 10 |
| Available question counts | 5, 10, 15, 20 |
| Maximum allowed number | 9999 |
| Slow speech rate | 0.4 |
| Normal speech rate | 0.6 |
| Fast speech rate | 0.9 |

---

## 🧪 Running Tests

Run the Flutter test suite using:

```bash
flutter test
```

---

## 🔊 Text-to-Speech Support

NumberQuest uses the device's native Text-to-Speech engine.

For the best experience:

- Make sure your device has a working TTS engine.
- Install the required Arabic, French and English language voices.
- Adjust speech speed according to your learning needs.

**Note:** Voice availability and pronunciation quality may vary depending on the device and installed language packs.

---

## 🤝 Contributing

Contributions are welcome!

If you would like to improve NumberQuest:

1. Fork this repository.
2. Create a new branch:

   ```bash
   git checkout -b feature/your-feature
   ```

3. Commit your changes:

   ```bash
   git commit -m "Add: your feature"
   ```

4. Push your branch:

   ```bash
   git push origin feature/your-feature
   ```

5. Open a Pull Request.

---

## 👨‍💻 Developer

**Youness Boutahar**

- GitHub: [@BoutaharYouness](https://github.com/BoutaharYouness)
- Repository: [NumberQuest](https://github.com/BoutaharYouness/number_quest_app)

---

## 📄 License

This project is licensed under the MIT License.

---

<p align="center">
  Made with ❤️ using Flutter
  <br/>
  <b>NumberQuest — Listen, Learn & Improve!</b>
</p>