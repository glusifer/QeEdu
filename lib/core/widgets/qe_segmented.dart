import 'package:flutter/material.dart';
import '../theme/qe_theme.dart';
import '../theme/qe_tokens.dart';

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
      segments: segments,
      selected: selected,
      onSelectionChanged: onSelectionChanged,
      style: SegmentedButton.styleFrom(
        shape: const RoundedRectangleBorder(
          borderRadius: QeBorderRadius.small,
        ),
        selectedBackgroundColor: context.qeColors.qePanelPressed,
      ),
    );
  }
}
