import 'dart:async';

import 'package:qe_edu/features/speech/data/word_speaker.dart';

/// Stands in for the phone's voices. A text lasts until [end].
class FakeSpeaker implements WordSpeaker {
  final said = <String>[];
  final languages = <String>[];
  int stops = 0;
  int settingsOpened = 0;
  Completer<SpeechOutcome>? _word;

  void end([SpeechOutcome outcome = SpeechOutcome.done]) {
    _word?.complete(outcome);
    _word = null;
  }

  @override
  Future<SpeechOutcome> speak(String text, String language) {
    end(SpeechOutcome.stopped);
    said.add(text);
    languages.add(language);
    return (_word = Completer()).future;
  }

  @override
  Future<void> stop() async {
    stops++;
    end(SpeechOutcome.stopped);
  }

  @override
  Future<void> openVoiceSettings() async => settingsOpened++;
}
