// lib/domain/providers/config_provider.dart
//
// Manages user's quiz configuration selections on the Home screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_quest/core/constants/app_constants.dart';
import 'package:number_quest/domain/entities/quiz_config.dart';

class ConfigNotifier extends StateNotifier<QuizConfig> {
  ConfigNotifier() : super(QuizConfig.defaults());

  void setMinNumber(int value) {
    state = state.copyWith(minNumber: value);
  }

  void setMaxNumber(int value) {
    state = state.copyWith(maxNumber: value);
  }

  void setQuestionCount(int value) {
    state = state.copyWith(questionCount: value);
  }

  void setLanguage(QuizLanguage lang) {
    state = state.copyWith(language: lang);
  }

  void setSpeed(SpeechSpeed speed) {
    state = state.copyWith(speed: speed);
  }

  void reset() {
    state = QuizConfig.defaults();
  }
}

final configProvider = StateNotifierProvider<ConfigNotifier, QuizConfig>(
  (ref) => ConfigNotifier(),
);
