import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/speech/data/word_speaker.dart';

/// A button for each of [words] that says it. Takes no space without words.
class WordSounds extends ConsumerStatefulWidget {
  const WordSounds({super.key, required this.words, this.onListening});

  final List<String> words;

  /// Called with true when a word starts and with false when it ends.
  final ValueChanged<bool>? onListening;

  @override
  ConsumerState<WordSounds> createState() => _WordSoundsState();
}

class _WordSoundsState extends ConsumerState<WordSounds> {
  late final _speaker = ref.read(wordSpeakerProvider);

  /// The word being said.
  String? _current;
  int _turn = 0;

  /// What the learner has to know about the last word. Shown here and not in a
  /// snack bar, which the question preview would cover.
  SpeechOutcome? _notice;

  @override
  void didUpdateWidget(WordSounds oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The question was changed while its preview is open.
    if (_current != null && !widget.words.contains(_current)) {
      unawaited(_speaker.stop());
    }
  }

  @override
  void dispose() {
    if (_current != null) unawaited(_speaker.stop());
    super.dispose();
  }

  Future<void> _say(String word) async {
    final turn = ++_turn;
    setState(() {
      _current = word;
      _notice = null;
    });
    widget.onListening?.call(true);
    final outcome = await _speaker.speak(word);
    // Another word of this card has taken over, and reports its own end.
    if (!mounted || turn != _turn) return;
    widget.onListening?.call(false);
    final told = ref.read(otherAccentToldProvider.notifier);
    setState(() {
      _current = null;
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
    if (widget.words.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: QeSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: QeSpace.sm,
            children: [for (final word in widget.words) _button(word)],
          ),
          if (_notice case final notice?) _Notice(notice, _speaker),
        ],
      ),
    );
  }

  Widget _button(String word) {
    final speaking = word == _current;
    return Semantics(
      button: true,
      label: context.l10n.listenToWord(word),
      onTap: () => unawaited(_say(word)),
      excludeSemantics: true,
      child: FilledButton.tonalIcon(
        onPressed: () => unawaited(_say(word)),
        icon: Icon(speaking ? Icons.graphic_eq : Icons.volume_up, size: 20),
        // Always English, also in the Arabic app.
        label: Text(word, textDirection: TextDirection.ltr),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.outcome, this.speaker);

  final SpeechOutcome outcome;
  final WordSpeaker speaker;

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
            SpeechOutcome.noVoice => l10n.noEnglishVoice,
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
