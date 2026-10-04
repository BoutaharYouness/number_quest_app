// lib/data/services/tts_service.dart
//
// Wraps flutter_tts to provide a clean, testable interface.
// Handles language setup, speech rate, and playback lifecycle.

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:number_quest/core/constants/app_constants.dart';

/// Abstraction for TTS operations.
abstract class ITtsService {
  Future<void> initialize();
  Future<void> speak(String text, QuizLanguage language, SpeechSpeed speed);
  Future<void> stop();
  void setOnComplete(VoidCallback? callback);
  void dispose();
}

/// Concrete TTS service backed by flutter_tts.
class TtsService implements ITtsService {
  TtsService() : _tts = FlutterTts();

  final FlutterTts _tts;
  VoidCallback? _onComplete;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    // Listen for completion events
    _tts.setCompletionHandler(() {
      _onComplete?.call();
    });

    // iOS: use the compact audio session so TTS doesn't interrupt music
    await _tts.setSharedInstance(true);

    _initialized = true;
  }

  @override
  Future<void> speak(
    String text,
    QuizLanguage language,
    SpeechSpeed speed,
  ) async {
    await stop(); // Stop any ongoing speech first

    // Set language locale
    await _tts.setLanguage(language.ttsCode);

    // Set speech rate
    await _tts.setSpeechRate(speed.rate);

    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  void setOnComplete(VoidCallback? callback) {
    _onComplete = callback;
  }

  @override
  void dispose() {
    _tts.stop();
  }
}

/// Riverpod provider – single TTS instance for the whole app.
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  service.initialize();

  ref.onDispose(() => service.dispose());

  return service;
});

/// Tracks whether TTS is currently speaking.
final ttsSpeakingProvider = StateProvider<bool>((ref) => false);
