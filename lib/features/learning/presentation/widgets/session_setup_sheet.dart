import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class SessionSetupSheet extends ConsumerStatefulWidget {
  final String mode; // 'weak' or 'custom'
  final int? packId;
  final int? topicId;
  final int? maxAvailable;

  const SessionSetupSheet({
    super.key,
    required this.mode,
    this.packId,
    this.topicId,
    this.maxAvailable,
  });

  @override
  ConsumerState<SessionSetupSheet> createState() => _SessionSetupSheetState();
}

class _SessionSetupSheetState extends ConsumerState<SessionSetupSheet> {
  late int _sessionSize;
  bool _includeNew = true;
  bool _disableSrsRepeats = false;

  @override
  void initState() {
    super.initState();
    _sessionSize = min(ref.read(settingsServiceProvider).sessionSize, _max);
  }

  int get _max => switch (widget.maxAvailable) {
    final available? when available > 0 => available,
    _ => 100,
  };

  /// Goes to the next multiple of five, or to the end (O-18).
  void _change(int direction) => setState(() {
    final fives = direction > 0
        ? _sessionSize ~/ 5 + 1
        : (_sessionSize - 1) ~/ 5;
    _sessionSize = (fives * 5).clamp(1, _max);
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final String title = widget.mode == 'weak'
        ? context.l10n.weakPractice
        : context.l10n.customPractice;
    final String scopeText = widget.mode == 'weak'
        ? context.l10n.allWeakQuestions
        : context.l10n.selectedPackTopic;

    return SafeArea(
      // Scrolls when large text or a phone held sideways leaves too little room.
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.only(
          start: 24,
          end: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              context.l10n.sessionScope(scopeText),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.sessionSize,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.fewerQuestions,
                  onPressed: _sessionSize > 1 ? () => _change(-1) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_sessionSize', style: theme.textTheme.titleMedium),
                IconButton(
                  tooltip: context.l10n.moreQuestions,
                  onPressed: _sessionSize < _max ? () => _change(1) : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (widget.mode == 'custom') ...[
              const SizedBox(height: 16),
              SwitchListTile(
                title: Text(context.l10n.includeNewQuestions),
                value: _includeNew,
                onChanged: (val) => setState(() => _includeNew = val),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: Text(context.l10n.singleRunNoRepeats),
                subtitle: Text(context.l10n.singleRunNoRepeatsDescription),
                value: _disableSrsRepeats,
                onChanged: (val) => setState(() => _disableSrsRepeats = val),
                contentPadding: EdgeInsets.zero,
              ),
            ],
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () {
                // Pop the sheet and push session with parameters
                context.pop();
                context.push(
                  '/session',
                  extra: {
                    'mode': widget.mode,
                    'limit': _sessionSize,
                    'packId': widget.packId,
                    'topicId': widget.topicId,
                    'includeNew': _includeNew,
                    'disableSrsRepeats': _disableSrsRepeats,
                  },
                );
              },
              child: Text(context.l10n.startPractice),
            ),
          ],
        ),
      ),
    );
  }
}
