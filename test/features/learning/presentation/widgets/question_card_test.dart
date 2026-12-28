import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

import '../../../../support/pump_app.dart';

Question _question() => Question(
  id: 1,
  packId: 1,
  topicId: 1,
  questionUid: 'q-1',
  contentHash: 'h',
  qtype: 'multi',
  stem: 'Pick two',
  optionsJson: jsonEncode(['A1', 'B1', 'C1', 'D1']),
  correctJson: jsonEncode([0, 1]),
  explanation: '',
  reference: '',
  subtopic: '',
  difficulty: 0,
  tags: '',
  mediaJson: '',
  isActive: true,
);

Widget _card({
  required int position,
  bool isSaving = false,
  bool isRevealed = false,
  Locale? locale,
}) => ProviderScope(
  child: MaterialApp(
    theme: QeTheme.lightTheme,
    locale: locale,
    localizationsDelegates: qeLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: QuestionCard(
        question: _question(),
        sessionId: 1,
        position: position,
        isRevealed: isRevealed,
        isSaving: isSaving,
        onReveal: (_, _) {},
        onNext: () {},
      ),
    ),
  ),
);

void main() {
  testWidgets('re-asking the same question clears the old selection (F-14)', (
    tester,
  ) async {
    await tester.pumpWidget(_card(position: 3));
    await tester.tap(find.byType(QeOptionTile).first);
    await tester.pump();
    expect(
      tester
          .widgetList<QeOptionTile>(find.byType(QeOptionTile))
          .where((t) => t.isSelected),
      hasLength(1),
    );

    // Same question id, next queue position (re-queued right after itself).
    await tester.pumpWidget(_card(position: 4));
    expect(
      tester
          .widgetList<QeOptionTile>(find.byType(QeOptionTile))
          .where((t) => t.isSelected),
      isEmpty,
    );
  });

  testWidgets('Next shows a saving state while the answer is written (U-2)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _card(position: 0, isRevealed: true, isSaving: true),
    );
    await tester.pump();
    final next = find.widgetWithText(FilledButton, 'Saving…');
    expect(next, findsOneWidget);
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    expect(
      find.descendant(
        of: next,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
  });

  testWidgets('revealed options say which answer is correct (U-7)', (
    tester,
  ) async {
    await tester.pumpWidget(_card(position: 0, isRevealed: true));
    await tester.pump();
    // Both correct options of the multi-answer question are labelled.
    expect(find.text('Correct answer'), findsNWidgets(2));
  });

  testWidgets('a wrong pick is labelled as your answer (U-7)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: qeLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: QeTheme.lightTheme,
        home: Scaffold(
          body: QeOptionTile(
            text: 'Option',
            isSelected: true,
            isRevealed: true,
            isCorrect: false,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.text('Your answer'), findsOneWidget);
    expect(find.bySemanticsLabel('Option. Your answer'), findsOneWidget);
  });

  testWidgets('English pack text stays left-to-right in the Arabic UI', (
    tester,
  ) async {
    await tester.pumpWidget(_card(position: 0, locale: const Locale('ar')));
    await tester.pumpAndSettle();
    final stem = tester.widget<SelectableText>(find.byType(SelectableText));
    expect(stem.textDirection, TextDirection.ltr);
    final option = tester.widget<Text>(find.text('A1'));
    expect(option.textDirection, TextDirection.ltr);
  });

  testWidgets('Next stays in reach at 200 % text on a small phone (N-U4)', (
    tester,
  ) async {
    var next = 0;
    await pumpOnPhone(
      tester,
      Scaffold(
        body: QuestionCard(
          question: _question().copyWith(
            stem: 'Which record does the auditor need? ' * 6,
            explanation: 'The programme sets the scope. ' * 20,
          ),
          sessionId: 1,
          position: 1,
          isRevealed: true,
          onReveal: (_, _) {},
          onNext: () => next++,
        ),
      ),
      size: const Size(320, 568),
      textScale: 2,
    );
    await tester.pumpAndSettle();
    final button = find.widgetWithText(FilledButton, 'Next');
    expect(button.hitTestable(), findsOneWidget);
    await tester.tap(button);
    expect(next, 1);
    // The card scrolled far enough to show that there is an explanation.
    expect(find.text('Explanation').hitTestable(), findsOneWidget);
  });

  testWidgets('the options not chosen stay readable after the answer (O-15)', (
    tester,
  ) async {
    Color? colorOf(String option) =>
        tester.widget<Text>(find.text(option)).style?.color;
    await tester.pumpWidget(_card(position: 1));
    final before = colorOf('D1');
    await tester.pumpWidget(_card(position: 1, isRevealed: true));
    await tester.pumpAndSettle();
    expect(colorOf('D1'), before);
  });
}
