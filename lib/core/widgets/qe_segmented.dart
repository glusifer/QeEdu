import 'package:material_ui/material_ui.dart';

import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';
import '../utils/large_text.dart';

class QeSegmented<T> extends StatelessWidget {
  final Set<T> selected;
  final ValueChanged<Set<T>> onSelectionChanged;
  final List<ButtonSegment<T>> segments;

  const QeSegmented({
    super.key,
    required this.selected,
    required this.onSelectionChanged,
    required this.segments,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      // With large text the labels need the room of the icons.
      segments: context.hasLargeText
          ? [
              for (final s in segments)
                ButtonSegment(value: s.value, label: s.label ?? s.icon),
            ]
          : segments,
      showSelectedIcon: !context.hasLargeText,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      style: SegmentedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: QeBorderRadius.round),
        selectedBackgroundColor: context.qeColors.qePanelPressed,
      ),
    );
  }
}
