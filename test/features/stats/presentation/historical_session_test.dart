import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/db/tables.dart' show SessionRowState;
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/stats/presentation/historical_session_loader.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

import '../../../support/study_db.dart';

void main() {
  testWidgets('a past session shows its own accuracy, and no new level '
      '(O-06)', (tester) async {
    final db = memoryDb();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: MaterialApp(
          theme: QeTheme.lightTheme,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HistoricalSessionLoader(
            session: Session(
              id: 1,
              startedAt: 0,
              endedAt: 60000,
              mode: 'daily',
              // Three questions, ten answers: the wrong ones came back.
              plannedCount: 3,
              answeredCount: 10,
              correctCount: 8,
              xpEarned: 500,
              state: SessionRowState.finished.name,
              queueJson: '[]',
              singleRun: false,
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('80%'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // wrong answers
    expect(find.textContaining('Level'), findsNothing);
  });
}
