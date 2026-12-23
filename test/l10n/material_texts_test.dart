import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

/// Date and time pickers take their buttons from the Material package, not
/// from the ARB files. With the wrong delegate they fall back to English.
void main() {
  const cancel = {
    'en': 'Cancel',
    'es': 'Cancelar',
    'ru': 'Отмена',
    'ar': 'الإلغاء',
    'de': 'Abbrechen',
  };

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('picker buttons are translated: $locale', (tester) async {
      late MaterialLocalizations texts;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: qeLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              texts = MaterialLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(texts.cancelButtonLabel, cancel[locale.languageCode]);
    });
  }
}
