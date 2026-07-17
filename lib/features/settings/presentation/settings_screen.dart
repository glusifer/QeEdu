import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);

    return Scaffold(
      appBar: const QeAppBar(title: 'Settings'),
      body: ListView(
        children: [
          const QeDividerCategory(label: 'Appearance'),
          ListTile(
            title: const Text('Theme Mode'),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  ref.read(themeModeProvider.notifier).updateThemeMode(mode);
                }
              },
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),
          SwitchListTile(
            title: const Text('Reduce Motion'),
            value: reduceMotion,
            onChanged: (value) {
              ref.read(reduceMotionProvider.notifier).updateReduceMotion(value);
            },
          ),
          const QeDividerCategory(label: 'Learning'),
          ListTile(
            title: const Text('Daily Goal'),
            subtitle: Text('${ref.watch(settingsServiceProvider).dailyGoal} questions'),
            trailing: IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // To be implemented
              },
            ),
          ),
        ],
      ),
    );
  }
}
