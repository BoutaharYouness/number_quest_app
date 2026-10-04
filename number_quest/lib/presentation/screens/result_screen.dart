// lib/presentation/screens/result_screen.dart
//
// Displayed after the quiz completes. Shows:
//  - Animated score badge (correct / total)
//  - Grade message (Excellent / Good / Keep Practicing)
//  - Full answer breakdown list
//  - Restart and Back to Home buttons

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/core/theme/app_theme.dart';
import 'package:number_quest/core/utils/app_localizations.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';
import 'package:number_quest/domain/providers/quiz_provider.dart';
import 'package:number_quest/domain/providers/config_provider.dart';
import 'package:number_quest/presentation/screens/quiz_screen.dart';
import 'package:number_quest/presentation/widgets/app_widgets.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.answers,
  });

  final QuizResult result;
  final List<QuestionResult> answers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final percent = result.scorePercent;

    // Grade thresholds: ≥80% excellent, ≥50% good, else keep practicing
    final gradeMessage = percent >= 0.8
        ? s.excellent
        : percent >= 0.5
            ? s.good
            : s.keepPracticing;

    final gradeColor = percent >= 0.8
        ? context.appColors.success
        : percent >= 0.5
            ? AppTheme.accentColor
            : context.appColors.error;

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(s.quizComplete),
        ),
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Gap(28),

                    // ── Score Badge ─────────────────────────────────────
                    Center(
                      child: ScoreBadge(
                        correct: result.correctCount,
                        total: result.totalQuestions,
                      ),
                    ),

                    const Gap(24),

                    // ── Grade Message ────────────────────────────────────
                    Center(
                      child: Text(
                        gradeMessage,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: gradeColor,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 450.ms)
                          .slideY(begin: 0.2, duration: 400.ms),
                    ),

                    const Gap(10),

                    // ── Language + question count summary ────────────────
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _SummaryChip(
                            icon: Icons.language_rounded,
                            label: result.languageName,
                            theme: theme,
                          ),
                          const Gap(8),
                          _SummaryChip(
                            icon: Icons.quiz_rounded,
                            label:
                                '${result.totalQuestions} ${s.questions}',
                            theme: theme,
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 550.ms),

                    const Gap(36),

                    // ── Action Buttons ───────────────────────────────────
                    FilledButton.icon(
                      onPressed: () {
                        final config = ref.read(configProvider);
                        ref.read(quizProvider.notifier).reset();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(config: config),
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(s.restartQuiz),
                    ).animate().fadeIn(delay: 650.ms),

                    const Gap(12),

                    OutlinedButton.icon(
                      onPressed: () {
                        ref.read(quizProvider.notifier).reset();
                        // Pop back to root (home screen)
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      icon: const Icon(Icons.home_rounded),
                      label: Text(s.backHome),
                    ).animate().fadeIn(delay: 750.ms),

                    const Gap(36),

                    // ── Answer Breakdown ─────────────────────────────────
                    Row(
                      children: [
                        Icon(
                          Icons.format_list_bulleted_rounded,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        const Gap(8),
                        Text(
                          s.detailsTitle,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ],
                    ).animate().fadeIn(delay: 800.ms),

                    const Gap(14),

                    // Answer tiles with staggered entrance
                    ...answers.asMap().entries.map((entry) {
                      return _AnswerTile(
                        result: entry.value,
                        s: s,
                        animationDelay: 820 + (entry.key * 55),
                      );
                    }),

                    const Gap(40),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Summary Chip ───────────────────────────────────────────────────────────

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.icon,
    required this.label,
    required this.theme,
  });

  final IconData icon;
  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.onPrimaryContainer),
          const Gap(6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Answer Tile ────────────────────────────────────────────────────────────

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.result,
    required this.s,
    required this.animationDelay,
  });

  final QuestionResult result;
  final S s;
  final int animationDelay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final isCorrect = result.isCorrect;
    final bg = isCorrect ? colors.successSurface : colors.errorSurface;
    final fg = isCorrect ? colors.success : colors.error;
    final icon =
        isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fg.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Question number circle
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: fg.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '${result.questionIndex}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Gap(14),

          // Answer detail
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Spoken number row
                Row(
                  children: [
                    Text('${s.spoken}: ',
                        style: theme.textTheme.bodyMedium),
                    Text(
                      '${result.correctNumber}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Gap(3),
                // User answer row
                Row(
                  children: [
                    Text('${s.yourAnswerShort}: ',
                        style: theme.textTheme.bodyMedium),
                    Text(
                      result.userAnswer?.toString() ?? '—',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // Show correct answer inline when wrong
                    if (!isCorrect) ...[
                      const Gap(6),
                      Text(
                        '(✓ ${result.correctNumber})',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Status icon
          Icon(icon, color: fg, size: 26),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: animationDelay))
        .slideX(
          begin: 0.08,
          delay: Duration(milliseconds: animationDelay),
          duration: 320.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
