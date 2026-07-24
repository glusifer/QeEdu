import 'dart:io';

void main() {
  final files = [
    'lib/core/widgets/dev_gallery.dart',
    'lib/features/import/presentation/import_wizard_screen.dart',
    'lib/features/learning/presentation/session_screen.dart',
    'lib/features/library/presentation/question_browser_screen.dart',
    'lib/features/settings/presentation/settings_screen.dart',
    'lib/features/stats/presentation/heatmap_screen.dart',
    'lib/features/stats/presentation/velocity_screen.dart',
    'lib/features/stats/presentation/widgets/activity_chart.dart',
    'lib/features/stats/presentation/widgets/forecast_chart.dart',
  ];

  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    var content = file.readAsStringSync();

    bool changed = false;

    // Fix `const [ ... Text(context.l10n...) ]` -> `[ ... Text(context.l10n...) ]`
    final regex1 = RegExp(r'const\s*(\[\s*[^\]]*Text\(context\.l10n[^\]]*\])');
    if (regex1.hasMatch(content)) {
      content = content.replaceAllMapped(regex1, (match) => match.group(1)!);
      changed = true;
    }

    // Fix `const SomeWidget( child: Text(context.l10n...) )` -> `SomeWidget(...)`
    final regex2 = RegExp(
      r'const\s+([A-Za-z0-9_]+\([^;]*context\.l10n[^;]*\))',
    );
    if (regex2.hasMatch(content)) {
      content = content.replaceAllMapped(regex2, (match) => match.group(1)!);
      changed = true;
    }

    // Fallback for tricky nested ones, just match `const` before `Center` or `SnackBar`
    final regex3 = RegExp(r'const\s+(Center\(\s*child:\s*Text\(context\.l10n)');
    if (regex3.hasMatch(content)) {
      content = content.replaceAllMapped(regex3, (match) => match.group(1)!);
      changed = true;
    }

    final regex4 = RegExp(
      r'const\s+(SnackBar\(\s*content:\s*Text\(context\.l10n)',
    );
    if (regex4.hasMatch(content)) {
      content = content.replaceAllMapped(regex4, (match) => match.group(1)!);
      changed = true;
    }

    if (changed) {
      file.writeAsStringSync(content);
    }
  }
  print('Fixed consts');
}
