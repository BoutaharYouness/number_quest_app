// lib/domain/entities/quiz_config.dart
//
// Pure data class – no Flutter or external package dependencies.
// Represents user's quiz configuration choices.

import 'package:number_quest/core/constants/app_constants.dart';

class QuizConfig {
  const QuizConfig({
    required this.minNumber,
    required this.maxNumber,
    required this.questionCount,
    required this.language,
    required this.speed,
  });

  final int minNumber;
  final int maxNumber;
  final int questionCount;
  final QuizLanguage language;
  final SpeechSpeed speed;

  /// Returns default configuration.
  factory QuizConfig.defaults() => const QuizConfig(
        minNumber: AppConstants.defaultMinNumber,
        maxNumber: AppConstants.defaultMaxNumber,
        questionCount: AppConstants.defaultQuestionCount,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );

  QuizConfig copyWith({
    int? minNumber,
    int? maxNumber,
    int? questionCount,
    QuizLanguage? language,
    SpeechSpeed? speed,
  }) {
    return QuizConfig(
      minNumber: minNumber ?? this.minNumber,
      maxNumber: maxNumber ?? this.maxNumber,
      questionCount: questionCount ?? this.questionCount,
      language: language ?? this.language,
      speed: speed ?? this.speed,
    );
  }

  /// Validates configuration and returns an error message or null.
  String? validate() {
    if (minNumber >= maxNumber) {
      return 'min_gt_max';
    }
    if (maxNumber - minNumber < 5) {
      return 'range_too_small';
    }
    return null;
  }

  @override
  String toString() =>
      'QuizConfig(min: $minNumber, max: $maxNumber, count: $questionCount, '
      'lang: ${language.name}, speed: ${speed.name})';
}
