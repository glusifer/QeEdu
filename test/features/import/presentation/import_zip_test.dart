import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/features/import/presentation/import_wizard_screen.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/media_files.dart';
import '../../../support/pump_app.dart';
import '../../../support/study_db.dart';

class _Picker extends FilePickerService {
  _Picker(this.path);
  final String path;
  bool forgotten = false;

  @override
  Future<String?> pickPackFile() async => path;

  @override
  Future<void> forgetPicked() async => forgotten = true;
}

/// Importing a zip on the import screen.
void main() {
  late Directory root;
  late QeDatabase db;
  late MediaStore store;
  late _Picker picker;

  setUp(() {
    root = Directory.systemTemp.createTempSync('import_zip_test');
    db = memoryDb();
    store = MediaStore(root: root, safetyCopies: Directory('${root.path}/s'));
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// Real file and database work, for at most 30 s.
  Future<void> waitFor(WidgetTester tester, bool Function() done) async {
    final watch = Stopwatch()..start();
    while (!done() && watch.elapsed < const Duration(seconds: 30)) {
      await settleDb(tester, rounds: 1);
    }
    expect(done(), isTrue);
  }

  bool shows(String text) => find.textContaining(text).evaluate().isNotEmpty;

  Future<void> openZip(WidgetTester tester) async {
    picker = _Picker(
      zipWith(root, 'pack.zip', {
        'pack.csv': utf8.encode(
          mediaCsv(['q1,One?,crack.png,,', 'q2,Two?,lost.png,,']),
        ),
        'crack.png': fixture('crack.png'),
      }).path,
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pumpOnPhone(
      tester,
      const ImportWizardScreen(),
      overrides: [
        dbProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(prefs),
        mediaStoreProvider.overrideWithValue(store),
        filePickerProvider.overrideWithValue(picker),
      ],
    );
    await tester.tap(find.text('Pick pack file'));
    await waitFor(tester, () => shows('Validation Report') && picker.forgotten);
  }

  List<FileSystemEntity> stored() {
    final folder = Directory('${root.path}/media');
    return folder.existsSync() ? folder.listSync() : [];
  }

  testWidgets('names the missing pictures and installs the others', (
    tester,
  ) async {
    await openZip(tester);
    expect(shows('W-106'), isTrue);

    await tester.ensureVisible(find.text('Import'));
    await tester.tap(find.text('Import'));
    await waitFor(tester, () => shows('Import Successful!'));
    final questions = await tester.runAsync(
      () => db.select(db.questions).get(),
    );
    expect(
      [
        for (final q in questions!)
          MediaItem.decodeList(q.mediaJson).single.file != null,
      ],
      [true, false],
    );
    expect(stored().whereType<File>(), hasLength(1));
    await closeApp(tester);
  });

  testWidgets('keeps nothing when the learner leaves without importing', (
    tester,
  ) async {
    await openZip(tester);
    await closeApp(tester);
    await waitFor(tester, () => stored().isEmpty);
  });
}
