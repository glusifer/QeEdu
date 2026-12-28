import 'package:material_ui/material_ui.dart';

class HighlightTextBuilder {
  static TextSpan build(
    String textWithB,
    BuildContext context, {
    TextStyle? baseStyle,
  }) {
    final defaultStyle = baseStyle ?? DefaultTextStyle.of(context).style;
    final highlightStyle = defaultStyle.copyWith(
      backgroundColor: Theme.of(
        context,
      ).colorScheme.primary.withValues(alpha: 0.3),
      fontWeight: FontWeight.bold,
      color: Theme.of(context).colorScheme.onSurface,
    );

    final spans = <TextSpan>[];

    // FTS5 BM25 snippet uses <b>...</b>
    // We split by <b> and </b>
    int cursor = 0;
    while (true) {
      final startIndex = textWithB.indexOf('<b>', cursor);
      if (startIndex == -1) {
        // No more highlights, add the rest
        spans.add(
          TextSpan(text: textWithB.substring(cursor), style: defaultStyle),
        );
        break;
      }

      // Add text before the highlight
      if (startIndex > cursor) {
        spans.add(
          TextSpan(
            text: textWithB.substring(cursor, startIndex),
            style: defaultStyle,
          ),
        );
      }

      final endIndex = textWithB.indexOf('</b>', startIndex + 3);
      if (endIndex == -1) {
        // Malformed, just add the rest and break
        spans.add(
          TextSpan(text: textWithB.substring(startIndex), style: defaultStyle),
        );
        break;
      }

      // Add highlighted text
      spans.add(
        TextSpan(
          text: textWithB.substring(startIndex + 3, endIndex),
          style: highlightStyle,
        ),
      );

      cursor = endIndex + 4;
    }

    return TextSpan(children: spans);
  }
}
