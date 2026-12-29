import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';

import '../../support/pump_app.dart';
import '../../support/study_db.dart';

void main() {
  testWidgets('pictures an earlier version saved leave the gallery at the next '
      'app close, also when no backup is due', (tester) async {
    final root = Directory.systemTemp.createTempSync('gallery_mark_test');
    addTearDown(() => root.deleteSync(recursive: true));
    final media = Directory(p.join(root.path, 'media'))..createSync();
    File(p.join(media.path, '${'a' * 64}.png')).createSync();

    final db = memoryDb();
    await tester.runAsync(
      () => db
          .into(db.appMeta)
          .insert(
            AppMetaCompanion.insert(
              key: 'backup_last_at',
              value: '${DateTime.now().millisecondsSinceEpoch}',
            ),
          ),
    );
    final container = await pumpWholeApp(tester, db);
    final settings = container.read(settingsServiceProvider);
    await settings.setAutoBackupEnabled(true);
    await settings.setAutoBackupFolder(root.path);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settleDb(tester, rounds: 20);

    expect(File(p.join(media.path, '.nomedia')).existsSync(), isTrue);
    expect(root.listSync(), hasLength(1), reason: 'no backup was due');

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await closeApp(tester);
    await tester.runAsync(db.close);
  });
}
