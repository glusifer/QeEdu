import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How saying a word ended. WordSpeaker.kt sends these names.
enum SpeechOutcome {
  /// Said by a British voice.
  done,

  /// Said, but the phone has only another English voice, such as American.
  otherAccent,

  /// Cut off by the next word, or by leaving the card.
  stopped,

  /// The phone has no English voice it can use now.
  noVoice,

  /// The media volume is at zero, so nothing was said.
  muted,
  failed,
}

/// Says English words with the phone's own voices, British if it has one.
class WordSpeaker {
  static const _channel = MethodChannel('qe_edu/speech');

  /// Some phones never report the end.
  static const _patience = Duration(seconds: 15);

  /// Completes when the word has been said. A word that is still being said is
  /// cut off.
  Future<SpeechOutcome> speak(String word) async {
    try {
      final outcome = await _channel
          .invokeMethod<String>('speak', word)
          .timeout(_patience);
      return SpeechOutcome.values.byName(outcome!);
    } catch (e) {
      debugPrint('[Speech] "$word" was not said: $e');
      return SpeechOutcome.failed;
    }
  }

  Future<void> stop() => _tell('stop');

  /// Opens the phone's page for installing and choosing voices.
  Future<void> openVoiceSettings() => _tell('openVoiceSettings');

  Future<void> _tell(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } catch (e) {
      debugPrint('[Speech] $method failed: $e');
    }
  }
}

final wordSpeakerProvider = Provider<WordSpeaker>((ref) => WordSpeaker());

/// Whether the learner already knows that this phone has no British voice.
/// Once each time the app runs is enough.
final otherAccentToldProvider = StateProvider<bool>((ref) => false);
