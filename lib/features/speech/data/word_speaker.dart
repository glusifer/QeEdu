import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';

/// How saying a text ended. WordSpeaker.kt sends these names.
enum SpeechOutcome {
  /// Said to the end.
  done,

  /// Said, but the phone has only another English voice, such as American.
  otherAccent,

  /// Cut off: by the next text, by the learner, or by leaving the card.
  stopped,

  /// The phone has no voice for the language that it can use now.
  noVoice,

  /// The media volume is at zero, so nothing was said.
  muted,
  failed,
}

/// Says words and reads questions with the phone's own voices.
class WordSpeaker {
  static const _channel = MethodChannel('qe_edu/speech');

  /// Some phones never report the end. Slow voices need about a tenth of a
  /// second for a letter.
  static Duration _patience(String text) =>
      Duration(seconds: 15, milliseconds: 200 * text.length);

  /// Completes when [text] has been said in [language], a BCP-47 tag. A text
  /// that is still being said is cut off.
  Future<SpeechOutcome> speak(String text, String language) async {
    try {
      final outcome = await _channel
          .invokeMethod<String>('speak', {'text': text, 'language': language})
          .timeout(_patience(text));
      return SpeechOutcome.values.byName(outcome!);
    } catch (e) {
      debugPrint('[Speech] "$text" was not said: $e');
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

/// The language a pack is written in, as its metadata says.
final packLanguageProvider = FutureProvider.autoDispose.family<String?, int>(
  (ref, packId) => ref.watch(dbProvider).packsDao.getLanguage(packId),
);
