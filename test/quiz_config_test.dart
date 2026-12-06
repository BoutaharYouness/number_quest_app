// test/quiz_config_test.dart
//
// Unit tests for QuizConfig validation logic.
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';

void main() {
  group('QuizConfig.validate()', () {
    test('returns null when config is valid', () {
      const config = QuizConfig(
        minNumber: 1,
        maxNumber: 100,
        questionCount: 10,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );
      expect(config.validate(), isNull);
    });

    test('returns min_gt_max when min >= max', () {
      const config = QuizConfig(
        minNumber: 50,
        maxNumber: 50,
        questionCount: 10,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );
      expect(config.validate(), equals('min_gt_max'));
    });

    test('returns min_gt_max when min > max', () {
      const config = QuizConfig(
        minNumber: 100,
        maxNumber: 10,
        questionCount: 10,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );
      expect(config.validate(), equals('min_gt_max'));
    });

    test('returns range_too_small when range < 5', () {
      const config = QuizConfig(
        minNumber: 1,
        maxNumber: 4,
        questionCount: 5,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );
      expect(config.validate(), equals('range_too_small'));
    });

    test('accepts range of exactly 5', () {
      const config = QuizConfig(
        minNumber: 1,
        maxNumber: 6,
        questionCount: 5,
        language: QuizLanguage.french,
        speed: SpeechSpeed.normal,
      );
      expect(config.validate(), isNull);
    });
  });

  group('QuizConfig.copyWith()', () {
    test('copies correctly with new values', () {
      final base = QuizConfig.defaults();
      final updated = base.copyWith(
        minNumber: 10,
        maxNumber: 500,
        language: QuizLanguage.arabic,
      );
      expect(updated.minNumber, equals(10));
      expect(updated.maxNumber, equals(500));
      expect(updated.language, equals(QuizLanguage.arabic));
      // Unchanged fields should be preserved
      expect(updated.questionCount, equals(base.questionCount));
      expect(updated.speed, equals(base.speed));
    });
  });

  group('QuizConfig.defaults()', () {
    test('returns sensible defaults', () {
      final config = QuizConfig.defaults();
      expect(config.minNumber, equals(AppConstants.defaultMinNumber));
      expect(config.maxNumber, equals(AppConstants.defaultMaxNumber));
      expect(config.questionCount, equals(AppConstants.defaultQuestionCount));
      expect(config.language, equals(QuizLanguage.french));
      expect(config.speed, equals(SpeechSpeed.normal));
    });
  });
}
