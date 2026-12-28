import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/services/file_picker_service.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/features/learning/presentation/widgets/qe_option_tile.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';
import 'package:qe_edu/features/media/data/media_store.dart';
import 'package:qe_edu/features/media/data/own_media_repository.dart';
import 'package:qe_edu/features/media/domain/media_item.dart';
import 'package:qe_edu/features/media/domain/media_type.dart';
import 'package:qe_edu/features/media/presentation/own_media_sheet.dart';
import 'package:qe_edu/features/media/presentation/question_media.dart';
import 'package:qe_edu/features/media/presentation/video_view.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/fake_video.dart';
import '../../support/pump_app.dart';
import '../../support/study_db.dart';

class _Picker extends FilePickerService {
  _Picker(this.path);
  final String path;

  @override
  Future<File?> pickMedia() async => File(path);

  @override
  Future<void> forgetPicked() async {}
}

/// Pictures and videos on the question card, and the learner's own.
void main() {
  late Directory root;
  late QeDatabase db;
  late MediaStore store;
  late FakeVideoPlatform video;
  late List<bool> watching;

  setUp(() {
    root = Directory.systemTemp.createTempSync('question_media_test');
    db = memoryDb();
    store = MediaStore(root: root, safetyCopies: Directory('${root.path}/s'));
    VideoPlayerPlatform.instance = video = FakeVideoPlatform();
    watching = [];
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// Puts a fixture in the media folder and returns it as the pack's.
  MediaItem item(
    String fixture, {
    MediaPlace place = MediaPlace.question,
    (int, int)? size = (480, 300),
  }) {
    final name =
        '${'${fixture.length}'.padLeft(64, '0')}${p.extension(fixture)}';
    Directory('${root.path}/media').createSync();
    File('test/fixtures/media/$fixture').copySync('${root.path}/media/$name');
    return MediaItem(
      name: fixture,
      place: place,
      file: name,
      kind: fixture.endsWith('mp4') ? MediaKind.video : MediaKind.image,
      width: size?.$1,
      height: size?.$2,
    );
  }

  Future<void> pumpCard(
    WidgetTester tester,
    List<MediaItem> media, {
    bool revealed = false,
    bool reduceMotion = false,
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    final question = (await tester.runAsync(() async {
      if (await db.select(db.questions).getSingleOrNull() == null) {
        await seedPack(db);
      }
      return db.select(db.questions).getSingle();
    }))!.copyWith(mediaJson: MediaItem.encodeList(media));
    await pumpOnPhone(
      tester,
      QeMotion(
        reduceMotion: reduceMotion,
        child: Scaffold(
          body: QuestionCard(
            question: question,
            sessionId: 1,
            position: 0,
            isRevealed: revealed,
            onReveal: (_, _) {},
            onNext: () {},
            onWatching: watching.add,
          ),
        ),
      ),
      size: size,
      textScale: textScale,
      overrides: [
        dbProvider.overrideWithValue(db),
        mediaStoreProvider.overrideWithValue(store),
      ],
    );
  }

  testWidgets('the options stay where they are while a picture loads', (
    tester,
  ) async {
    await pumpCard(tester, [item('crack.png')]);
    // The first frame: neither the folder nor the file is there yet.
    final before = tester.getTopLeft(find.byType(QeOptionTile).first);
    expect(find.byType(Image), findsNothing);
    await settleDb(tester);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.getTopLeft(find.byType(QeOptionTile).first), before);
    expect(before.dy, greaterThan(200));
    await closeApp(tester);
  });

  testWidgets('a picture of the explanation waits for the answer', (
    tester,
  ) async {
    final media = [item('crack.png', place: MediaPlace.explanation)];
    await pumpCard(tester, media);
    await settleDb(tester);
    expect(find.byType(Image), findsNothing);
    await closeApp(tester);

    await pumpCard(tester, media, revealed: true);
    await settleDb(tester);
    expect(find.byType(Image), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a picture opens on the full screen and closes again', (
    tester,
  ) async {
    await pumpCard(tester, [item('crack.png')]);
    await settleDb(tester);
    await tester.tap(find.bySemanticsLabel('Picture, open full screen'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(watching, [true]);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(watching, [true, false]);
    await closeApp(tester);
  });

  testWidgets('an animated picture plays, unless motion is reduced', (
    tester,
  ) async {
    Future<int> frames({required bool reduceMotion}) async {
      await pumpCard(tester, [item('welding.gif')], reduceMotion: reduceMotion);
      final seen = <Object>{};
      for (var i = 0; i < 12; i++) {
        await settleDb(tester, rounds: 2);
        final raw = tester.widgetList<RawImage>(find.byType(RawImage));
        for (final r in raw) {
          if (r.image case final image?) {
            final bytes = await tester.runAsync(image.toByteData);
            seen.add(Object.hashAll(bytes!.buffer.asUint8List()));
          }
        }
      }
      await closeApp(tester);
      imageCache.clear();
      return seen.length;
    }

    expect(await frames(reduceMotion: false), greaterThan(2));
    expect(await frames(reduceMotion: true), 1);
  });

  testWidgets('a video waits to be started, and says when it plays', (
    tester,
  ) async {
    await pumpCard(tester, [item('welding.mp4', size: null)]);
    await settleDb(tester);
    expect(find.byType(VideoView), findsOneWidget);
    expect(video.calls, isNot(contains('play')));

    await tester.tap(find.byTooltip('Play video'));
    await settleDb(tester, rounds: 2);
    expect(video.calls, contains('play'));
    expect(watching, [true]);

    await tester.tap(find.byTooltip('Full screen'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byTooltip('Full screen'), findsNothing);
    await tester.tap(find.byTooltip('Pause video').last);
    await settleDb(tester, rounds: 2);
    expect(watching, [true, false]);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await closeApp(tester);
    await settleDb(tester, rounds: 2);
    expect(video.calls, contains('dispose'));
  });

  testWidgets('an upright video is shown tall', (tester) async {
    await pumpCard(tester, [item('welding.mp4', size: (1080, 1920))]);
    await settleDb(tester);
    final size = tester.getSize(find.byType(VideoView));
    expect(size.height, greaterThan(size.width));
    await closeApp(tester);
  });

  testWidgets('a video the phone cannot play says so', (tester) async {
    video.broken = true;
    await pumpCard(tester, [item('welding.mp4', size: null)]);
    await settleDb(tester);
    expect(find.byType(MediaUnavailable), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a missing file says so and breaks nothing', (tester) async {
    final lost = item('crack.png');
    File('${root.path}/media/${lost.file}').deleteSync();
    await pumpCard(tester, [lost]);
    await settleDb(tester);
    expect(find.byType(MediaUnavailable), findsOneWidget);
    await closeApp(tester);
  });

  for (final (name, size, scale) in [
    ('at 200 % text', const Size(320, 640), 2.0),
    ('sideways', const Size(780, 360), 1.0),
  ]) {
    testWidgets('everything fits $name', (tester) async {
      await pumpCard(
        tester,
        [
          item('crack.png'),
          item('welding.mp4', size: null),
          item('sideways.jpg', size: (20, 4000)),
          item('welding.gif', place: MediaPlace.explanation, size: (4000, 20)),
        ],
        revealed: true,
        size: size,
        textScale: scale,
      );
      await settleDb(tester);
      expect(tester.takeException(), isNull);
      await closeApp(tester);
    });
  }

  group('own pictures', () {
    Future<ProviderContainer> pumpSheet(
      WidgetTester tester,
      String fixture, {
      double textScale = 1,
    }) async {
      await tester.runAsync(() => seedPack(db));
      await pumpOnPhone(
        tester,
        const Scaffold(body: OwnMediaSheet(questionId: 1)),
        textScale: textScale,
        overrides: [
          dbProvider.overrideWithValue(db),
          mediaStoreProvider.overrideWithValue(store),
          filePickerProvider.overrideWithValue(_Picker(fixture)),
        ],
      );
      await settleDb(tester);
      return ProviderScope.containerOf(
        tester.element(find.byType(OwnMediaSheet)),
      );
    }

    /// Until the file is copied, however long the machine takes.
    Future<void> waitFor(WidgetTester tester, bool Function() done) async {
      for (var i = 0; i < 500 && !done(); i++) {
        await settleDb(tester, rounds: 1);
      }
      expect(done(), isTrue);
    }

    testWidgets('can be added, moved to the explanation and deleted', (
      tester,
    ) async {
      final container = await pumpSheet(
        tester,
        'test/fixtures/media/crack.png',
        textScale: 2,
      );
      List<OwnMedia> own() => container.read(ownMediaProvider(1));
      int files() => Directory('${root.path}/media').listSync().length;

      await tester.tap(find.text('Add picture or video'));
      await waitFor(
        tester,
        () =>
            own().isNotEmpty &&
            find.byType(CircularProgressIndicator).evaluate().isEmpty,
      );
      expect(own().single.item.place, MediaPlace.question);
      expect(files(), 1);
      // Windows deletes no file that is still being read, so the preview has
      // to be on screen first.
      await waitFor(
        tester,
        () => tester
            .widgetList<RawImage>(find.byType(RawImage))
            .any((preview) => preview.image != null),
      );

      await tester.tap(find.text('With the question'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('With the explanation').last);
      await tester.pumpAndSettle();
      await waitFor(
        tester,
        () => own().single.item.place == MediaPlace.explanation,
      );

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await waitFor(tester, () => own().isEmpty && files() == 0);
      await closeApp(tester);
    });

    testWidgets('of a type the app cannot show are refused with the reason', (
      tester,
    ) async {
      await pumpSheet(tester, 'pubspec.yaml');
      await tester.tap(find.text('Add picture or video'));
      await waitFor(
        tester,
        () => find.textContaining('isn’t supported').evaluate().isNotEmpty,
      );
      expect(
        tester.widget<FilledButton>(find.bySubtype<FilledButton>()).onPressed,
        isNotNull,
      );
      await closeApp(tester);
    });
  });
}
