import 'package:drift/drift.dart';
import '../qe_database.dart';
import '../tables.dart';

part 'sessions_dao.g.dart';

@DriftAccessor(tables: [Sessions, ReviewLog])
class SessionsDao extends DatabaseAccessor<QeDatabase> with _$SessionsDaoMixin {
  SessionsDao(super.db);

  Future<int> createSession(SessionsCompanion session) {
    return into(sessions).insert(session);
  }

  Future<void> updateSession(Session session) {
    return update(sessions).replace(session);
  }

  Future<int> logReview(ReviewLogCompanion log) {
    return into(reviewLog).insert(log);
  }
}
