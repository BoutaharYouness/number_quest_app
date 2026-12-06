// lib/domain/entities/quiz_entities.dart
//
// All domain entities for the quiz flow.

/// A single quiz question with the target number.
class QuizQuestion {
  const QuizQuestion({
    required this.index,
    required this.number,
  });

  final int index;   // 0-based index
  final int number;  // The number to be spoken
}

/// Result of a single answered question.
class QuestionResult {
  const QuestionResult({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  final QuizQuestion question;
  final int? userAnswer;   // null if skipped / invalid
  final bool isCorrect;

  int get correctNumber => question.number;
  int get questionIndex => question.index + 1; // 1-based for display
}

/// Full quiz session result, stored in history.
class QuizResult {
  const QuizResult({
    required this.id,
    required this.timestamp,
    required this.totalQuestions,
    required this.correctCount,
    required this.languageName,
    required this.answers,
  });

  final String id;
  final DateTime timestamp;
  final int totalQuestions;
  final int correctCount;
  final String languageName;
  final List<QuestionResult> answers;

  double get scorePercent => correctCount / totalQuestions;
  String get scoreDisplay => '$correctCount/$totalQuestions';

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'totalQuestions': totalQuestions,
        'correctCount': correctCount,
        'languageName': languageName,
      };

  factory QuizResult.fromJson(Map<String, dynamic> json) => QuizResult(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        totalQuestions: json['totalQuestions'] as int,
        correctCount: json['correctCount'] as int,
        languageName: json['languageName'] as String,
        answers: const [],  // Not persisted in full detail (summary only)
      );
}

/// Enum representing the current quiz state machine.
enum QuizStatus {
  idle,          // Not started
  loading,       // TTS is speaking
  waiting,       // Waiting for user input
  answered,      // User submitted, showing feedback
  completed,     // All questions done
}
