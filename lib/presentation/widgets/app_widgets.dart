// lib/presentation/widgets/app_widgets.dart
//
// Shared, reusable UI components used across multiple screens.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/core/theme/app_theme.dart';

// ── Section Card ──────────────────────────────────────────────────────────

/// A card container with a title and content area.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.padding,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: theme.colorScheme.primary),
                  const Gap(8),
                ],
                Text(title, style: theme.textTheme.titleMedium),
              ],
            ),
            const Gap(16),
            child,
          ],
        ),
      ),
    );
  }
}

// ── Selection Chip Group ──────────────────────────────────────────────────

/// A horizontal row of selectable chips.
class ChipGroup<T> extends StatelessWidget {
  const ChipGroup({
    super.key,
    required this.items,
    required this.selected,
    required this.labelBuilder,
    required this.onSelected,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelBuilder;
  final void Function(T) onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selected;
        return GestureDetector(
          onTap: () => onSelected(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : context.appColors.cardBorder,
                width: 1.5,
              ),
            ),
            child: Text(
              labelBuilder(item),
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected
                    ? Colors.white
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight:
                    isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Number Input Field ─────────────────────────────────────────────────────

/// Styled text field for typing numbers, with error display.
class NumberTextField extends StatelessWidget {
  const NumberTextField({
    super.key,
    required this.controller,
    required this.label,
    this.errorText,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.textAlign = TextAlign.start,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;
  final void Function(String)? onSubmitted;
  final bool autofocus;
  final bool enabled;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      textAlign: textAlign,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9\-]')),
      ],
      onSubmitted: onSubmitted,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
      ),
    );
  }
}

// ── Progress Bar ──────────────────────────────────────────────────────────

/// Animated quiz progress indicator with question counter.
class QuizProgressBar extends StatelessWidget {
  const QuizProgressBar({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = total == 0 ? 0.0 : current / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$label $current / $total',
              style: theme.textTheme.bodyMedium,
            ),
            Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const Gap(8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Score Badge ──────────────────────────────────────────────────────────

/// Big animated score display for results screen.
class ScoreBadge extends StatelessWidget {
  const ScoreBadge({
    super.key,
    required this.correct,
    required this.total,
  });

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = total == 0 ? 0.0 : correct / total;
    final color = _scoreColor(percent, context);

    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.12),
        border: Border.all(color: color, width: 4),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$correct',
            style: theme.textTheme.displayMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          Container(
            width: 40,
            height: 2,
            color: color.withOpacity(0.4),
          ),
          const Gap(4),
          Text(
            '$total',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: color.withOpacity(0.7),
            ),
          ),
        ],
      ),
    )
        .animate()
        .scale(
          begin: const Offset(0.5, 0.5),
          duration: 600.ms,
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: 300.ms);
  }

  Color _scoreColor(double percent, BuildContext context) {
    if (percent >= 0.8) return context.appColors.success;
    if (percent >= 0.5) return AppTheme.accentColor;
    return context.appColors.error;
  }
}

// ── Speak Button ──────────────────────────────────────────────────────────

/// Large animated button to trigger/replay TTS.
class SpeakButton extends StatelessWidget {
  const SpeakButton({
    super.key,
    required this.onTap,
    required this.isSpeaking,
    required this.label,
  });

  final VoidCallback onTap;
  final bool isSpeaking;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: isSpeaking ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSpeaking
              ? theme.colorScheme.primary.withOpacity(0.15)
              : theme.colorScheme.primary,
          boxShadow: isSpeaking
              ? [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 4,
                  )
                ]
              : [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ],
        ),
        child: isSpeaking
            ? _PulsatingWave(color: theme.colorScheme.primary)
            : Icon(
                Icons.volume_up_rounded,
                size: 48,
                color: Colors.white,
              ),
      ),
    );
  }
}

class _PulsatingWave extends StatefulWidget {
  const _PulsatingWave({required this.color});
  final Color color;

  @override
  State<_PulsatingWave> createState() => _PulsatingWaveState();
}

class _PulsatingWaveState extends State<_PulsatingWave>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            final delay = i * 0.25;
            final heightVal = (Curves.easeInOut.transform(
                      ((_controller.value + delay) % 1.0),
                    ) *
                    32) +
                8;
            return Container(
              width: 5,
              height: heightVal,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        );
      },
    );
  }
}

// ── Feedback Banner ───────────────────────────────────────────────────────

/// Shows correct/incorrect feedback with animation.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.isCorrect,
    required this.correctNumber,
    required this.correctLabel,
    required this.incorrectLabel,
  });

  final bool isCorrect;
  final int correctNumber;
  final String correctLabel;
  final String incorrectLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final bgColor =
        isCorrect ? colors.successSurface : colors.errorSurface;
    final fgColor = isCorrect ? colors.success : colors.error;
    final icon = isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded;
    final label = isCorrect ? correctLabel : '$incorrectLabel: $correctNumber';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: fgColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: fgColor, size: 28),
          const Gap(12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: fgColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    )
        .animate()
        .slideY(begin: 0.3, duration: 300.ms, curve: Curves.easeOutCubic)
        .fadeIn(duration: 200.ms);
  }
}

// ── Empty State ───────────────────────────────────────────────────────────

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
  });

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const Gap(16),
          Text(
            message,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
