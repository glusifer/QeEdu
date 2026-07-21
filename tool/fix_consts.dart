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
    
    // Fix `const QePanel( child: Text(context.l10n...` -> remove const
    content = content.replaceAll(RegExp(r'const\s+([A-Za-z0-9_]+\(\s*child:\s*Text\(context\.l10n)'), r'$1');
    content = content.replaceAll(RegExp(r'const\s+(Center\(\s*child:\s*Text\(context\.l10n)'), r'$1');
    content = content.replaceAll(RegExp(r'const\s+(Expanded\(\s*child:\s*Center\(\s*child:\s*Text\(context\.l10n)'), r'$1');
    content = content.replaceAll(RegExp(r'const\s+(SnackBar\(\s*content:\s*Text\(context\.l10n)'), r'$1');
    
    // Fix `const [` containing `Text(context.l10n` -> remove const
    content = content.replaceAll(RegExp(r'const\s*(\[\s*[^\]]*Text\(context\.l10n)'), r'$1');
    
    // Fix `const QeExpansionCard( ... child: Text(context.l10n` -> remove const
    // For multiline, we can just remove `const` before `QeExpansionCard` if it contains `context.l10n`
    content = content.replaceAllMapped(RegExp(r'const\s+([A-Za-z0-9_]+\([^;]+context\.l10n[^;]+\))'), (match) {
        return match.group(1)!;
    });

    file.writeAsStringSync(content);
  }
}
