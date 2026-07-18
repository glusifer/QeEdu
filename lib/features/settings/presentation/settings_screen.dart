import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    final dailyGoal = ref.watch(dailyGoalProvider);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);
    final notificationTime = ref.watch(notificationTimeProvider);
    final streakAtRiskEnabled = ref.watch(streakAtRiskEnabledProvider);
    final weeklySummaryEnabled = ref.watch(weeklySummaryEnabledProvider);

    return Scaffold(
      appBar: const QeAppBar(title: 'Settings'),
      body: ListView(
        children: [
          const QeDividerCategory(label: 'Account & Progression'),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('Daily Goal'),
            subtitle: Text('$dailyGoal reviews/day'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              // Simple dialog to update daily goal
              final goal = await showDialog<int>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Set Daily Goal'),
                  content: DropdownButton<int>(
                    value: dailyGoal,
                    items: [10, 20, 30, 50, 100].map((v) => DropdownMenuItem(value: v, child: Text('$v reviews'))).toList(),
                    onChanged: (v) => Navigator.of(c).pop(v),
                  ),
                ),
              );
              if (goal != null) {
                ref.read(dailyGoalProvider.notifier).updateGoal(goal);
              }
            },
          ),
          const QeDividerCategory(label: 'Notifications'),
          SwitchListTile(
            title: const Text('Daily Reminders'),
            subtitle: const Text('Reminders when reviews are due'),
            value: notificationsEnabled,
            onChanged: (value) async {
              if (value) {
                final granted = await ref.read(notificationEngineProvider).requestPermission();
                if (granted) {
                  ref.read(notificationsEnabledProvider.notifier).update(true);
                  ref.read(notificationEngineProvider).scheduleAllEnabled();
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification permission denied.')),
                    );
                  }
                }
              } else {
                ref.read(notificationsEnabledProvider.notifier).update(false);
                ref.read(notificationEngineProvider).scheduleAllEnabled();
              }
            },
          ),
          if (notificationsEnabled) ...[
            ListTile(
              title: const Text('Reminder Time'),
              subtitle: Text(notificationTime),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final timeParts = notificationTime.split(':');
                final time = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: int.tryParse(timeParts[0]) ?? 19,
                    minute: int.tryParse(timeParts[1]) ?? 0,
                  ),
                );
                if (time != null) {
                  final formatted = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                  await ref.read(notificationTimeProvider.notifier).updateTime(formatted);
                  ref.read(notificationEngineProvider).scheduleAllEnabled();
                }
              },
            ),
            SwitchListTile(
              title: const Text('Streak at Risk'),
              subtitle: const Text('Alert when you might lose your streak'),
              value: streakAtRiskEnabled,
              onChanged: (value) {
                ref.read(streakAtRiskEnabledProvider.notifier).update(value);
                ref.read(notificationEngineProvider).scheduleAllEnabled();
              },
            ),
            SwitchListTile(
              title: const Text('Weekly Summary'),
              subtitle: const Text('Progress report every Sunday'),
              value: weeklySummaryEnabled,
              onChanged: (value) {
                ref.read(weeklySummaryEnabledProvider.notifier).update(value);
                ref.read(notificationEngineProvider).scheduleAllEnabled();
              },
            ),
          ],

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

          const QeDividerCategory(label: 'System & Data'),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup & Restore'),
            subtitle: const Text('Export or import .qebackup files'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/profile/settings/backup'),
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('About'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/profile/settings/about'),
          ),
        ],
      ),
    );
  }
}
