// lib/data/services/sound_service.dart
//
// Provides haptic + audio feedback for correct/incorrect answers.
// Uses Flutter's built-in HapticFeedback since we can't bundle audio
// assets without a real build environment. On a real device, flutter_tts
// can also speak short confirmation sounds.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SoundService {
  /// Play "correct answer" feedback — light haptic tap.
  Future<void> playCorrect() async {
    await HapticFeedback.lightImpact();
    // On real devices you can also use AudioPlayer to play a .mp3
    // e.g. await _audioPlayer.play(AssetSource('sounds/correct.mp3'));
  }

  /// Play "wrong answer" feedback — heavy haptic thud.
  Future<void> playIncorrect() async {
    await HapticFeedback.heavyImpact();
  }

  /// Gentle tap for navigation / button press.
  Future<void> playTap() async {
    await HapticFeedback.selectionClick();
  }

  /// Quiz complete celebration — medium impact.
  Future<void> playComplete() async {
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }
}

final soundServiceProvider = Provider<SoundService>((ref) => SoundService());
