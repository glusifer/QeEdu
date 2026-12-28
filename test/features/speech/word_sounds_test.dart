import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/learning/presentation/widgets/question_card.dart';
import 'package:qe_edu/features/speech/data/word_speaker.dart';
import 'package:qe_edu/features/speech/presentation/word_sounds.dart';

import '../../support/fake_speaker.dart';
import '../../support/pump_app.dart';
import '../../support/study_db.dart';

/// The buttons that say the words of a card.
void main() {
  late QeDatabase db;
  late FakeSpeaker speaker;
  late List<bool> listening;

  setUp(() {
    db = memoryDb();
    speaker = FakeSpeaker();
    listening = [];
  });
  tearDown(() => db.close());

  Future<void> pumpCard(
    WidgetTester tester,
    String stem, {
    List<String> options = const ['нож', 'ложка'],
    bool revealed = false,
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    final question = (await tester.runAsync(() async {
      if (await db.select(db.questions).getSingleOrNull() == null) {
        await seedPack(db);
      }
      return db.select(db.questions).getSingle();
    }))!.copyWith(stem: stem, optionsJson: jsonEncode(options));
    await pumpOnPhone(
      tester,
      Scaffold(
        body: QuestionCard(
          question: question,
          sessionId: 1,
          position: 0,
          isRevealed: revealed,
          onReveal: (_, _) {},
          onNext: () {},
          onListening: listening.add,
        ),
      ),
      textScale: textScale,
      locale: locale,
      overrides: [
        dbProvider.overrideWithValue(db),
        wordSpeakerProvider.overrideWithValue(speaker),
      ],
    );
    await tester.pump();
  }

  final buttons = find.descendant(
    of: find.byType(WordSounds),
    matching: find.bySubtype<FilledButton>(),
  );

  testWidgets('each word of a card has its own button', (tester) async {
    await pumpCard(tester, 'knife /naɪf/\nbread /bred/');
    expect(buttons, findsNWidgets(2));
    await tester.tap(find.widgetWithText(FilledButton, 'bread'));
    expect(speaker.said, ['bread']);
    expect(listening, [true]);

    // The next word cuts the first one off; the clock stands still until the
    // last one ends.
    await tester.tap(find.widgetWithText(FilledButton, 'knife'));
    await tester.pump();
    expect(speaker.said, ['bread', 'knife']);
    expect(listening, [true, true]);
    expect(find.byIcon(Icons.graphic_eq), findsOneWidget);
    speaker.end();
    await tester.pump();
    expect(listening, [true, true, false]);
    expect(find.byIcon(Icons.graphic_eq), findsNothing);
  });

  testWidgets('a word that is the answer waits until the card is answered', (
    tester,
  ) async {
    const options = ['knife', 'spoon'];
    await pumpCard(tester, 'нож', options: options);
    expect(buttons, findsNothing);
    await pumpCard(tester, 'нож', options: options, revealed: true);
    await tester.pumpAndSettle();
    expect(buttons, findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'knife'));
    expect(speaker.said, ['knife']);
    speaker.end();
    await tester.pump();
  });

  group('an ordinary question', () {
    const stem = 'What is spaced repetition?';
    const options = ['A technique', 'A book'];

    testWidgets('is read aloud, and a second tap stops it', (tester) async {
      await pumpCard(tester, stem, options: options);
      await tester.tap(find.widgetWithText(FilledButton, 'Listen'));
      await tester.pump();
      expect(speaker.said, [stem]);
      expect(speaker.languages, ['en-GB']);
      expect(listening, [true]);
      await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
      await tester.pump();
      expect(speaker.said, [stem]);
      expect(listening, [true, false]);
      expect(find.widgetWithText(FilledButton, 'Listen'), findsOneWidget);
    });

    testWidgets('goes quiet when it is answered', (tester) async {
      await pumpCard(tester, stem, options: options);
      await tester.tap(buttons);
      await tester.pump();
      await pumpCard(tester, stem, options: options, revealed: true);
      expect(speaker.stops, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('is read in the language of its pack', (tester) async {
      await tester.runAsync(() async {
        await seedPack(db);
        await db
            .update(db.packs)
            .write(const PacksCompanion(language: Value('de')));
      });
      await pumpCard(tester, 'Was ist Korrosion?', options: options);
      await settleDb(tester);
      await tester.tap(buttons);
      await pumpCard(tester, 'Что такое коррозия?', options: options);
      await settleDb(tester);
      await tester.tap(buttons);
      expect(speaker.languages, ['de', 'ru']);
      speaker.end(SpeechOutcome.noVoice);
      await tester.pump();
      expect(find.textContaining('no voice for this language'), findsOneWidget);
    });
  });

  testWidgets('a word goes on when the card is answered', (tester) async {
    await pumpCard(tester, 'knife');
    await tester.tap(buttons);
    await tester.pump();
    await pumpCard(tester, 'knife', revealed: true);
    expect(speaker.stops, 0);
    speaker.end();
    await tester.pumpAndSettle();
  });

  testWidgets('leaving the card stops the word', (tester) async {
    await pumpCard(tester, 'knife');
    await tester.tap(buttons);
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(speaker.stops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changing the word stops the old one', (tester) async {
    await pumpCard(tester, 'knife');
    await tester.tap(buttons);
    await tester.pump();
    await pumpCard(tester, 'fork');
    await tester.pump();
    expect(speaker.stops, 1);
    expect(find.byIcon(Icons.graphic_eq), findsNothing);
    expect(listening, [true, false]);
  });

  testWidgets('without a voice it says so and leads to the settings', (
    tester,
  ) async {
    await pumpCard(tester, 'knife');
    await tester.tap(buttons);
    speaker.end(SpeechOutcome.noVoice);
    await tester.pump();
    expect(find.textContaining('no English voice'), findsOneWidget);
    await tester.tap(find.text('Voice settings'));
    expect(speaker.settingsOpened, 1);

    // The next try starts clean.
    await tester.tap(buttons);
    await tester.pump();
    expect(find.textContaining('no English voice'), findsNothing);
    speaker.end(SpeechOutcome.muted);
    await tester.pump();
    expect(find.textContaining('media volume is off'), findsOneWidget);
    expect(find.text('Voice settings'), findsNothing);
  });

  testWidgets('another accent is mentioned once', (tester) async {
    await pumpCard(tester, 'knife');
    await tester.tap(buttons);
    speaker.end(SpeechOutcome.otherAccent);
    await tester.pump();
    expect(find.textContaining('no British voice'), findsOneWidget);
    await tester.tap(buttons);
    speaker.end(SpeechOutcome.otherAccent);
    await tester.pump();
    expect(find.textContaining('no British voice'), findsNothing);
  });

  testWidgets('it fits at 200 % text, in Arabic too, and has a spoken label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpCard(
      tester,
      'it is raining cats and dogs /ˈreɪnɪŋ/\nbread /bred/',
      textScale: 2,
      locale: const Locale('ar'),
    );
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('استمع.*bread')), findsOneWidget);
    expect(tester.getSize(buttons.last).height, greaterThanOrEqualTo(48));
    semantics.dispose();
  });

  group('the phone', () {
    const channel = MethodChannel('qe_edu/speech');
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    for (final outcome in SpeechOutcome.values) {
      test('can answer ${outcome.name}', () async {
        MethodCall? call;
        messenger.setMockMethodCallHandler(channel, (c) async {
          call = c;
          return outcome.name;
        });
        expect(await WordSpeaker().speak('knife', 'en-GB'), outcome);
        expect(call!.method, 'speak');
        expect(call!.arguments, {'text': 'knife', 'language': 'en-GB'});
      });
    }

    test('that has no speech at all gives an error, not a crash', () async {
      expect(await WordSpeaker().speak('knife', 'en-GB'), SpeechOutcome.failed);
      await WordSpeaker().stop();
      await WordSpeaker().openVoiceSettings();
    });
  });
}
