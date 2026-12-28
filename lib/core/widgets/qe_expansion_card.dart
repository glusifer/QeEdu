import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';
import 'qe_panel.dart';

class QeExpansionCard extends StatefulWidget {
  final String title;
  final Widget child;
  final bool initiallyExpanded;

  const QeExpansionCard({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
  });

  @override
  State<QeExpansionCard> createState() => _QeExpansionCardState();
}

class _QeExpansionCardState extends State<QeExpansionCard> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return QePanel(
      padding: EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: _isExpanded
                ? const BorderRadius.vertical(top: QeRadii.rLg)
                : QeBorderRadius.lg,
            child: Padding(
              padding: const EdgeInsets.all(QeSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: QeSpace.lg,
                end: QeSpace.lg,
                bottom: QeSpace.lg,
              ),
              child: widget.child,
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: QeDurations.fast, // 200 ms
          ),
        ],
      ),
    );
  }
}
