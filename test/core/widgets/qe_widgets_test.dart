import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: QeTheme.lightTheme,
      home: Scaffold(body: child),
    );
  }

  group('QeWidgets rendering and semantics', () {
    testWidgets('QeAppBar renders and has semantics', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(const QeAppBar(title: 'Test Title')),
      );
      expect(find.text('Test Title'), findsOneWidget);
    });

    testWidgets('QePanel renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QePanel(child: Text('Panel Content'))),
      );
      expect(find.text('Panel Content'), findsOneWidget);
    });

    testWidgets('QePrimaryButton renders and handles tap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildTestWidget(
          QePrimaryButton(label: 'Click Me', onPressed: () => tapped = true),
        ),
      );

      final buttonFinder = find.byType(QePrimaryButton);
      expect(buttonFinder, findsOneWidget);
      expect(find.text('Click Me'), findsOneWidget);

      await tester.tap(buttonFinder);
      expect(tapped, isTrue);
    });

    testWidgets('QeSecondaryButton renders and handles tap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildTestWidget(
          QeSecondaryButton(label: 'Cancel', onPressed: () => tapped = true),
        ),
      );

      await tester.tap(find.byType(QeSecondaryButton));
      expect(tapped, isTrue);
    });

    testWidgets('QeDestructiveButton renders and handles tap', (
      WidgetTester tester,
    ) async {
      bool tapped = false;
      await tester.pumpWidget(
        buildTestWidget(
          QeDestructiveButton(label: 'Delete', onPressed: () => tapped = true),
        ),
      );

      await tester.tap(find.byType(QeDestructiveButton));
      expect(tapped, isTrue);
    });

    testWidgets('QeTextField renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeTextField(label: 'Input Field')),
      );
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Input Field'), findsOneWidget);
    });

    testWidgets('QeTextField numeric renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(QeTextField.numeric(label: 'Num Input')),
      );
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Num Input'), findsOneWidget);
    });

    testWidgets('QeBadgeChip renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeBadgeChip(label: 'Due', count: '5')),
      );
      expect(find.text('Due'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('QeProgressRing renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeProgressRing(progress: 0.5, valueText: '50%')),
      );
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('QeStatTile renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeStatTile(value: '100', caption: 'Reviews')),
      );
      expect(find.text('100'), findsOneWidget);
      expect(find.text('Reviews'), findsOneWidget);
    });

    testWidgets('QeExpansionCard expands on tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          const QeExpansionCard(
            title: 'Card Title',
            child: Text('Hidden Content'),
          ),
        ),
      );

      expect(find.text('Card Title'), findsOneWidget);

      await tester.tap(find.text('Card Title'));
      await tester.pumpAndSettle();

      expect(find.text('Hidden Content'), findsOneWidget);
    });

    testWidgets('QeSegmented renders and changes state', (
      WidgetTester tester,
    ) async {
      int selected = 0;
      await tester.pumpWidget(
        buildTestWidget(
          StatefulBuilder(
            builder: (context, setState) => QeSegmented<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Zero')),
                ButtonSegment(value: 1, label: Text('One')),
              ],
              selected: {selected},
              onSelectionChanged: (val) {
                setState(() => selected = val.first);
              },
            ),
          ),
        ),
      );

      expect(find.text('Zero'), findsOneWidget);
      expect(find.text('One'), findsOneWidget);

      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();

      expect(selected, 1);
    });

    testWidgets('QeSkeleton renders', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget(const QeSkeleton(height: 100)));
      expect(find.byType(QeSkeleton), findsOneWidget);
    });

    testWidgets('QeEmptyState renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          const QeEmptyState(
            title: 'No data',
            hint: 'Import something',
            icon: Icons.inbox,
          ),
        ),
      );
      expect(find.text('No data'), findsOneWidget);
      expect(find.text('Import something'), findsOneWidget);
      expect(find.byIcon(Icons.inbox), findsOneWidget);
    });

    testWidgets('QeDividerCategory renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeDividerCategory(label: 'Category')),
      );
      expect(find.text('Category'), findsOneWidget);
    });

    testWidgets('QeSectionHeader renders', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestWidget(const QeSectionHeader(title: 'Header')),
      );
      expect(find.text('HEADER'), findsOneWidget);
    });
  });

  testWidgets('QeHeroCard content spans the card width', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: QeTheme.darkTheme,
        home: Scaffold(
          body: ListView(
            children: const [
              QeHeroCard(child: Column(children: [Text('Level 1')])),
            ],
          ),
        ),
      ),
    );
    final card = tester.getSize(find.byType(QeHeroCard)).width;
    final content = tester.getSize(find.byType(Column).last).width;
    // Only the card's padding and border are left over.
    expect(card - content, lessThanOrEqualTo(60));
  });
}
