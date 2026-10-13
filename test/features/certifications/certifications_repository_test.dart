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

    test(
      'getNearestUpcomingExam ignores past exams and picks soonest',
      () async {
        await repo.createCertification(
          name: 'Past Exam',
          examDate: DateTime(2025, 1, 1),
        );
        final farId = await repo.createCertification(
          name: 'Far Exam',
          examDate: DateTime(2026, 6, 1),
        );
        final nearId = await repo.createCertification(
          name: 'Near Exam',
          examDate: DateTime(2026, 2, 1),
        );
        await repo.createCertification(name: 'No Date Exam');

        final nearest = await repo.getNearestUpcomingExam();
        expect(nearest, isNotNull);
        expect(nearest!.id, nearId);
        expect(nearest.id, isNot(farId));
      },
    );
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
