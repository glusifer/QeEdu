import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/features/backup/data/safety_backup_service.dart';
import 'package:qe_edu/features/backup/presentation/restore_and_restart.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/pack_reader.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/diff_service.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/l10n/app_localizations.dart';

enum ImportStep {
  pick,
  paste,
  parse,
  validationReport,
  conflict,
  write,
  complete,
}

class ImportState {
  final ImportStep step;
  final String? filePath;
  final ParsedPack? parsedPack;
  final int? batchId;
  final double writeProgress;
  final String? errorMsg;

  /// Version of the installed pack this import updates; null for a new pack.
  final int? existingVersion;

  /// What the update would change, for the learner to confirm.
  final DiffResult? diff;

  /// All study data as it was before the update, to undo it.
  final File? safetyCopy;

  const ImportState({
    this.step = ImportStep.pick,
    this.filePath,
    this.parsedPack,
    this.batchId,
    this.writeProgress = 0.0,
    this.errorMsg,
    this.existingVersion,
    this.diff,
    this.safetyCopy,
  });

  bool get isUpdate => existingVersion != null;

  ImportState copyWith({
    ImportStep? step,
    String? filePath,
    ParsedPack? parsedPack,
    int? batchId,
    double? writeProgress,
    String? errorMsg,
    int? existingVersion,
    DiffResult? diff,
    File? safetyCopy,
  }) {
    return ImportState(
      step: step ?? this.step,
      filePath: filePath ?? this.filePath,
      parsedPack: parsedPack ?? this.parsedPack,
      batchId: batchId ?? this.batchId,
      writeProgress: writeProgress ?? this.writeProgress,
      errorMsg: errorMsg,
      existingVersion: existingVersion ?? this.existingVersion,
      diff: diff ?? this.diff,
      safetyCopy: safetyCopy ?? this.safetyCopy,
    );
  }
}

class ImportNotifier extends StateNotifier<ImportState> {
  final Ref ref;

  final StagingRepository _staging;

  ImportNotifier(this.ref)
    : _staging = ref.read(stagingRepositoryProvider),
      _mediaStore = ref.read(mediaStoreProvider),
      super(const ImportState());

  final MediaStore _mediaStore;

  /// The staged pack that is waiting for the learner's decision.
  int? _undecided;

  /// Its pictures and videos, not yet kept.
  Directory? _undecidedMedia;

  void _discardUndecided() {
    final batchId = _undecided;
    _undecided = null;
    // Should this fail, the next import cleans up.
    if (batchId != null) _staging.discardBatch(batchId).ignore();
    final media = _undecidedMedia;
    _undecidedMedia = null;
    if (media != null) _mediaStore.discard(media).ignore();
  }

  @override
  void dispose() {
    _discardUndecided();
    super.dispose();
  }

  Future<void> pickAndParse(AppLocalizations l10n) async {
    state = state.copyWith(errorMsg: null);
    final picker = ref.read(filePickerProvider);
    final path = await picker.pickPackFile();
    if (path == null) return;

    state = state.copyWith(step: ImportStep.parse, filePath: path);

    await _read((reader) => reader.readFile(path), l10n);
    await picker.forgetPicked();
  }

  Future<void> parseContent(String content, AppLocalizations l10n) =>
      _read((reader) => reader.readText(content), l10n);

  Future<void> _read(
    Future<PackToImport> Function(PackReader reader) read,
    AppLocalizations l10n,
  ) async {
    // Also ends the paste step, whose button could be tapped twice (G-11).
    state = state.copyWith(step: ImportStep.parse);
    try {
      final result = await read(ref.read(packReaderProvider));
      final parsed = result.pack;
      _undecidedMedia = result.media;

      // Stage parsed pack into persistent DB staging tables
      if (!mounted) return _discardUndecided();
      final repo = ref.read(importRepositoryProvider);
      await _staging.runJanitor();
      final batchId = await _staging.createBatch(
        sourceType: 'csv',
        sourceName: state.filePath ?? 'pasted.csv',
        packUid: parsed.metadata?.packId ?? 'unknown',
      );
      await _staging.stageParsedPack(batchId, parsed);
      _undecided = batchId;
      // The learner left meanwhile.
      if (!mounted) return _discardUndecided();

      if (parsed.hasErrors || parsed.metadata == null) {
        state = state.copyWith(
          step: ImportStep.validationReport,
          parsedPack: parsed,
          batchId: batchId,
        );
        return;
      }

      final existingVersion = await repo.getExistingPackVersion(
        parsed.metadata!.packId,
      );
      final diff = existingVersion == null
          ? null
          : await _staging.previewUpdate(batchId);
      if (!mounted) return;

      if (existingVersion != null) {
        state = state.copyWith(
          step: ImportStep.conflict,
          parsedPack: parsed,
          batchId: batchId,
          existingVersion: existingVersion,
          diff: diff,
        );
      } else {
        state = state.copyWith(
          step: ImportStep.validationReport,
          parsedPack: parsed,
          batchId: batchId,
        );
      }
    } catch (e) {
      _discardUndecided();
      if (!mounted) return;
      state = state.copyWith(
        step: ImportStep.pick,
        errorMsg: l10n.failedToReadFile(e.toString()),
      );
    }
  }

