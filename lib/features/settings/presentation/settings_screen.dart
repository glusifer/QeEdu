import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/backup/data/backup_service.dart';
import 'package:qe_edu/features/backup/data/restore_flow.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/backup/presentation/backup_providers.dart';
import 'package:qe_edu/features/backup/presentation/restore_and_restart.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/notifications/domain/notification_providers.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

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
    final remindersOnTime = notificationsEnabled
        ? ref.watch(remindersOnTimeProvider).valueOrNull
        : null;
    final streakAtRiskEnabled = ref.watch(streakAtRiskEnabledProvider);
    final weeklySummaryEnabled = ref.watch(weeklySummaryEnabledProvider);
    final autoBackupEnabled = settings.autoBackupEnabled;
    // Looking for the default folder can create it, so only when it is used.
    final autoBackupFolder = autoBackupEnabled
        ? ref.watch(autoBackupFolderProvider).valueOrNull
        : null;
    final publicBackupFolder = ref.watch(publicBackupFolderProvider);
    final backupStatus = ref.watch(backupStatusProvider).valueOrNull;
    final autoBackupKeepN = settings.autoBackupKeepN;

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.settings),
      body: ListView(
        children: [
          QeDividerCategory(label: context.l10n.accountAndProgression),
          _IntPickerTile(
            icon: Icons.flag,
            title: context.l10n.dailyGoal,
            value: dailyGoal,
            options: const [10, 20, 30, 50, 100],
            format: context.l10n.reviewsPerDay,
            onChanged: ref.read(dailyGoalProvider.notifier).updateGoal,
          ),
          QeDividerCategory(label: context.l10n.learning),
          _IntPickerTile(
            icon: Icons.fiber_new,
            title: context.l10n.newQuestionsPerDay,
            value: settings.dailyNewLimit,
            options: const [0, 5, 10, 15, 20, 30, 50],
            format: context.l10n.perDayValue,
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setDailyNewLimit(v)),
          ),
          _IntPickerTile(
            icon: Icons.format_list_numbered,
            title: context.l10n.sessionSize,
            value: settings.sessionSize,
            options: const [5, 10, 20, 30, 50, 100],
            format: context.l10n.questionsCount,
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setSessionSize(v)),
          ),
          _IntPickerTile(
            icon: Icons.hourglass_bottom,
            title: context.l10n.hesitationThreshold,
            value: settings.hesitationThresholdSec,
            options: const [10, 15, 20, 25, 30, 45, 60],
            format: context.l10n.secondsValue,
            onChanged: (v) => _applyLearning(
              ref,
              () => settings.setHesitationThresholdSec(v),
            ),
          ),
          _IntPickerTile(
            icon: Icons.bolt,
            title: context.l10n.fastAnswerThreshold,
            value: settings.fastThresholdSec,
            options: const [3, 4, 5, 6, 8, 10, 15],
            format: context.l10n.secondsValue,
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setFastThresholdSec(v)),
          ),
          _IntPickerTile(
            icon: Icons.calendar_month,
            title: context.l10n.maximumInterval,
            value: settings.maxIntervalDays,
            options: const [30, 90, 180, 365, 730, 36500],
            // A hundred years.
            format: (days) => days >= 36500
                ? context.l10n.noLimit
                : context.l10n.daysCount(days),
            onChanged: (v) =>
                _applyLearning(ref, () => settings.setMaxIntervalDays(v)),
          ),
          _IntPickerTile(
            icon: Icons.error_outline,
            title: context.l10n.weakQuestionInjection,
            value: (settings.weakInjectionPct * 100).round(),
            options: const [0, 10, 20, 30, 40],
            format: context.l10n.percentValue,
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

          QeDividerCategory(label: context.l10n.notifications),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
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
              leading: const Icon(Icons.access_time),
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
            if (remindersOnTime != null)
              ListTile(
                leading: const Icon(Icons.alarm_on),
                title: Text(context.l10n.remindersOnTime),
                subtitle: Text(
                  remindersOnTime
                      ? context.l10n.remindersOnTimeAllowed
                      : context.l10n.remindersOnTimeHint,
                ),
                trailing: Icon(
                  remindersOnTime ? Icons.check : Icons.chevron_right,
                ),
                onTap: remindersOnTime
                    ? null
                    : () async {
                        final engine = ref.read(notificationEngineProvider);
                        if (!await engine.askToBeOnTime()) return;
                        await engine.scheduleAllEnabled();
                        if (context.mounted) {
                          ref.invalidate(remindersOnTimeProvider);
                        }
                      },
              ),
            SwitchListTile(
              secondary: const Icon(Icons.local_fire_department_outlined),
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
              secondary: const Icon(Icons.insights_outlined),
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

          QeDividerCategory(label: context.l10n.appearance),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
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
            secondary: const Icon(Icons.animation),
            title: Text(context.l10n.reduceMotion),
            value: reduceMotion,
            onChanged: (value) {
              ref.read(reduceMotionProvider.notifier).updateReduceMotion(value);
            },
          ),

          QeDividerCategory(label: context.l10n.systemAndData),
          ListTile(
            leading: const Icon(Icons.backup),
            title: Text(context.l10n.createBackup),
            subtitle: Text(
              context.l10n.saveYourProgressAndSettingsToAQebackupFile,
            ),
            onTap: () => _createBackup(context, ref),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.schedule),
            title: Text(context.l10n.autoBackup),
            subtitle: Text(
              autoBackupEnabled
                  ? _backupStatusText(context.l10n, backupStatus)
                  : context.l10n.autoBackupDescription,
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
              title: Text(context.l10n.backupFolder),
              subtitle: Text(
                settings.autoBackupFolder == null &&
                        autoBackupFolder != publicBackupFolder
                    ? context.l10n.appStorageDefault
                    : _shortPath(autoBackupFolder ?? ''),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final folder = await FilePicker.platform.getDirectoryPath(
                  dialogTitle: context.l10n.chooseAutoBackupFolder,
                );
                if (folder == null) return;
                // Scoped storage leaves many picked folders read-only to the
                // app; only keep one it can actually write (audit F-17).
                if (!await BackupService.isWritable(folder)) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.l10n.cannotWriteToFolder)),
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
              title: context.l10n.keepLast,
              value: autoBackupKeepN,
              options: const [3, 5, 10, 20],
              format: context.l10n.backupsCount,
              onChanged: (v) =>
                  _applyLearning(ref, () => settings.setAutoBackupKeepN(v)),
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(context.l10n.restoreFromAutoBackupFolder),
              onTap: () async {
                final folder = autoBackupFolder;
                if (folder == null) return;
                final backups = await BackupService(
                  ref.read(dbProvider),
                  ref.read(clockProvider),
                ).listBackupsInFolder(folder);
                if (!context.mounted) return;
                await _showBackupPicker(
                  context,
                  ref,
                  backups,
                  emptyMessage: context.l10n.noBackupsFoundInFolder,
                );
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.restore),
            title: Text(context.l10n.restoreBackup),
            subtitle: Text(
              context.l10n.restoreProgressFromAQebackupFileRequiresRestart,
            ),
            onTap: () async {
              if (!await _confirmRestore(context)) return;
              final file = await RestoreFlow.pickFile();
              if (file != null && context.mounted) {
                await restoreBackup(context, file);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.health_and_safety_outlined),
            title: Text(context.l10n.safetyCopies),
            subtitle: Text(context.l10n.safetyCopiesDescription),
            onTap: () async {
              final copies = await ref.read(safetyBackupProvider).list();
              if (!context.mounted) return;
              await _showBackupPicker(
                context,
                ref,
                copies,
                emptyMessage: context.l10n.noSafetyCopies,
              );
            },
          ),
          QeDividerCategory(label: context.l10n.about),
          ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.asset(
                'assets/images/logo.png',
                width: 24,
                height: 24,
                fit: BoxFit.contain,
              ),
            ),
            title: Text(context.l10n.aboutQeEdu),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/profile/settings/about'),
          ),
        ],
      ),
    );
  }

  /// Asks where the backup should go, then makes it.
  Future<void> _createBackup(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final folder = ref.read(publicBackupFolderProvider);
    final toPhone = folder == null
        ? false
        : await showModalBottomSheet<bool>(
            context: context,
            useSafeArea: true,
            builder: (context) => SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.save_alt),
                    title: Text(l10n.saveBackupToPhone),
                    subtitle: Text(_shortPath(folder)),
                    onTap: () => Navigator.of(context).pop(true),
                  ),
                  ListTile(
                    leading: const Icon(Icons.share),
                    title: Text(l10n.shareBackup),
                    subtitle: Text(l10n.shareBackupDescription),
                    onTap: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
          );
    if (toPhone == null || !context.mounted) return;

    final service = BackupService(
      ref.read(dbProvider),
      ref.read(clockProvider),
      media: ref.read(mediaStoreProvider),
    );
    try {
      final path = await service.createBackupArchive();
      final String message;
      if (toPhone) {
        await service.saveToPhone(path, folder);
        await File(path).delete();
        message = l10n.backupSavedIn(_shortPath(folder));
      } else {
        if (!await service.shareBackup(path)) return;
        message = l10n.backupShared;
      }
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupFailed('$e'))));
    }
  }

  /// As the phone's own file app shows it.
  static String _shortPath(String path) =>
      path.replaceFirst('/storage/emulated/0/', '');

  static String _backupStatusText(AppLocalizations l10n, BackupStatus? status) {
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    if (status == null ||
        (status.lastOkAt == null && status.failedAt == null)) {
      return l10n.autoBackupNoBackupYet;
    }
    if (status.lastRunFailed) {
      return [
        l10n.autoBackupLastFailed(day(status.failedAt!)),
        ?status.error,
      ].join('\n');
    }
    return l10n.lastBackupOn(day(status.lastOkAt!));
  }

  Future<void> _showBackupPicker(
    BuildContext context,
    WidgetRef ref,
    List<BackupFileInfo> backups, {
    required String emptyMessage,
  }) async {
    if (backups.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(emptyMessage)));
      return;
    }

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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              context.l10n.restoreABackup,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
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
                  title: Text(context.dateAndTime(b.modified)),
                  subtitle: Text(context.l10n.fileSizeKb(sizeKb)),
                  onTap: () => Navigator.pop(context, b),
                );
              },
            ),
          ),
        ],
      ),
    );

    if (chosen == null || !context.mounted) return;

    if (await _confirmRestore(context) && context.mounted) {
      await restoreBackup(context, chosen.file);
    }
  }

  Future<bool> _confirmRestore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(c.l10n.restoreBackup2),
        content: Text(
          c
              .l10n
              .thisWillPermanentlyOverwriteAllYourCurrentProgressAndSettingsTheAppWillRestartAfterRestorationProceed,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(c.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(c.l10n.restore),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}

/// Row + dropdown-dialog picker for an integer learning tunable (§6.10).
class _IntPickerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int value;
  final List<int> options;
  final String Function(int value) format;
  final ValueChanged<int> onChanged;

  const _IntPickerTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.options,
    required this.format,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(format(value)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final picked = await showDialog<int>(
          context: context,
          builder: (c) => SimpleDialog(
            title: Text(title),
            children: [
              for (final opt in {...options, value}.toList()..sort())
                // ignore: deprecated_member_use
                RadioListTile<int>(
                  value: opt,
                  // ignore: deprecated_member_use
                  groupValue: value,
                  title: Text(format(opt)),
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
