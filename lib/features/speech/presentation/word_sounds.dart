import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/content_direction.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/speech/data/word_speaker.dart';
import 'package:qe_edu/features/speech/domain/speech_language.dart';

/// A button for each of [words] that says it, and one that reads the
/// [question] aloud. Takes no space without either.
class WordSounds extends ConsumerStatefulWidget {
  const WordSounds({
    super.key,
    required this.packId,
    required this.words,
    this.question,
    this.isAnswered = false,
    this.onListening,
  });

  final int packId;
  final List<String> words;
  final String? question;

  /// Reading the question stops once this is true.
  final bool isAnswered;

  /// Called with true when a voice starts and with false when it ends.
  final ValueChanged<bool>? onListening;

  @override
  ConsumerState<WordSounds> createState() => _WordSoundsState();
}

class _WordSoundsState extends ConsumerState<WordSounds> {
  late final _speaker = ref.read(wordSpeakerProvider);

  /// The word or question being said.
  String? _current;
  int _turn = 0;

  /// What the learner has to know about the last one. Shown here and not in a
  /// snack bar, which the question preview would cover.
  SpeechOutcome? _notice;
  bool _isEnglish = true;

  @override
  void didUpdateWidget(WordSounds oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_current == null) return;
    // The question was changed while its preview is open.
    final isGone =
        _current != widget.question && !widget.words.contains(_current);
    final isAnsweredNow = widget.isAnswered && !oldWidget.isAnswered;
    if (isGone || (isAnsweredNow && _current == widget.question)) {
      unawaited(_speaker.stop());
    }
  }

  @override
  void dispose() {
    if (_current != null) unawaited(_speaker.stop());
    super.dispose();
  }

  Future<void> _say(String text) async {
    final turn = ++_turn;
    setState(() {
      _current = text;
      _notice = null;
    });
    widget.onListening?.call(true);
    final language = speechLanguage(
      text,
      ref.read(packLanguageProvider(widget.packId)).valueOrNull,
    );
    final outcome = await _speaker.speak(text, language);
    // Another button of this card has taken over, and reports its own end.
    if (!mounted || turn != _turn) return;
    widget.onListening?.call(false);
    final told = ref.read(otherAccentToldProvider.notifier);
    setState(() {
      _current = null;
      _isEnglish = language.startsWith('en');
      _notice = switch (outcome) {
        SpeechOutcome.done || SpeechOutcome.stopped => null,
        SpeechOutcome.otherAccent => told.state ? null : outcome,
        _ => outcome,
      };
    });
    if (outcome == SpeechOutcome.otherAccent) told.state = true;
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    if (widget.words.isEmpty && question == null) {
      return const SizedBox.shrink();
    }
    // Read here, so that it's known when a button is tapped.
    ref.watch(packLanguageProvider(widget.packId));
    return Padding(
      padding: const EdgeInsets.only(top: QeSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: QeSpace.sm,
            children: [
              for (final word in widget.words) _wordButton(word),
              if (question != null) _questionButton(question),
            ],
          ),
          if (_notice case final notice?)
            _Notice(notice, _speaker, isEnglish: _isEnglish),
        ],
      ),
    );
  }

  Widget _questionButton(String question) {
    final speaking = question == _current;
    // A long question can be stopped; a word is over by then.
    void press() => unawaited(speaking ? _speaker.stop() : _say(question));
    return FilledButton.tonalIcon(
      onPressed: press,
      icon: Icon(speaking ? Icons.stop : Icons.volume_up, size: 20),
      label: Text(speaking ? context.l10n.stopListening : context.l10n.listen),
    );
  }

  Widget _wordButton(String word) {
    final speaking = word == _current;
    return Semantics(
      button: true,
      label: context.l10n.listenToWord(word),
      onTap: () => unawaited(_say(word)),
      excludeSemantics: true,
      child: FilledButton.tonalIcon(
        onPressed: () => unawaited(_say(word)),
        icon: Icon(speaking ? Icons.graphic_eq : Icons.volume_up, size: 20),
        label: Text(word, textDirection: contentDirection(word)),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.outcome, this.speaker, {required this.isEnglish});

  final SpeechOutcome outcome;
  final WordSpeaker speaker;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final needsVoice =
        outcome == SpeechOutcome.noVoice ||
        outcome == SpeechOutcome.otherAccent;
    return Semantics(
      liveRegion: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(switch (outcome) {
            SpeechOutcome.noVoice when isEnglish => l10n.noEnglishVoice,
            SpeechOutcome.noVoice => l10n.noVoiceForLanguage,
            SpeechOutcome.otherAccent => l10n.noBritishVoice,
            SpeechOutcome.muted => l10n.mediaVolumeIsOff,
            _ => l10n.wordNotSaid,
          }, style: Theme.of(context).textTheme.bodySmall),
          if (needsVoice)
            TextButton(
              onPressed: () => unawaited(speaker.openVoiceSettings()),
              child: Text(l10n.voiceSettings),
            ),
        ],
      ),
    );
  }
}
