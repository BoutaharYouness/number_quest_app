// lib/core/constants/app_constants.dart

/// Central place for all app-wide constants.
/// Keeps magic numbers and strings out of the UI code.
class AppConstants {
  AppConstants._();

  // Quiz defaults
  static const int defaultMinNumber = 1;
  static const int defaultMaxNumber = 100;
  static const int defaultQuestionCount = 10;

  // Number range limits
  static const int absoluteMin = 0;
  static const int absoluteMax = 9999;

  // Question count options
  static const List<int> questionCountOptions = [5, 10, 15, 20];

  // TTS speech rate values
  static const double speedSlow = 0.4;
  static const double speedNormal = 0.6;
  static const double speedFast = 0.9;

  // TTS language codes
  static const String langFrench = 'fr-FR';
  static const String langEnglish = 'en-US';
  static const String langArabic = 'ar-SA';

  // Shared preferences keys
  static const String prefScoreHistory = 'score_history';
  static const String prefThemeMode = 'theme_mode';
}

/// Supported quiz languages with display names and TTS codes.
enum QuizLanguage {
  french('Français', 'fr-FR', 'French'),
  english('English', 'en-US', 'English'),
  arabic('العربية', 'ar-SA', 'Arabic');

  const QuizLanguage(this.displayName, this.ttsCode, this.englishName);

  final String displayName;
  final String ttsCode;
  final String englishName;
}

/// Speech speed options.
enum SpeechSpeed {
  slow('Slow / Lent / بطيء', AppConstants.speedSlow),
  normal('Normal / Normale / عادي', AppConstants.speedNormal),
  fast('Fast / Rapide / سريع', AppConstants.speedFast);

  const SpeechSpeed(this.displayName, this.rate);

  final String displayName;
  final double rate;
}