  Future<void> loadSamplePack(AppLocalizations l10n) async {
    state = state.copyWith(
      step: ImportStep.parse,
      filePath: 'assets/packs/sample_pack.csv',
    );
    try {
      final content = await rootBundle.loadString(
        'assets/packs/sample_pack.csv',
      );
      await parseContent(content, l10n);
    } catch (e) {
      state = state.copyWith(
        step: ImportStep.pick,
        errorMsg: l10n.failedToLoadSample(e.toString()),
      );
    }
  }

  void switchToPaste() {
    state = state.copyWith(step: ImportStep.paste, errorMsg: null);
  }

  /// The learner accepted the update: show the file's warnings if it has any,
  /// otherwise there is nothing more to decide.
  Future<void> confirmUpdate(AppLocalizations l10n) async {
    if (state.parsedPack!.findings.isEmpty) {
      await writeToDb(l10n);
    } else {
      state = state.copyWith(step: ImportStep.validationReport);
    }
  }

  void reset() {
    _discardUndecided();
    state = const ImportState();
  }

  Future<void> writeToDb(AppLocalizations l10n) async {
    final pack = state.parsedPack;
    if (pack == null || pack.hasErrors) return;

    state = state.copyWith(step: ImportStep.write, writeProgress: 0.0);

    final media = _undecidedMedia;
    try {
      // Read now: leaving the screen disposes this notifier, and the import
      // still has to finish.
      final repo = ref.read(importRepositoryProvider);
      final db = ref.read(dbProvider);
      final achEngine = ref.read(achievementEngineProvider);
      final batchId = state.batchId;
      _undecided = null;
      _undecidedMedia = null;

      if (state.isUpdate) {
        final copy = await ref.read(safetyBackupProvider).create();
        if (mounted) state = state.copyWith(safetyCopy: copy);
      }
      await repo.writeNewPack(
        pack,
        batchId: batchId,
        media: media,
        onProgress: (processed, total) {
          if (mounted) state = state.copyWith(writeProgress: processed / total);
        },
      );

      // Files that only the previous version of the pack showed.
      await _mediaStore.collectGarbage(db);

      final activeCount = await db
          .select(db.packs)
          .get()
          .then((value) => value.where((p) => !p.isArchived).length);
      await achEngine.evaluateImport(activeCount);

      if (!mounted) return;
      state = state.copyWith(step: ImportStep.complete, writeProgress: 1.0);
    } catch (e) {
      _undecided = state.batchId;
      _undecidedMedia = media;
      if (!mounted) return _discardUndecided();
      state = state.copyWith(
        step: ImportStep.validationReport,
        errorMsg: l10n.importFailed(e.toString()),
      );
    }
  }
}

final importProvider =
    StateNotifierProvider.autoDispose<ImportNotifier, ImportState>((ref) {
      return ImportNotifier(ref);
    });

class ImportWizardScreen extends ConsumerStatefulWidget {
  final bool isSample;

  const ImportWizardScreen({super.key, this.isSample = false});

  @override
  ConsumerState<ImportWizardScreen> createState() => _ImportWizardScreenState();
}

