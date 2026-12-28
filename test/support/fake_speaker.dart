import 'dart:async';

import 'package:qe_edu/features/speech/data/word_speaker.dart';

/// Stands in for the phone's voices. A word lasts until [end].
class FakeSpeaker implements WordSpeaker {
  final said = <String>[];
  int stops = 0;
  int settingsOpened = 0;
  Completer<SpeechOutcome>? _word;

  void end([SpeechOutcome outcome = SpeechOutcome.done]) {
    _word?.complete(outcome);
    _word = null;
  }

  @override
  Future<SpeechOutcome> speak(String word) {
    end(SpeechOutcome.stopped);
    said.add(word);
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
