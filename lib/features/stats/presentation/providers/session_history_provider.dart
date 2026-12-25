import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/stats/data/session_history_repository.dart';

final sessionHistoryRepositoryProvider = Provider<SessionHistoryRepository>((
  ref,
) {
  return SessionHistoryRepository(ref.watch(dbProvider));
});

/// Read again each time the screen opens, so a session finished meanwhile is
/// in it.
final sessionHistoryProvider = FutureProvider.autoDispose<List<Session>>((
  ref,
) async {
  final repo = ref.watch(sessionHistoryRepositoryProvider);
  return repo.getFinishedSessions();
});
