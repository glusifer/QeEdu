import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/home/presentation/widgets/due_tiles.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

/// Layout at 200 % font size on a phone-width screen (Phase 4 device
/// screenshots, font_scale 2.0).
Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3; // 360 x 780 dp
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: qeLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: QeTheme.lightTheme,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 780),
          textScaler: TextScaler.linear(2),
        ),
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

bool _truncated(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text).didExceedMaxLines;

void main() {
  testWidgets('Home tiles show "Due now" in full', (tester) async {
    await _pump(
      tester,
      DueTiles(dueNow: 3, newAvailable: 5, weakCount: 1, onWeakTapped: () {}),
    );
    expect(_truncated(tester, find.text('Due now')), isFalse);
    // The tiles stay the same height when one label wraps.
    final heights = find
        .byType(QePanel)
        .evaluate()
        .map((e) => e.size!.height)
        .toSet();
    expect(heights, hasLength(1));
  });

  testWidgets('pack card keeps the count and the date apart', (tester) async {
    final pack = Pack(
      id: 1,
      packUid: 'p',
      title: 'Welcome to qeEdu',
      certification: '',
      version: 1,
      schemaVersion: 2,
      language: 'en',
      author: '',
      description: 'How spaced repetition works.',
      sourceFile: '',
      questionCount: 10,
      isArchived: false,
      isPaused: false,
      importedAt: DateTime(2026, 10, 14).millisecondsSinceEpoch,
      updatedAt: 0,
      overview: '',
    );
    await _pump(tester, PackCard(pack: pack, onTap: () {}));
    expect(tester.takeException(), isNull);
    final date = find.textContaining('Imported');
    expect(_truncated(tester, date), isFalse);
    expect(
      tester.getRect(find.text('10 Questions')).overlaps(tester.getRect(date)),
      isFalse,
    );
  });

  testWidgets('the option letter fits inside its circle', (tester) async {
    await _pump(
      tester,
      QeOptionTile(
        text: 'Option',
        label: 'A',
        isSelected: true,
        isRevealed: false,
        isCorrect: false,
        onTap: () {},
      ),
    );
    // The letter's natural height, not its (possibly squeezed) box.
    final letter = tester
        .renderObject<RenderParagraph>(find.text('A'))
        .getMaxIntrinsicHeight(double.infinity);
    final badge = tester.getSize(
      find.ancestor(of: find.text('A'), matching: find.byType(Container)).first,
    );
    expect(letter, lessThanOrEqualTo(badge.height));
  });
}
