// lib/domain/providers/quiz_provider.dart
//
// The heart of the app: manages quiz flow using a StateNotifier.
// Coordinates question generation, TTS playback, answer validation,
// and result accumulation.

import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/data/services/tts_service.dart';
import 'package:number_quest/data/services/history_service.dart';
import 'package:number_quest/data/services/sound_service.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';

// ── Quiz State ─────────────────────────────────────────────────────────────

/// Immutable snapshot of the quiz at any point in time.
class QuizState {
  const QuizState({
    this.config,
    this.questions = const [],
    this.currentIndex = 0,
    this.answers = const [],
    this.status = QuizStatus.idle,
    this.isSpeaking = false,
    this.feedbackVisible = false,
    this.lastAnswerCorrect,
    this.result,
  });

  final QuizConfig? config;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final List<QuestionResult> answers;
  final QuizStatus status;
  final bool isSpeaking;
  final bool feedbackVisible;
  // Use a wrapper so copyWith can explicitly set this to null
  final bool? lastAnswerCorrect;
  final QuizResult? result;

  // ── Derived helpers ─────────────────────────────────────────────────────

  QuizQuestion? get currentQuestion =>
      currentIndex < questions.length ? questions[currentIndex] : null;

  int get totalQuestions => questions.length;
  int get correctCount => answers.where((a) => a.isCorrect).length;

  double get progressValue =>
      totalQuestions == 0 ? 0 : currentIndex / totalQuestions;

  // copyWith uses a sentinel so nullable fields can be explicitly cleared.
  QuizState copyWith({
    QuizConfig? config,
    List<QuizQuestion>? questions,
    int? currentIndex,
    List<QuestionResult>? answers,
    QuizStatus? status,
    bool? isSpeaking,
    bool? feedbackVisible,
    Object? lastAnswerCorrect = _sentinel,   // sentinel allows null clearing
    QuizResult? result,
  }) {
    return QuizState(
      config: config ?? this.config,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      answers: answers ?? this.answers,
      status: status ?? this.status,
      isSpeaking: isSpeaking ?? this.isSpeaking,
      feedbackVisible: feedbackVisible ?? this.feedbackVisible,
      lastAnswerCorrect: lastAnswerCorrect == _sentinel
          ? this.lastAnswerCorrect
          : lastAnswerCorrect as bool?,
      result: result ?? this.result,
    );
  }
}

// Sentinel object used to detect "explicitly passed null" in copyWith.
const Object _sentinel = Object();

// ── Quiz Notifier ──────────────────────────────────────────────────────────

class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier(this._tts, this._history, this._sound) : super(const QuizState());

  final TtsService _tts;
  final HistoryService _history;
  final SoundService _sound;
  final _random = Random();
  final _uuid = const Uuid();

  // ── Public API ────────────────────────────────────────────────────────────

  /// Start a new quiz session with the given configuration.
  Future<void> startQuiz(QuizConfig config) async {
    final questions = _generateQuestions(config);

    state = QuizState(
      config: config,
      questions: questions,
      currentIndex: 0,
      status: QuizStatus.waiting,
    );

    // Automatically speak the first question
    await _speakCurrent();
  }

  /// Replay the current question's audio.
  Future<void> replayCurrentQuestion() async {
    if (state.status == QuizStatus.completed) return;
    await _speakCurrent();
  }

  /// Submit the user's typed answer.
  Future<void> submitAnswer(String input) async {
    final question = state.currentQuestion;
    if (question == null) return;

    // Parse the answer (empty/non-numeric is validated by UI before this call)
    final userAnswer = int.tryParse(input.trim());
    final isCorrect = userAnswer == question.number;

    // Haptic + audio feedback for instant response feel
    if (isCorrect) {
      await _sound.playCorrect();
    } else {
      await _sound.playIncorrect();
    }

    final result = QuestionResult(
      question: question,
      userAnswer: userAnswer,
      isCorrect: isCorrect,
    );

    state = state.copyWith(
      answers: [...state.answers, result],
      feedbackVisible: true,
      lastAnswerCorrect: isCorrect,
      status: QuizStatus.answered,
    );
  }

  /// Move to the next question (or complete the quiz if on the last one).
  Future<void> nextQuestion() async {
    final nextIndex = state.currentIndex + 1;

    if (nextIndex >= state.totalQuestions) {
      await _completeQuiz();
      return;
    }

    // Clear feedback and advance index using sentinel to explicitly null lastAnswerCorrect
    state = QuizState(
      config: state.config,
      questions: state.questions,
      currentIndex: nextIndex,
      answers: state.answers,
      status: QuizStatus.waiting,
      isSpeaking: false,
      feedbackVisible: false,
      lastAnswerCorrect: null,
    );

    await _speakCurrent();
  }

  /// Reset to idle state (returns to home screen config).
  void reset() {
    _tts.stop();
    state = const QuizState();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Generate a list of quiz questions within the configured range.
  /// If the range is smaller than the question count, numbers will repeat.
  List<QuizQuestion> _generateQuestions(QuizConfig config) {
    final pool = <int>[];
    for (int i = config.minNumber; i <= config.maxNumber; i++) {
      pool.add(i);
    }
    pool.shuffle(_random);

    final count = config.questionCount;
    final numbers = <int>[];

    // Fill up to count, cycling through pool if needed
    while (numbers.length < count) {
      final remaining = count - numbers.length;
      numbers.addAll(pool.take(remaining));
    }
    numbers.shuffle(_random);

    return List.generate(
      count,
      (i) => QuizQuestion(index: i, number: numbers[i]),
    );
  }

  /// Speak the current question number via TTS.
  Future<void> _speakCurrent() async {
    final question = state.currentQuestion;
    final config = state.config;
    if (question == null || config == null) return;

    state = state.copyWith(isSpeaking: true);

    // Register completion handler before speaking
    _tts.setOnComplete(() {
      if (mounted) {
        state = state.copyWith(isSpeaking: false);
      }
    });

    await _tts.speak(
      question.number.toString(),
      config.language,
      config.speed,
    );
  }

  /// Finalise the quiz: persist result and transition to completed state.
  Future<void> _completeQuiz() async {
    final config = state.config;
    if (config == null) return;

    // Play completion fanfare
    await _sound.playComplete();

    final quizResult = QuizResult(
      id: _uuid.v4(),
      timestamp: DateTime.now(),
      totalQuestions: state.totalQuestions,
      correctCount: state.correctCount,
      languageName: config.language.displayName,
      answers: state.answers,
    );

    // Persist summary to local history
    await _history.saveResult(quizResult);

    state = state.copyWith(
      status: QuizStatus.completed,
      result: quizResult,
      feedbackVisible: false,
    );
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  final tts = ref.watch(ttsServiceProvider);
  final history = ref.watch(historyServiceProvider);
  final sound = ref.watch(soundServiceProvider);
  return QuizNotifier(tts, history, sound);
});
