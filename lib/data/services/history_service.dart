// lib/data/services/history_service.dart
//
// Persists quiz score summaries using SharedPreferences.
// Stores JSON list of QuizResult summaries (no full answer details).

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/domain/entities/quiz_entities.dart';

class HistoryService {
  /// Load all stored quiz results, newest first.
  Future<List<QuizResult>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(AppConstants.prefScoreHistory) ?? [];
    return jsonList
        .map((s) => QuizResult.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  /// Append a new result to history (keep max 50 entries).
  Future<void> saveResult(QuizResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(AppConstants.prefScoreHistory) ?? [];
    existing.add(jsonEncode(result.toJson()));

    // Keep only the last 50 results
    final trimmed =
        existing.length > 50 ? existing.sublist(existing.length - 50) : existing;

    await prefs.setStringList(AppConstants.prefScoreHistory, trimmed);
  }

  /// Wipe all history.
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefScoreHistory);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────

final historyServiceProvider = Provider<HistoryService>((ref) => HistoryService());

final historyProvider = FutureProvider<List<QuizResult>>((ref) async {
  final service = ref.watch(historyServiceProvider);
  return service.loadHistory();
});
