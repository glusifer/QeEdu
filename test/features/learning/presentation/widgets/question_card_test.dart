import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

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

Widget _card({required int position, bool isSaving = false}) => ProviderScope(
  child: MaterialApp(
    theme: QeTheme.lightTheme,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: QuestionCard(
          question: _question(),
          sessionId: 1,
          position: position,
          isRevealed: false,
          isSaving: isSaving,
          onReveal: (_, _) {},
          onNext: () {},
        ),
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
}