class _ImportWizardScreenState extends ConsumerState<ImportWizardScreen> {
  final TextEditingController _pasteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.isSample) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read<ImportNotifier>(importProvider.notifier)
            .loadSamplePack(context.l10n);
      });
    }
  }

  @override
  void dispose() {
    _pasteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ImportState state = ref.watch(importProvider);
    final ImportNotifier notifier = ref.read<ImportNotifier>(
      importProvider.notifier,
    );

    return Scaffold(
      appBar: QeAppBar(title: context.l10n.importContent),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildBody(context, state, notifier),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ImportState state,
    ImportNotifier notifier,
  ) {
    if (state.errorMsg != null) {
      final error = Theme.of(context).colorScheme.error;
      // Show snackbar or banner? For now just render inline
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: error.withValues(alpha: 0.1),
            child: Text(state.errorMsg!, style: TextStyle(color: error)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: notifier.reset,
            child: Text(context.l10n.startOver),
          ),
        ],
      );
    }

    switch (state.step) {
      case ImportStep.pick:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.download,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.file_upload),
                label: Text(context.l10n.pickQecsvFile),
                onPressed: () => unawaited(notifier.pickAndParse(context.l10n)),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.importFileTypes,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                icon: const Icon(Icons.content_paste),
                label: Text(context.l10n.pasteCsvText),
                onPressed: () => notifier.switchToPaste(),
              ),
            ],
          ),
        );

      case ImportStep.paste:
        return Column(
          children: [
            Expanded(
              child: TextField(
                controller: _pasteController,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: context.l10n.pasteQecsvDataHint,
                  border: const OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: notifier.reset,
                  child: Text(context.l10n.cancel),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = _pasteController.text.trim();
                    if (text.isNotEmpty) {
                      notifier.parseContent(text, context.l10n);
                    }
                  },
                  child: Text(context.l10n.parseText),
                ),
              ],
            ),
          ],
        );

      case ImportStep.parse:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(context.l10n.parsingAndValidating),
            ],
          ),
        );

      case ImportStep.conflict:
        return _UpdatePreview(
          state: state,
          onCancel: notifier.reset,
          onUpdate: () => unawaited(notifier.confirmUpdate(context.l10n)),
        );

      case ImportStep.validationReport:
        final pack = state.parsedPack!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.validationReport,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(context.l10n.foundQuestionCount(pack.questions.length)),
            if (pack.findings.isNotEmpty) ...[
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: pack.findings.length,
                  itemBuilder: (context, index) {
                    final f = pack.findings[index];
                    return ListTile(
                      leading: Icon(
                        f.isError ? Icons.error : Icons.warning,
                        color: f.isError
                            ? Theme.of(context).colorScheme.error
                            : context.qeColors.qeWarning,
                      ),
                      title: Text(f.toString()),
                    );
                  },
                ),
              ),
            ] else
              Expanded(
                child: Center(
                  child: Text(context.l10n.perfectNoErrorsOrWarnings),
                ),
              ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: notifier.reset,
                  child: Text(context.l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: pack.hasErrors
                      ? null
                      : () => notifier.writeToDb(context.l10n),
                  child: Text(
                    state.isUpdate
                        ? context.l10n.updatePack
                        : context.l10n.import,
                  ),
                ),
              ],
            ),
          ],
        );

      case ImportStep.write:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.writingToDatabase),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: state.writeProgress == 0 ? null : state.writeProgress,
              ),
            ],
          ),
        );

      case ImportStep.complete:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle,
                color: context.qeColors.qeSuccess,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.importSuccessful,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/library'),
                child: Text(context.l10n.goToLibrary),
              ),
              if (state.safetyCopy case final copy?) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.undo),
                  label: Text(context.l10n.undoUpdate),
                  onPressed: () => unawaited(
                    undoToSafetyCopy(
                      Navigator.of(context, rootNavigator: true).context,
                      copy,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
    }
  }
}

/// Shown when the imported pack is already installed: what changes, and that
/// the learner's own data stays.
class _UpdatePreview extends StatelessWidget {
  const _UpdatePreview({
    required this.state,
    required this.onCancel,
    required this.onUpdate,
  });

  final ImportState state;
  final VoidCallback onCancel;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final diff = state.diff ?? const DiffResult();
    final installed = state.existingVersion ?? 0;
    final incoming = state.parsedPack?.metadata?.version ?? 0;
    final changes = [
      if (diff.addCount > 0)
        (Icons.add_circle_outline, l10n.updateAddedCount(diff.addCount)),
      if (diff.updateCount > 0)
        (Icons.edit_outlined, l10n.updateChangedCount(diff.updateCount)),
      if (diff.removeCount > 0)
        (
          Icons.remove_circle_outline,
          l10n.updateRemovedCount(diff.removeCount),
        ),
    ];

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sync, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              l10n.packAlreadyExists,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text(l10n.existingVersion('$installed')),
            Text(l10n.importVersion('$incoming')),
            if (incoming < installed) ...[
              const SizedBox(height: 8),
              Text(
                l10n.updateFileIsOlder,
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            if (changes.isEmpty)
              Text(l10n.updateNoChanges, textAlign: TextAlign.center)
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (icon, text) in changes)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 20),
                          const SizedBox(width: 8),
                          Flexible(child: Text(text)),
                        ],
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Text(
              l10n.updateKeepsProgress,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [
                OutlinedButton(onPressed: onCancel, child: Text(l10n.cancel)),
                FilledButton(onPressed: onUpdate, child: Text(l10n.updatePack)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
