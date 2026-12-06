// lib/presentation/screens/quiz_screen.dart
//
// The main quiz screen. One question at a time workflow:
//   1. TTS plays automatically on question load
//   2. User types their answer
//   3. Inline feedback shows correct / incorrect
//   4. "Next" advances or completes the quiz

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/core/utils/app_localizations.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';
import 'package:number_quest/domain/providers/quiz_provider.dart';
import 'package:number_quest/presentation/screens/result_screen.dart';
import 'package:number_quest/presentation/widgets/app_widgets.dart';

class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({super.key, required this.config});

  final QuizConfig config;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late TextEditingController _answerController;
  String? _inputError;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _answerController = TextEditingController();

    // Start the quiz after the first frame so the provider is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(quizProvider.notifier).startQuiz(widget.config);
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ── User Actions ─────────────────────────────────────────────────────────

  void _submitAnswer() {
    final s = ref.read(stringsProvider);
    final input = _answerController.text.trim();

    // Client-side validation before hitting the provider
    if (input.isEmpty) {
      setState(() => _inputError = s.emptyInput);
      HapticFeedback.lightImpact();
      return;
    }
    if (int.tryParse(input) == null) {
      setState(() => _inputError = s.errorInvalidNumber);
      HapticFeedback.lightImpact();
      return;
    }

    setState(() => _inputError = null);
    _focusNode.unfocus();
    ref.read(quizProvider.notifier).submitAnswer(input);
  }

  void _nextQuestion() {
    _answerController.clear();
    setState(() => _inputError = null);
    ref.read(quizProvider.notifier).nextQuestion();

    // Re-focus the input after the transition animation settles
    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) _focusNode.requestFocus();
    });
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);

    // Listen for quiz completion and navigate to results
    ref.listen<QuizState>(quizProvider, (prev, next) {
      if (next.status == QuizStatus.completed && next.result != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              result: next.result!,
              answers: next.answers,
            ),
          ),
        );
      }
    });

    final question = quizState.currentQuestion;
    final isAnswered = quizState.status == QuizStatus.answered;
    final isSpeaking = quizState.isSpeaking;

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: s.backHome,
            onPressed: () => _showExitDialog(context, s),
          ),
          title: Text('${s.question} ${quizState.currentIndex + 1}'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(28),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: QuizProgressBar(
                current: quizState.currentIndex,
                total: quizState.totalQuestions,
                label: s.question,
              ),
            ),
          ),
        ),
        body: SafeArea(
          child: question == null
              ? const Center(child: CircularProgressIndicator())
              : _QuizBody(
                  key: ValueKey(quizState.currentIndex),
                  quizState: quizState,
                  question: question,
                  isAnswered: isAnswered,
                  isSpeaking: isSpeaking,
                  answerController: _answerController,
                  focusNode: _focusNode,
                  inputError: _inputError,
                  config: widget.config,
                  s: s,
                  onSubmit: _submitAnswer,
                  onNext: _nextQuestion,
                  onReplay: () =>
                      ref.read(quizProvider.notifier).replayCurrentQuestion(),
                  onExitTap: () => _showExitDialog(context, s),
                ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context, S s) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.backHome),
        content: Text(s.confirmClear),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(quizProvider.notifier).reset();
              Navigator.of(context).pop();
            },
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }
}

// ── Quiz Body (extracted for clean per-question keyed rebuild) ─────────────

class _QuizBody extends StatelessWidget {
  const _QuizBody({
    super.key,
    required this.quizState,
    required this.question,
    required this.isAnswered,
    required this.isSpeaking,
    required this.answerController,
    required this.focusNode,
    required this.inputError,
    required this.config,
    required this.s,
    required this.onSubmit,
    required this.onNext,
    required this.onReplay,
    required this.onExitTap,
  });

  final QuizState quizState;
  final QuizQuestion question;
  final bool isAnswered;
  final bool isSpeaking;
  final TextEditingController answerController;
  final FocusNode focusNode;
  final String? inputError;
  final QuizConfig config;
  final S s;
  final VoidCallback onSubmit;
  final VoidCallback onNext;
  final VoidCallback onReplay;
  final VoidCallback onExitTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLastQuestion =
        quizState.currentIndex + 1 >= quizState.totalQuestions;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Gap(28),

            // ── Instruction ──────────────────────────────────────────────
            Text(
              s.listenAndType,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 350.ms),

            const Gap(10),

            // ── Language badge ───────────────────────────────────────────
            _LanguageBadge(language: config.language, theme: theme)
                .animate()
                .fadeIn(delay: 80.ms),

            const Gap(44),

            // ── Speak button ─────────────────────────────────────────────
            SpeakButton(
              onTap: onReplay,
              isSpeaking: isSpeaking,
              label: isSpeaking ? s.playing : s.tapToListen,
            ).animate().scale(
                  begin: const Offset(0.7, 0.7),
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                ),

            const Gap(12),

            // Speaking state label
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                isSpeaking ? s.playing : s.replay,
                key: ValueKey(isSpeaking),
                style: theme.textTheme.bodyMedium,
              ),
            ),

            const Gap(40),

            // ── Answer input ─────────────────────────────────────────────
            AnimatedOpacity(
              opacity: isAnswered ? 0.45 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: TextField(
                controller: answerController,
                focusNode: focusNode,
                enabled: !isAnswered,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: theme.textTheme.displaySmall?.copyWith(
                  letterSpacing: 6,
                  fontWeight: FontWeight.w800,
                ),
                decoration: InputDecoration(
                  labelText: s.yourAnswer,
                  errorText: inputError,
                  hintText: '?',
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 32,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                onSubmitted: isAnswered ? null : (_) => onSubmit(),
              ),
            ).animate().fadeIn(delay: 160.ms).slideY(begin: 0.12),

            const Gap(20),

            // ── Feedback banner (shown after submit) ─────────────────────
            if (isAnswered && quizState.lastAnswerCorrect != null)
              FeedbackBanner(
                isCorrect: quizState.lastAnswerCorrect!,
                correctNumber: question.number,
                correctLabel: s.correct,
                incorrectLabel: '${s.incorrect} — ${s.correctAnswer}: ',
              ),

            const Gap(28),

            // ── Primary action button ────────────────────────────────────
            if (isAnswered)
              FilledButton.icon(
                onPressed: onNext,
                icon: Icon(
                  isLastQuestion
                      ? Icons.check_circle_outline_rounded
                      : Icons.arrow_forward_rounded,
                ),
                label: Text(
                  isLastQuestion ? s.submit : s.next,
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.25, duration: 350.ms, curve: Curves.easeOutCubic)
            else
              FilledButton.icon(
                onPressed: isSpeaking ? null : onSubmit,
                icon: const Icon(Icons.send_rounded),
                label: Text(s.submit),
              ).animate().fadeIn(delay: 280.ms),

            const Gap(16),

            // ── Replay button (secondary, always visible) ────────────────
            if (!isAnswered)
              TextButton.icon(
                onPressed: isSpeaking ? null : onReplay,
                icon: const Icon(Icons.replay_rounded, size: 18),
                label: Text(s.replay),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.onSurfaceVariant,
                ),
              ).animate().fadeIn(delay: 350.ms),

            const Gap(40),
          ],
        ),
      ),
    );
  }
}

// ── Language Badge ─────────────────────────────────────────────────────────

class _LanguageBadge extends StatelessWidget {
  const _LanguageBadge({required this.language, required this.theme});

  final QuizLanguage language;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.language_rounded,
            size: 14,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const Gap(6),
          Text(
            language.displayName,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
