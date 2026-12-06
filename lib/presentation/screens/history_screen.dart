// lib/presentation/screens/history_screen.dart
//
// Shows a chronological list of past quiz results.
// Users can view their progress over time and clear history.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:number_quest/core/theme/app_theme.dart';
import 'package:number_quest/core/utils/app_localizations.dart';
import 'package:number_quest/data/services/history_service.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';
import 'package:number_quest/presentation/widgets/app_widgets.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final historyAsync = ref.watch(historyProvider);
    final theme = Theme.of(context);

    return Directionality(
      textDirection: locale.textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.scoreHistory),
          actions: [
            historyAsync.when(
              data: (history) => history.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      tooltip: s.clearHistory,
                      onPressed: () => _confirmClear(context, ref, s),
                    ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ],
        ),
        body: historyAsync.when(
          data: (history) {
            if (history.isEmpty) {
              return EmptyState(
                icon: Icons.history_rounded,
                message: s.noHistory,
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: history.length,
              separatorBuilder: (_, __) => const Gap(10),
              itemBuilder: (ctx, index) {
                return _HistoryTile(
                  result: history[index],
                  delay: index * 60,
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
        ),
      ),
    );
  }

  void _confirmClear(BuildContext context, WidgetRef ref, S s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.clearHistory),
        content: Text(s.confirmClear),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.appColors.error,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(historyServiceProvider).clearHistory();
              ref.invalidate(historyProvider);
            },
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.result, required this.delay});

  final QuizResult result;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = result.scorePercent;
    final color = percent >= 0.8
        ? context.appColors.success
        : percent >= 0.5
            ? AppTheme.accentColor
            : context.appColors.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Score circle
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.12),
                border: Border.all(color: color, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '${(percent * 100).round()}%',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const Gap(16),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        result.scoreDisplay,
                        style: theme.textTheme.titleMedium,
                      ),
                      const Gap(8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          result.languageName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 11,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(2),
                  Text(
                    _formatDate(result.timestamp),
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay))
        .slideX(begin: 0.05, delay: Duration(milliseconds: delay));
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }
}
