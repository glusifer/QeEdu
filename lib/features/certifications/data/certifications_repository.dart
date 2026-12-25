import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';

final certificationsRepositoryProvider = Provider<CertificationsRepository>((
  ref,
) {
  return CertificationsRepository(
    ref.watch(dbProvider),
    ref.watch(clockProvider),
  );
});

/// A certification bundled with its linked packs — used by the Library
/// grouping header.
class PackGroup {
  final Certification? certification;
  final List<Pack> packs;

  const PackGroup({required this.certification, required this.packs});
}

class CertificationsRepository {
  final QeDatabase db;
  final Clock clock;

  const CertificationsRepository(this.db, this.clock);

  Stream<List<Certification>> watchCertifications() {
    final query = db.select(db.certifications)
      ..orderBy([
        (t) => OrderingTerm(expression: t.examDate, mode: OrderingMode.asc),
      ]);
    return query.watch();
  }

  Future<int> createCertification({
    required String name,
    DateTime? examDate,
    int? targetScore,
  }) async {
    final now = clock.now().millisecondsSinceEpoch;
    return db
        .into(db.certifications)
        .insert(
          CertificationsCompanion.insert(
            name: name,
            examDate: Value(examDate?.millisecondsSinceEpoch),
            targetScore: Value(targetScore),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  /// Changes only the given fields. `Value(null)` removes the exam date.
  Future<void> updateCertification(
    int id, {
    String? name,
    Value<DateTime?> examDate = const Value.absent(),
    int? targetScore,
    String? status,
  }) async {
    await (db.update(db.certifications)..where((t) => t.id.equals(id))).write(
      CertificationsCompanion(
        name: name != null ? Value(name) : const Value.absent(),
        examDate: examDate.present
            ? Value(examDate.value?.millisecondsSinceEpoch)
            : const Value.absent(),
        targetScore: targetScore != null
            ? Value(targetScore)
            : const Value.absent(),
        status: status != null ? Value(status) : const Value.absent(),
        updatedAt: Value(clock.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> deleteCertification(int id) async {
    await (db.delete(db.certifications)..where((t) => t.id.equals(id))).go();
  }

  Future<void> linkPack(int certId, int packId) async {
    await db
        .into(db.certificationPacks)
        .insertOnConflictUpdate(
          CertificationPacksCompanion.insert(certId: certId, packId: packId),
        );
  }

  Future<void> unlinkPack(int certId, int packId) async {
    await (db.delete(
      db.certificationPacks,
    )..where((t) => t.certId.equals(certId) & t.packId.equals(packId))).go();
  }

  Future<Set<int>> getLinkedPackIds(int certId) async {
    final rows = await (db.select(
      db.certificationPacks,
    )..where((t) => t.certId.equals(certId))).get();
    return rows.map((r) => r.packId).toSet();
  }

  /// Maps packId -> certification name, for the Library grouping header.
  /// Packs with no linked certification are simply absent from the map.
  Future<Map<int, String>> getPackCertificationNames() async {
    final query = db.select(db.certificationPacks).join([
      innerJoin(
        db.certifications,
        db.certifications.id.equalsExp(db.certificationPacks.certId),
      ),
    ]);
    final rows = await query.get();
    return {
      for (final r in rows)
        r.readTable(db.certificationPacks).packId: r
            .readTable(db.certifications)
            .name,
    };
  }

  /// Groups all non-deleted packs by their linked certification, sorted by
  /// nearest exam date first; packs without a certification sort last.
  Stream<List<PackGroup>> watchPackGroups() {
    final query = db.select(db.packs).join([
      leftOuterJoin(
        db.certificationPacks,
        db.certificationPacks.packId.equalsExp(db.packs.id),
      ),
      leftOuterJoin(
        db.certifications,
        db.certifications.id.equalsExp(db.certificationPacks.certId),
      ),
    ])..where(db.packs.deletedAt.isNull());

    return query.watch().map((rows) {
      final map = <int?, PackGroup>{};
      for (final row in rows) {
        final pack = row.readTable(db.packs);
        final cert = row.readTableOrNull(db.certifications);
        final key = cert?.id;
        final existing = map[key];
        if (existing == null) {
          map[key] = PackGroup(certification: cert, packs: [pack]);
        } else {
          existing.packs.add(pack);
        }
      }
      final groups = map.values.toList();
      groups.sort((a, b) {
        final ac = a.certification;
        final bc = b.certification;
        if (ac == null && bc == null) return 0;
        if (ac == null) return 1;
        if (bc == null) return -1;
        final ad = ac.examDate ?? (1 << 62);
        final bd = bc.examDate ?? (1 << 62);
        return ad.compareTo(bd);
      });
      return groups;
    });
  }
}

/// Whole calendar days from [now] to the exam: 0 on the day itself, negative
/// after it, null without a date.
int? daysToExam(Certification c, DateTime now) {
  final ms = c.examDate;
  if (ms == null) return null;
  final exam = DateTime.fromMillisecondsSinceEpoch(ms);
  // UTC, so a clock change can't shorten the difference.
  return DateTime.utc(
    exam.year,
    exam.month,
    exam.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

/// The soonest exam that is today or later, or null.
Certification? nearestExam(List<Certification> certifications, DateTime now) {
  Certification? nearest;
  for (final c in certifications) {
    final days = daysToExam(c, now);
    if (days == null || days < 0) continue;
    if (nearest == null || c.examDate! < nearest.examDate!) nearest = c;
  }
  return nearest;
}

final certificationsStreamProvider = StreamProvider<List<Certification>>((ref) {
  return ref.watch(certificationsRepositoryProvider).watchCertifications();
});

final packGroupsProvider = StreamProvider<List<PackGroup>>((ref) {
  return ref.watch(certificationsRepositoryProvider).watchPackGroups();
});
