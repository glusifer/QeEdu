import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/gamification/domain/achievement_catalog.dart';
import 'package:qe_edu/features/gamification/presentation/achievement_text.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ru = lookupAppLocalizations(const Locale('ru'));

  test('English text matches the domain catalog', () {
    for (final d in AchievementCatalog.all) {
      expect(en.achievementName(d), d.name, reason: d.code);
      expect(en.achievementDescription(d), d.description, reason: d.code);
      expect(en.achievementGroup(d.group), d.group, reason: d.code);
    }
  });

  test('every catalog entry and group is translated', () {
    for (final d in AchievementCatalog.all) {
      expect(ru.achievementName(d), isNot(d.name), reason: d.code);
      expect(
        ru.achievementDescription(d),
        isNot(d.description),
        reason: d.code,
      );
      expect(ru.achievementGroup(d.group), isNot(d.group), reason: d.code);
    }
  });

  test('unknown codes and groups fall back to the English fields', () {
    const d = AchievementDef(
      code: 'unknown',
      name: 'Name',
      description: 'Desc',
      group: 'Other',
      target: 1,
    );
    expect(ru.achievementName(d), 'Name');
    expect(ru.achievementDescription(d), 'Desc');
    expect(ru.achievementGroup('Other'), 'Other');
  });
}
