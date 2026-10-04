// lib/presentation/screens/home_screen.dart
//
// The configuration screen where users set up their quiz session.
// Features clean card-based layout with animated transitions.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/core/theme/app_theme.dart';
import 'package:number_quest/core/utils/app_localizations.dart';
import 'package:number_quest/data/services/theme_service.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';
import 'package:number_quest/domain/providers/config_provider.dart';
import 'package:number_quest/domain/providers/quiz_provider.dart';
import 'package:number_quest/presentation/screens/quiz_screen.dart';
import 'package:number_quest/presentation/screens/history_screen.dart';
import 'package:number_quest/presentation/widgets/app_widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late TextEditingController _minController;
  late TextEditingController _maxController;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    final config = ref.read(configProvider);
    _minController = TextEditingController(text: config.minNumber.toString());
    _maxController = TextEditingController(text: config.maxNumber.toString());
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _onStartQuiz() {
    // Sync text fields to config state
    final min = int.tryParse(_minController.text.trim());
    final max = int.tryParse(_maxController.text.trim());

    if (min == null) {
      _showError(ref.read(stringsProvider).errorInvalidNumber);
      return;
    }
    if (max == null) {
      _showError(ref.read(stringsProvider).errorInvalidNumber);
      return;
    }

    ref.read(configProvider.notifier).setMinNumber(min);
    ref.read(configProvider.notifier).setMaxNumber(max);

    final config = ref.read(configProvider).copyWith(
          minNumber: min,
          maxNumber: max,
        );

    final s = ref.read(stringsProvider);
    final error = config.validate();
    if (error == 'min_gt_max') {
      _showError(s.errorMinGtMax);
      return;
    }
    if (error == 'range_too_small') {
      _showError(s.errorRangeTooSmall);
      return;
    }

    setState(() => _validationError = null);

    // Reset quiz state and navigate
    ref.read(quizProvider.notifier).reset();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => QuizScreen(config: config),
      ),
    );
  }

  void _showError(String message) {
    setState(() => _validationError = message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.appColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(configProvider);
    final s = ref.watch(stringsProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final isDark = themeMode == ThemeMode.dark;

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              // ── App Bar ──────────────────────────────────────────────────
              SliverAppBar(
                floating: true,
                expandedHeight: 0,
                backgroundColor: theme.scaffoldBackgroundColor,
                title: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            theme.colorScheme.primary,
                            theme.colorScheme.tertiary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.headphones_rounded,
                          color: Colors.white, size: 20),
                    ),
                    const Gap(10),
                    Text(s.appTitle, style: theme.appBarTheme.titleTextStyle),
                  ],
                ),
                actions: [
                  // Dark mode toggle
                  IconButton(
                    icon: Icon(isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded),
                    onPressed: () =>
                        ref.read(themeModeProvider.notifier).toggle(),
                    tooltip: 'Toggle theme',
                  ),
                  // History
                  IconButton(
                    icon: const Icon(Icons.history_rounded),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const HistoryScreen(),
                        ),
                      );
                    },
                    tooltip: s.scoreHistory,
                  ),
                ],
              ),

              // ── Content ──────────────────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const Gap(8),

                    // Hero subtitle
                    Text(
                      s.appSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Gap(24),

                    // ── App Language ─────────────────────────────────────
                    SectionCard(
                      title: s.appLanguage,
                      icon: Icons.translate_rounded,
                      child: ChipGroup<AppLocale>(
                        items: AppLocale.values,
                        selected: locale,
                        labelBuilder: (l) => l.displayName,
                        onSelected: (l) =>
                            ref.read(localeProvider.notifier).setLocale(l),
                      ),
                    ).animate().fadeIn(delay: 50.ms).slideY(begin: 0.1),

                    const Gap(12),

                    // ── Number Range ─────────────────────────────────────
                    SectionCard(
                      title: s.configTitle,
                      icon: Icons.tune_rounded,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: NumberTextField(
                                  controller: _minController,
                                  label: s.minNumber,
                                  onSubmitted: (_) => _onStartQuiz(),
                                ),
                              ),
                              const Gap(12),
                              Expanded(
                                child: NumberTextField(
                                  controller: _maxController,
                                  label: s.maxNumber,
                                  onSubmitted: (_) => _onStartQuiz(),
                                ),
                              ),
                            ],
                          ),
                          if (_validationError != null) ...[
                            const Gap(8),
                            Text(
                              _validationError!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: context.appColors.error,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

                    const Gap(12),

                    // ── Question Count ───────────────────────────────────
                    SectionCard(
                      title: s.questionCount,
                      icon: Icons.format_list_numbered_rounded,
                      child: ChipGroup<int>(
                        items: AppConstants.questionCountOptions,
                        selected: config.questionCount,
                        labelBuilder: (n) => n.toString(),
                        onSelected: (n) =>
                            ref.read(configProvider.notifier).setQuestionCount(n),
                      ),
                    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),

                    const Gap(12),

                    // ── Quiz Language ────────────────────────────────────
                    SectionCard(
                      title: s.quizLanguage,
                      icon: Icons.language_rounded,
                      child: ChipGroup<QuizLanguage>(
                        items: QuizLanguage.values,
                        selected: config.language,
                        labelBuilder: (l) => l.displayName,
                        onSelected: (l) =>
                            ref.read(configProvider.notifier).setLanguage(l),
                      ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

                    const Gap(12),

                    // ── Speech Speed ─────────────────────────────────────
                    SectionCard(
                      title: s.speechSpeed,
                      icon: Icons.speed_rounded,
                      child: ChipGroup<SpeechSpeed>(
                        items: SpeechSpeed.values,
                        selected: config.speed,
                        labelBuilder: (sp) {
                          switch (sp) {
                            case SpeechSpeed.slow:
                              return s.slow;
                            case SpeechSpeed.normal:
                              return s.normal;
                            case SpeechSpeed.fast:
                              return s.fast;
                          }
                        },
                        onSelected: (sp) =>
                            ref.read(configProvider.notifier).setSpeed(sp),
                      ),
                    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1),

                    const Gap(32),

                    // ── Start Button ─────────────────────────────────────
                    FilledButton.icon(
                      onPressed: _onStartQuiz,
                      icon: const Icon(Icons.play_arrow_rounded, size: 24),
                      label: Text(s.startQuiz),
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .slideY(begin: 0.2),

                    const Gap(32),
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
