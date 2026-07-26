import 'dart:async';
import 'dart:isolate';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/features/gamification/domain/gamification_providers.dart';
import 'package:qe_edu/features/import/data/import_repository.dart';
import 'package:qe_edu/features/import/data/staging_repository.dart';
import 'package:qe_edu/features/import/domain/pack_csv_parser.dart';
import 'package:qe_edu/features/import/domain/parsed_pack.dart';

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
  final String? existingVersion;

  const ImportState({
    this.step = ImportStep.pick,
    this.filePath,
    this.parsedPack,
    this.batchId,
    this.writeProgress = 0.0,
    this.errorMsg,
    this.existingVersion,
  });

  ImportState copyWith({
    ImportStep? step,
    String? filePath,
    ParsedPack? parsedPack,
    int? batchId,
    double? writeProgress,
    String? errorMsg,
    String? existingVersion,
  }) {
    return ImportState(
      step: step ?? this.step,
      filePath: filePath ?? this.filePath,
      parsedPack: parsedPack ?? this.parsedPack,
      batchId: batchId ?? this.batchId,
      writeProgress: writeProgress ?? this.writeProgress,
      errorMsg: errorMsg,
      existingVersion: existingVersion ?? this.existingVersion,
    );
  }
}

class ImportNotifier extends StateNotifier<ImportState> {
  final Ref ref;

  ImportNotifier(this.ref) : super(const ImportState());

  Future<void> pickAndParse() async {
    state = state.copyWith(errorMsg: null);
    final picker = ref.read(filePickerProvider);
    final path = await picker.pickCsvFile();
    if (path == null) return;

    state = state.copyWith(step: ImportStep.parse, filePath: path);

    try {
      final content = await picker.readFileAsString(path);
      await parseContent(content);
    } catch (e) {
      state = state.copyWith(
        step: ImportStep.pick,
        errorMsg: 'Failed to read file: $e',
      );
    }
  }

  Future<void> parseContent(String content) async {
    try {
      // Run parser in an isolate
      final parsed = await Isolate.run(() async {
        final parser = PackCsvParser();
        return await parser.parseString(content);
      });

      // Stage parsed pack into persistent DB staging tables
      final stagingRepo = ref.read(stagingRepositoryProvider);
      final batchId = await stagingRepo.createBatch(
        sourceType: 'csv',
        sourceName: state.filePath ?? 'pasted.csv',
        packUid: parsed.metadata?.packId ?? 'unknown',
      );
      await stagingRepo.stageParsedPack(batchId, parsed);

      if (parsed.hasErrors || parsed.metadata == null) {
        state = state.copyWith(
          step: ImportStep.validationReport,
          parsedPack: parsed,
          batchId: batchId,
        );
        return;
      }

      final repo = ref.read(importRepositoryProvider);
      final existingVersion = await repo.getExistingPackVersion(
        parsed.metadata!.packId,
      );

      if (existingVersion != null) {
        state = state.copyWith(
          step: ImportStep.conflict,
          parsedPack: parsed,
          batchId: batchId,
          existingVersion: existingVersion.toString(),
        );
      } else {
        state = state.copyWith(
          step: ImportStep.validationReport,
          parsedPack: parsed,
          batchId: batchId,
        );
      }
    } catch (e) {
      state = state.copyWith(
        step: ImportStep.pick,
        errorMsg: 'Failed to read file: $e',
      );
    }
  }

  Future<void> loadSamplePack() async {
    state = state.copyWith(
      step: ImportStep.parse,
      filePath: 'assets/packs/sample_pack.csv',
    );
    try {
      final content = await rootBundle.loadString(
        'assets/packs/sample_pack.csv',
      );
      await parseContent(content);
    } catch (e) {
      state = state.copyWith(
        step: ImportStep.pick,
        errorMsg: 'Failed to load sample: $e',
      );
    }
  }

  void switchToPaste() {
    state = state.copyWith(step: ImportStep.paste, errorMsg: null);
  }

  void proceedToValidation() {
    state = state.copyWith(step: ImportStep.validationReport);
  }

  void reset() {
    state = const ImportState();
  }

  Future<void> writeToDb() async {
    final pack = state.parsedPack;
    if (pack == null || pack.hasErrors) return;

    state = state.copyWith(step: ImportStep.write, writeProgress: 0.0);

    try {
      final repo = ref.read(importRepositoryProvider);
      await repo.writeNewPack(
        pack,
        onProgress: (processed, total) {
          state = state.copyWith(writeProgress: processed / total);
        },
      );

      final db = ref.read(dbProvider);
      final activeCount = await db
          .select(db.packs)
          .get()
          .then((value) => value.where((p) => !p.isArchived).length);
      final achEngine = ref.read(achievementEngineProvider);
      await achEngine.evaluateImport(activeCount);

      state = state.copyWith(step: ImportStep.complete, writeProgress: 1.0);
    } catch (e) {
      state = state.copyWith(
        step: ImportStep.validationReport,
        errorMsg: 'Import failed: $e',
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
        ref.read<ImportNotifier>(importProvider.notifier).loadSamplePack();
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
      appBar: AppBar(title: Text(context.l10n.importContent)),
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
        return DropTarget(
          onDragDone: (detail) async {
            if (detail.files.isNotEmpty) {
              final file = detail.files.first;
              final content = await file.readAsString();
              unawaited(notifier.parseContent(content));
            }
          },
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.download,
                  size: 64,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(context.l10n.dragDropQecsvHere),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: const Icon(Icons.file_upload),
                  label: Text(context.l10n.pickQecsvFile),
                  onPressed: () => unawaited(notifier.pickAndParse()),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  icon: const Icon(Icons.content_paste),
                  label: const Text('Paste CSV Text'),
                  onPressed: () => notifier.switchToPaste(),
                ),
              ],
            ),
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
                decoration: const InputDecoration(
                  hintText: 'Paste your QE-CSV data here...',
                  border: OutlineInputBorder(),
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
                      notifier.parseContent(text);
                    }
                  },
                  child: const Text('Parse Text'),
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
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 64,
                color: context.qeColors.qeWarning,
              ),
              const SizedBox(height: 16),
              Text(
                'Pack Already Exists',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text('Existing Version: ${state.existingVersion}'),
              Text('Import Version: ${state.parsedPack?.metadata?.version}'),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: notifier.reset,
                    child: Text(context.l10n.cancel),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: notifier.proceedToValidation,
                    child: Text(context.l10n.overwrite),
                  ),
                ],
              ),
            ],
          ),
        );

      case ImportStep.validationReport:
        final pack = state.parsedPack!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Validation Report',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Found ${pack.questions.length} questions.'),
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
                  onPressed: pack.hasErrors ? null : notifier.writeToDb,
                  child: Text(context.l10n.import),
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
              LinearProgressIndicator(value: state.writeProgress),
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
                'Import Successful!',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/library'),
                child: Text(context.l10n.goToLibrary),
              ),
            ],
          ),
        );
    }
  }
}
