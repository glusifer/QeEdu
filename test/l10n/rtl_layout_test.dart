import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/library/presentation/widgets/pack_card.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

/// Arabic (RTL) layout details from the Phase 4 device screenshots.
Widget _arabic(Widget child) => MaterialApp(
  locale: const Locale('ar'),
  localizationsDelegates: qeLocalizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: QeTheme.lightTheme,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('an English pack description stays left-to-right', (
    tester,
  ) async {
    const pack = Pack(
      id: 1,
      packUid: 'p',
      title: 'Spaced repetition basics',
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
      importedAt: 0,
      updatedAt: 0,
      overview: '',
    );
    await tester.pumpWidget(_arabic(PackCard(pack: pack, onTap: () {})));
    await tester.pumpAndSettle();
    for (final text in [pack.title, pack.description]) {
      final widget = tester.widget<Text>(find.text(text));
      expect(widget.textDirection, TextDirection.ltr, reason: text);
      // ...but still starts at the UI's start edge (the right), not against
      // the version badge ("v1Welcome to qeEdu").
      expect(widget.textAlign, TextAlign.right, reason: text);
    }
  });

  testWidgets('the answer icon keeps a gap from the option text', (
    tester,
  ) async {
    await tester.pumpWidget(
      _arabic(
        QeOptionTile(
          text: 'lecture.',
          isSelected: true,
          isRevealed: true,
          isCorrect: false,
          onTap: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    final icon = tester.getRect(find.byIcon(Icons.cancel));
    final column = tester.getRect(
      find.ancestor(of: find.text('lecture.'), matching: find.byType(Column)),
    );
    // RTL: the icon sits to the left of the text column.
    expect(column.left - icon.right, greaterThanOrEqualTo(8));
  });

  test('Arabic never starts a word with ".qebackup"', () {
    // A leading dot is direction-neutral and lands at the wrong end in RTL
    // (".qebackup" showed as "qebackup."), so Arabic names the extension
    // without it.
    final ar =
        jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync())
            as Map<String, dynamic>;
    for (final entry in ar.entries) {
      final v = entry.value;
      if (v is String) {
        expect(v, isNot(contains('.qebackup')), reason: entry.key);
      }
    }
  });

  testWidgets('gained XP and days keep their plus sign in front', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('ar'));
    for (final text in [
      l10n.xpEarnedToday(484),
      l10n.xpGainedBadge(484),
      for (final days in [1, 2, 3, 11, 100]) l10n.inDaysShort(days),
    ]) {
      final plus = text.indexOf('+');
      await tester.pumpWidget(_arabic(Text(text)));
      final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
      double left(int offset) => paragraph
          .getBoxesForSelection(
            TextSelection(baseOffset: offset, extentOffset: offset + 1),
          )
          .single
          .left;
      expect(left(plus), lessThan(left(plus + 1)), reason: text);
    }
  });

  testWidgets('a long pack title stays readable at 200 % text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const title = '2000 English words in pictures';
    const pack = Pack(
      id: 1,
      packUid: 'p',
      title: title,
      certification: '',
      version: 1,
      schemaVersion: 2,
      language: 'en',
      author: '',
      description: '',
      sourceFile: '',
      questionCount: 10,
      isArchived: false,
      isPaused: false,
      importedAt: 0,
      updatedAt: 0,
      overview: '',
    );
    await tester.pumpWidget(_arabic(PackCard(pack: pack, onTap: () {})));
    // All of it, the last word too.
    expect(
      tester.renderObject<RenderParagraph>(find.text(title)).didExceedMaxLines,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });
}
