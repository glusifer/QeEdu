import 'dart:async';

import 'package:drift/drift.dart';

/// Runs before every test file in this directory tree.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Tests deliberately open a fresh in-memory QeDatabase per test, which
  // drift would otherwise flag as "created multiple times" on every run.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await testMain();
}
