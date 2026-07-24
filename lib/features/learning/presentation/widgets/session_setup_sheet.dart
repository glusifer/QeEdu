import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class SessionSetupSheet extends ConsumerStatefulWidget {
  final String mode; // 'weak' or 'custom'
  final int? packId;
  final int? topicId;

  const SessionSetupSheet({
    super.key,
    required this.mode,
    this.packId,
    this.topicId,
  });

  @override
  ConsumerState<SessionSetupSheet> createState() => _SessionSetupSheetState();
}

class _SessionSetupSheetState extends ConsumerState<SessionSetupSheet> {
  int _sessionSize = 20;
  bool _includeNew = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    String title = widget.mode == 'weak' ? 'Weak Practice' : 'Custom Practice';
    String scopeText = widget.mode == 'weak'
        ? 'All weak questions'
        : 'Selected pack/topic';

    return SafeArea(
      child: Padding(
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
            Text('Scope: $scopeText', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Session Size',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _sessionSize > 5
                      ? () => setState(() => _sessionSize -= 5)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_sessionSize', style: theme.textTheme.titleMedium),
                IconButton(
                  onPressed: _sessionSize < 100
                      ? () => setState(() => _sessionSize += 5)
                      : null,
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
