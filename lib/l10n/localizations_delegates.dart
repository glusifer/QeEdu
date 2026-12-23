import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

/// The app's texts plus the built-in texts of the Material widgets.
///
/// Use this instead of [AppLocalizations.localizationsDelegates]. On Flutter
/// 3.50.0 the generated list still points at the Material library inside the
/// SDK, so dialogs and pickers from `material_ui` would be English only.
const List<LocalizationsDelegate<dynamic>> qeLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
