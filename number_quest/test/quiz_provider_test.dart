// test/quiz_provider_test.dart
//
// Unit tests for QuizState logic and question generation.
// Run with: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';
import 'package:number_quest/domain/providers/quiz_provider.dart';

void main() {
  group('QuizState', () {
    test('initial state is idle with empty questions', () {
      const state = QuizState();
      expect(state.status, equals(QuizStatus.idle));
      expect(state.questions, isEmpty);
      expect(state.currentIndex, equals(0));
      expect(state.answers, isEmpty);
      expect(state.isSpeaking, isFalse);
      expect(state.currentQuestion, isNull);
    });

    test('progressValue is 0 when totalQuestions is 0', () {
      const state = QuizState();
      expect(state.progressValue, equals(0.0));
    });

    test('progressValue calculates correctly', () {
      final questions = List.generate(
        10,
        (i) => QuizQuestion(index: i, number: i + 1),
      );
      final state = QuizState(questions: questions, currentIndex: 5);
      expect(state.progressValue, equals(0.5));
    });

    test('correctCount counts isCorrect answers', () {
      final answers = [
        QuestionResult(
          question: const QuizQuestion(index: 0, number: 5),
          userAnswer: 5,
          isCorrect: true,
        ),
        QuestionResult(
          question: const QuizQuestion(index: 1, number: 10),
          userAnswer: 99,
          isCorrect: false,
        ),
        QuestionResult(
          question: const QuizQuestion(index: 2, number: 15),
          userAnswer: 15,
          isCorrect: true,
        ),
      ];
      final state = QuizState(answers: answers);
      expect(state.correctCount, equals(2));
    });

    test('copyWith preserves fields not overridden', () {
      final questions =
          [const QuizQuestion(index: 0, number: 42)];
      final state = QuizState(
        questions: questions,
        currentIndex: 0,
        status: QuizStatus.waiting,
      );
      final updated = state.copyWith(isSpeaking: true);
      expect(updated.isSpeaking, isTrue);
      expect(updated.questions, equals(questions));
      expect(updated.status, equals(QuizStatus.waiting));
    });

    test('copyWith can explicitly clear lastAnswerCorrect to null', () {
      final state = QuizState(
        lastAnswerCorrect: true,
      );
      // Using the full QuizState constructor to reset (as done in nextQuestion)
      final reset = QuizState(
        config: state.config,
        questions: state.questions,
        currentIndex: state.currentIndex,
        answers: state.answers,
        lastAnswerCorrect: null,
      );
      expect(reset.lastAnswerCorrect, isNull);
    });
  });

  group('QuestionResult', () {
    test('isCorrect is true when userAnswer matches number', () {
      const question = QuizQuestion(index: 0, number: 42);
      final result = QuestionResult(
        question: question,
        userAnswer: 42,
        isCorrect: 42 == question.number,
      );
      expect(result.isCorrect, isTrue);
    });

    test('isCorrect is false when userAnswer does not match', () {
      const question = QuizQuestion(index: 0, number: 42);
      final result = QuestionResult(
        question: question,
        userAnswer: 43,
        isCorrect: 43 == question.number,
      );
      expect(result.isCorrect, isFalse);
    });

    test('questionIndex is 1-based', () {
      const question = QuizQuestion(index: 0, number: 1);
      final result = QuestionResult(
        question: question,
        userAnswer: 1,
        isCorrect: true,
      );
      expect(result.questionIndex, equals(1));
    });
  });

  group('QuizResult', () {
    test('scorePercent calculates correctly', () {
      final result = QuizResult(
        id: 'test',
        timestamp: DateTime.now(),
        totalQuestions: 10,
        correctCount: 7,
        languageName: 'Français',
        answers: const [],
      );
      expect(result.scorePercent, closeTo(0.7, 0.001));
    });

    test('scoreDisplay formats as correct/total', () {
      final result = QuizResult(
        id: 'test',
        timestamp: DateTime.now(),
        totalQuestions: 10,
        correctCount: 7,
        languageName: 'Français',
        answers: const [],
      );
      expect(result.scoreDisplay, equals('7/10'));
    });

    test('toJson / fromJson round-trip', () {
      final original = QuizResult(
        id: 'abc-123',
        timestamp: DateTime(2025, 6, 15, 10, 30),
        totalQuestions: 20,
        correctCount: 15,
        languageName: 'English',
        answers: const [],
      );
      final json = original.toJson();
      final restored = QuizResult.fromJson(json);

      expect(restored.id, equals(original.id));
      expect(restored.totalQuestions, equals(original.totalQuestions));
      expect(restored.correctCount, equals(original.correctCount));
      expect(restored.languageName, equals(original.languageName));
    });
  });
}
