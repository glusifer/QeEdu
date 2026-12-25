import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/utils/clock.dart';
import 'package:qe_edu/features/certifications/data/certifications_repository.dart';

class TestClock implements Clock {
  final DateTime _now;
  const TestClock(this._now);
  @override
  DateTime now() => _now;
}

void main() {
  late QeDatabase database;
  late CertificationsRepository repo;
  final clock = TestClock(DateTime(2026, 1, 1));

  Future<int> insertPack(String uid) => database
      .into(database.packs)
      .insert(
        PacksCompanion.insert(
          packUid: uid,
          title: 'Pack $uid',
          schemaVersion: 1,
          questionCount: 0,
          importedAt: 0,
          updatedAt: 0,
        ),
      );

  setUp(() {
    database = QeDatabase.forTesting(NativeDatabase.memory());
    repo = CertificationsRepository(database, clock);
  });

  tearDown(() async => database.close());

  group('CRUD', () {
    test('createCertification → watchCertifications includes it', () async {
      final id = await repo.createCertification(
        name: 'AWS SAA',
        examDate: DateTime(2026, 3, 1),
        targetScore: 750,
      );
      final certs = await repo.watchCertifications().first;
      expect(certs.length, 1);
      expect(certs.first.id, id);
      expect(certs.first.name, 'AWS SAA');
      expect(certs.first.status, 'planned');
      expect(certs.first.targetScore, 750);
    });

    test('updateCertification patches only given fields', () async {
      final id = await repo.createCertification(name: 'Old Name');
      await repo.updateCertification(id, status: 'scheduled');
      final certs = await repo.watchCertifications().first;
      expect(certs.first.name, 'Old Name');
      expect(certs.first.status, 'scheduled');
    });

    test('deleteCertification removes it and cascades pack links', () async {
      final packId = await insertPack('p1');
      final id = await repo.createCertification(name: 'Temp');
      await repo.linkPack(id, packId);

      await repo.deleteCertification(id);

      final certs = await repo.watchCertifications().first;
      expect(certs, isEmpty);
      final linked = await repo.getLinkedPackIds(id);
      expect(linked, isEmpty);
    });

    test('linkPack/unlinkPack updates getLinkedPackIds', () async {
      final packId = await insertPack('p1');
      final id = await repo.createCertification(name: 'Cert A');

      expect(await repo.getLinkedPackIds(id), isEmpty);

      await repo.linkPack(id, packId);
      expect(await repo.getLinkedPackIds(id), {packId});

      await repo.unlinkPack(id, packId);
      expect(await repo.getLinkedPackIds(id), isEmpty);
    });

    test('the exam date can be moved and removed', () async {
      final id = await repo.createCertification(
        name: 'Exam',
        examDate: DateTime(2026, 2, 1),
      );
      final moved = DateTime(2026, 3, 1);
      await repo.updateCertification(id, examDate: Value(moved));
      expect(
        (await repo.watchCertifications().first).single.examDate,
        moved.millisecondsSinceEpoch,
      );
      await repo.updateCertification(id, name: 'Renamed');
      expect(
        (await repo.watchCertifications().first).single.examDate,
        isNotNull,
      );
      await repo.updateCertification(id, examDate: const Value(null));
      expect((await repo.watchCertifications().first).single.examDate, isNull);
    });
  });

  group('exam countdown (O-11)', () {
    Certification exam(int id, DateTime? date) => Certification(
      id: id,
      name: 'Exam $id',
      examDate: date?.millisecondsSinceEpoch,
      status: 'planned',
      createdAt: 0,
      updatedAt: 0,
    );

    test('counts calendar days, not 24-hour periods', () {
      final c = exam(1, DateTime(2026, 3, 10));
      expect(daysToExam(c, DateTime(2026, 3, 8, 23)), 2);
      expect(daysToExam(c, DateTime(2026, 3, 9, 20)), 1);
      expect(daysToExam(c, DateTime(2026, 3, 10, 20)), 0);
      expect(daysToExam(c, DateTime(2026, 3, 11)), -1);
      expect(daysToExam(exam(2, null), DateTime(2026)), isNull);
    });

    test('the soonest exam stays until its day is over', () {
      final certs = [
        exam(1, DateTime(2025)),
        exam(2, null),
        exam(3, DateTime(2026, 6)),
        exam(4, DateTime(2026, 2)),
      ];
      expect(nearestExam(certs, DateTime(2026, 2, 1, 20))!.id, 4);
      expect(nearestExam(certs, DateTime(2026, 2, 2))!.id, 3);
      expect(nearestExam(certs, DateTime(2027)), isNull);
    });
  });

  group('grouping query', () {
    test(
      'watchPackGroups groups linked packs under their certification',
      () async {
        final packA = await insertPack('a');
        final packB = await insertPack('b');
        final packC = await insertPack('c'); // unlinked

        final certId = await repo.createCertification(
          name: 'AWS SAA',
          examDate: DateTime(2026, 3, 1),
        );
        await repo.linkPack(certId, packA);
        await repo.linkPack(certId, packB);

        final groups = await repo.watchPackGroups().first;
        expect(groups.length, 2);

        final certGroup = groups.firstWhere((g) => g.certification != null);
        expect(certGroup.certification!.id, certId);
        expect(certGroup.packs.map((p) => p.id).toSet(), {packA, packB});

        final ungrouped = groups.firstWhere((g) => g.certification == null);
        expect(ungrouped.packs.map((p) => p.id).toSet(), {packC});
      },
    );

    test(
      'watchPackGroups sorts certified groups by nearest exam date first',
      () async {
        final packA = await insertPack('a');
        final packB = await insertPack('b');

        final farId = await repo.createCertification(
          name: 'Far',
          examDate: DateTime(2026, 12, 1),
        );
        final nearId = await repo.createCertification(
          name: 'Near',
          examDate: DateTime(2026, 2, 1),
        );
        await repo.linkPack(farId, packA);
        await repo.linkPack(nearId, packB);

        final groups = await repo.watchPackGroups().first;
        final certified = groups.where((g) => g.certification != null).toList();
        expect(certified.first.certification!.id, nearId);
        expect(certified.last.certification!.id, farId);
      },
    );

    test(
      'getPackCertificationNames maps packId to certification name',
      () async {
        final packA = await insertPack('a');
        final certId = await repo.createCertification(name: 'CKA');
        await repo.linkPack(certId, packA);

        final map = await repo.getPackCertificationNames();
        expect(map[packA], 'CKA');
      },
    );
  });
}
