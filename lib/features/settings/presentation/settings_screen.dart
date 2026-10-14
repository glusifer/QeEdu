import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/presentation/app_restart_scope.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/backup/presentation/backup_providers.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Persists a learning tunable and rebuilds srsConfigProvider consumers.
  Future<void> _applyLearning(
    WidgetRef ref,
    Future<void> Function() write,
  ) async {
    await write();
    ref.read(settingsRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsRevisionProvider);
    final settings = ref.watch(settingsServiceProvider);
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);
    final dailyGoal = ref.watch(dailyGoalProvider);
    final notificationsEnabled = ref.watch(notificationsEnabledProvider);
    final notificationTime = ref.watch(notificationTimeProvider);
    final streakAtRiskEnabled = ref.watch(streakAtRiskEnabledProvider);
    final weeklySummaryEnabled = ref.watch(weeklySummaryEnabledProvider);
    final autoBackupEnabled = settings.autoBackupEnabled;
    final autoBackupFolder = ref.watch(autoBackupFolderProvider).valueOrNull;
    final backupStatus = ref.watch(backupStatusProvider).valueOrNull;
    final autoBackupKeepN = settings.autoBackupKeepN;

    return Scaffold(
      appBar: const QeAppBar(title: 'Settings'),
      body: ListView(
        children: [
          const QeDividerCategory(label: 'Account & Progression'),
          ListTile(
            leading: const Icon(Icons.flag),
            title: Text(context.l10n.dailyGoal),
            subtitle: Text('$dailyGoal reviews/day'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              // Simple dialog to update daily goal
              final goal = await showDialog<int>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(context.l10n.setDailyGoal),
                  content: DropdownButton<int>(
                    value: dailyGoal,
                    items: [10, 20, 30, 50, 100]
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text('$v reviews'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => Navigator.of(c).pop(v),
                  ),
                ),
              );
              if (goal != null) {
                await ref.read(dailyGoalProvider.notifier).updateGoal(goal);
              }
            },
          ),
          const QeDividerCategory(label: 'Learning'),
          _IntPickerTile(
            icon: Icons.fiber_new,
            title: 'New questions per day',
            value: settings.dailyNewLimit,
            options: const [0, 5, 10, 15, 20, 30, 50],
            suffix: '/day',
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setDailyNewLimit(v)),
          ),
          _IntPickerTile(
            icon: Icons.format_list_numbered,
            title: 'Session size',
            value: settings.sessionSize,
            options: const [5, 10, 20, 30, 50, 100],
            suffix: ' questions',
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setSessionSize(v)),
          ),
          _IntPickerTile(
            icon: Icons.hourglass_bottom,
            title: 'Hesitation threshold',
            value: settings.hesitationThresholdSec,
            options: const [10, 15, 20, 25, 30, 45, 60],
            suffix: ' s',
            onChanged: (v) => _applyLearning(
              ref,
              () => settings.setHesitationThresholdSec(v),
            ),
          ),
          _IntPickerTile(
            icon: Icons.bolt,
            title: 'Fast-answer threshold',
            value: settings.fastThresholdSec,
            options: const [3, 4, 5, 6, 8, 10, 15],
            suffix: ' s',
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setFastThresholdSec(v)),
          ),
          _IntPickerTile(
            icon: Icons.calendar_month,
            title: 'Maximum interval',
            value: settings.maxIntervalDays,
            options: const [30, 90, 180, 365, 730, 36500],
            suffix: ' days',
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setMaxIntervalDays(v)),
          ),
          _IntPickerTile(
            icon: Icons.error_outline,
            title: 'Weak-question injection',
            value: (settings.weakInjectionPct * 100).toInt(),
            options: const [0, 10, 20, 30, 40],
            suffix: ' %',
            onChanged: (v) => _applyLearning(
              ref,
              () => settings.setWeakInjectionPct(v / 100.0),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.stairs),
            title: Text(context.l10n.gentleLearningSteps),
            subtitle: Text(context.l10n.fewerRepetitionsBeforeGraduation),
            value: settings.gentleSteps,
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setGentleSteps(v)),
          ),

          const QeDividerCategory(label: 'Notifications'),
          SwitchListTile(
            title: Text(context.l10n.dailyReminders),
            subtitle: Text(context.l10n.remindersWhenReviewsAreDue),
            value: notificationsEnabled,
            onChanged: (value) async {
              if (value) {
                final granted = await ref
                    .read(notificationEngineProvider)
                    .requestPermission();
                if (granted) {
                  if (context.mounted) {
                    await ref
                        .read(notificationsEnabledProvider.notifier)
                        .update(true);
                    await ref
                        .read(notificationEngineProvider)
                        .scheduleAllEnabled();
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          context.l10n.notificationPermissionDenied,
                        ),
                      ),
                    );
                  }
                }
              } else {
                await ref
                    .read(notificationsEnabledProvider.notifier)
                    .update(false);
                await ref.read(notificationEngineProvider).scheduleAllEnabled();
              }
            },
          ),
          if (notificationsEnabled) ...[
            ListTile(
              title: Text(context.l10n.reminderTime),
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
                  final formatted =
                      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                  await ref
                      .read(notificationTimeProvider.notifier)
                      .updateTime(formatted);
                  await ref
                      .read(notificationEngineProvider)
                      .scheduleAllEnabled();
                }
              },
            ),
            SwitchListTile(
              title: Text(context.l10n.streakAtRisk),
              subtitle: Text(context.l10n.alertWhenYouMightLoseYourStreak),
              value: streakAtRiskEnabled,
              onChanged: (value) async {
                await ref
                    .read(streakAtRiskEnabledProvider.notifier)
                    .update(value);
                await ref.read(notificationEngineProvider).scheduleAllEnabled();
              },
            ),
            SwitchListTile(
              title: Text(context.l10n.weeklySummary),
              subtitle: Text(context.l10n.progressReportEverySunday),
              value: weeklySummaryEnabled,
              onChanged: (value) async {
                await ref
                    .read(weeklySummaryEnabledProvider.notifier)
                    .update(value);
                await ref.read(notificationEngineProvider).scheduleAllEnabled();
              },
            ),
          ],

          const QeDividerCategory(label: 'Appearance'),
          ListTile(
            title: Text(context.l10n.themeMode),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              onChanged: (mode) {
                if (mode != null) {
                  ref.read(themeModeProvider.notifier).updateThemeMode(mode);
                }
              },
              items: [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(context.l10n.system),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(context.l10n.light),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text(context.l10n.dark),
                ),
              ],
            ),
          ),
          SwitchListTile(
            title: Text(context.l10n.reduceMotion),
            value: reduceMotion,
            onChanged: (value) {
              ref.read(reduceMotionProvider.notifier).updateReduceMotion(value);
            },
          ),

          const QeDividerCategory(label: 'System & Data'),
          ListTile(
            leading: const Icon(Icons.backup),
            title: Text(context.l10n.createBackup),
            subtitle: Text(
              context.l10n.saveYourProgressAndSettingsToAQebackupFile,
            ),
            onTap: () async {
              try {
                final db = ref.read(dbProvider);
                final backupService = BackupService(
                  db,
                  ref.read(clockProvider),
                );
                final path = await backupService.createBackupArchive();
                await backupService.saveBackup(path);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.l10n.backupSavedSuccessfully),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Backup failed: $e')));
                }
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.schedule),
            title: const Text('Auto-backup'),
            subtitle: Text(
              autoBackupEnabled
                  ? _backupStatusText(backupStatus)
                  : 'Back up automatically once a day when the app closes',
              style: backupStatus?.lastRunFailed == true && autoBackupEnabled
                  ? TextStyle(color: Theme.of(context).colorScheme.error)
                  : null,
            ),
            value: autoBackupEnabled,
            onChanged: (value) =>
                _applyLearning(ref, () => settings.setAutoBackupEnabled(value)),
          ),
          if (autoBackupEnabled) ...[
            ListTile(
              leading: const Icon(Icons.folder_open),
              title: const Text('Backup folder'),
              subtitle: Text(
                settings.autoBackupFolder == null
                    ? 'App storage (default)'
                    : autoBackupFolder ?? '',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final folder = await FilePicker.platform.getDirectoryPath(
                  dialogTitle: 'Choose auto-backup folder',
                );
                if (folder == null) return;
                // Scoped storage leaves many picked folders read-only to the
                // app; only keep one it can actually write (audit F-17).
                if (!await BackupService.isWritable(folder)) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          "The app can't write to that folder. "
                          'Keeping the current one.',
                        ),
                      ),
                    );
                  }
                  return;
                }
                await _applyLearning(
                  ref,
                  () => settings.setAutoBackupFolder(folder),
                );
              },
            ),
            _IntPickerTile(
              icon: Icons.layers,
              title: 'Keep last',
              value: autoBackupKeepN,
              options: const [3, 5, 10, 20],
              suffix: ' backups',
              onChanged: (v) =>
                  _applyLearning(ref, () => settings.setAutoBackupKeepN(v)),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Restore from auto-backup folder'),
              onTap: () =>
                  _showFolderBackupPicker(context, ref, autoBackupFolder),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(context.l10n.restoreBackup),
            subtitle: Text(
              context.l10n.restoreProgressFromAQebackupFileRequiresRestart,
            ),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: Text(context.l10n.restoreBackup2),
                  content: Text(
                    context
                        .l10n
                        .thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed,
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: Text(context.l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: Text(context.l10n.restore),
                    ),
                  ],
                ),
              );

              if (confirmed != true) return;

              try {
                final db = ref.read(dbProvider);
                final success = await RestoreFlow.pickAndRestore(
                  db,
                  ref.read(clockProvider),
                );
                if (success && context.mounted) {
                  await showDialog<void>(
                    context: context,
                    barrierDismissible: false,
                    builder: (c) => AlertDialog(
                      title: Text(context.l10n.restoreSuccessful),
                      content: Text(
                        context.l10n.pleaseRestartTheAppToApplyTheRestoredData,
                      ),
                      actions: [
                        FilledButton(
                          onPressed: () => AppRestartScope.restart(c),
                          child: Text(context.l10n.restartApp),
                        ),
                      ],
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Restore failed: $e')));
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.replay),
            title: Text(context.l10n.replayOnboarding),
            subtitle: Text(context.l10n.viewTheIntroductoryScreensAgain),
            onTap: () {
              context.push('/${QeRoutes.onboarding}');
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(context.l10n.about),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/profile/settings/about'),
          ),
        ],
      ),
    );
  }

  static String _backupStatusText(BackupStatus? status) {
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    if (status == null ||
        (status.lastOkAt == null && status.failedAt == null)) {
      return 'Backs up once a day when the app closes. No backup yet.';
    }
    if (status.lastRunFailed) {
      return 'Last auto-backup failed on ${day(status.failedAt!)}. '
          'It will retry when the app next closes.';
    }
    return 'Last backup: ${day(status.lastOkAt!)}';
  }

  Future<void> _showFolderBackupPicker(
    BuildContext context,
    WidgetRef ref,
    String? folder,
  ) async {
    if (folder == null) return;
    final db = ref.read(dbProvider);
    final backupService = BackupService(db, ref.read(clockProvider));
    final backups = await backupService.listBackupsInFolder(folder);

    if (!context.mounted) return;

    if (backups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No backups found in folder')),
      );
      return;
    }

    final dateFormat = DateFormat('MMM d, yyyy • HH:mm');
    final chosen = await showModalBottomSheet<BackupFileInfo>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Restore a backup',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: backups.length,
              itemBuilder: (context, index) {
                final b = backups[index];
                final sizeKb = (b.bytes / 1024).toStringAsFixed(0);
                return ListTile(
                  leading: const Icon(Icons.archive),
                  title: Text(dateFormat.format(b.modified)),
                  subtitle: Text('$sizeKb KB'),
                  onTap: () => Navigator.pop(context, b),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (chosen == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.l10n.restoreBackup2),
        content: Text(
          context
              .l10n
              .thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.l10n.restore),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final success = await RestoreFlow.executeRestore(
        chosen.file,
        db,
        ref.read(clockProvider),
      );
      if (success && context.mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (c) => AlertDialog(
            title: Text(context.l10n.restoreSuccessful),
            content: Text(
              context.l10n.pleaseRestartTheAppToApplyTheRestoredData,
            ),
            actions: [
              FilledButton(
                onPressed: () => AppRestartScope.restart(c),
                child: Text(context.l10n.restartApp),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Restore failed: $e')));
      }
    }
  }
}

/// Row + dropdown-dialog picker for an integer learning tunable (§6.10).
class _IntPickerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int value;
  final List<int> options;
  final String suffix;
  final ValueChanged<int> onChanged;

  const _IntPickerTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.suffix,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text('$value$suffix'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final picked = await showDialog<int>(
          context: context,
          builder: (c) => SimpleDialog(
            title: Text(title),
            children: [
              for (final opt in {...options, value})
                // ignore: deprecated_member_use
                RadioListTile<int>(
                  value: opt,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text('$opt$suffix'),
                  // ignore: deprecated_member_use
                  onChanged: (v) => Navigator.of(c).pop(v),
                ),
            ],
          ),
        );
        if (picked != null && picked != value) onChanged(picked);
      },
    );
  }
}
