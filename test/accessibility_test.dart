import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/widgets/qe_stat_tile.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';

void main() {
  group('Accessibility Guidelines', () {
    Widget buildTestApp(Widget child) {
      return MaterialApp(
        theme: QeTheme.lightTheme,
        home: Scaffold(body: Center(child: child)),
      );
    }

    testWidgets('QeStatTile meets tap target and contrast guidelines', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestApp(
          const QeStatTile(
            value: '42',
            caption: 'Questions',
            icon: Icons.question_answer,
          ),
        ),
      );

      final labels = tester.allWidgets
          .whereType<Semantics>()
          .map((e) => e.properties.label)
          .toList();
      print('Semantics labels: $labels');

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      expect(find.bySemanticsLabel(RegExp(r'Questions: 42')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('QeOptionTile meets tap target and contrast guidelines', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(
        buildTestApp(
          QeOptionTile(
            text: 'Option A',
            semanticLabel: 'Option A of 4: Option A',
            isSelected: false,
            isRevealed: false,
            isCorrect: false,
            onTap: () {},
          ),
        ),
      );

      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      expect(
        find.bySemanticsLabel(RegExp(r'Option A of 4: Option A')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
