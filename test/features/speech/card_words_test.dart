import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/features/speech/domain/card_words.dart';

Question _card(
  String stem, {
  List<String> options = const ['нож', 'ложка'],
  List<int> correct = const [0],
  String uid = 'w0001',
  String qtype = 'single',
}) => Question(
  id: 1,
  packId: 1,
  topicId: 1,
  questionUid: uid,
  contentHash: '',
  qtype: qtype,
  stem: stem,
  optionsJson: jsonEncode(options),
  correctJson: jsonEncode(correct),
  explanation: '',
  reference: '',
  subtopic: '',
  difficulty: 1,
  tags: '',
  mediaJson: '[]',
  isActive: true,
);

/// Which English words a card can say, and which would give the answer away.
void main() {
  group('the question says', () {
    for (final (stem, words) in [
      ('knife', ['knife']),
      ('knife /naɪf/', ['knife']),
      ('knife [naɪf]', ['knife']),
      // The 2,000-word picture pack.
      ('knife /naɪf/\nbread /bred/', ['knife', 'bread']),
      ('ice cream /ˌaɪs ˈkriːm/', ['ice cream']),
      ('schedule /ˈʃedjuːl/, /ˈskedʒuːl/', ['schedule']),
      ('don’t /dəʊnt/', ['don’t']),
      ('café', ['café']),
      ('knife\n/naɪf/', ['knife']),
      ('1. knife\n2. bread', ['knife', 'bread']),
      ('knife · bread', ['knife', 'bread']),
      ('knife (noun)', ['knife']),
      ('knife /naɪf/ – нож', ['knife']),
      ('knife – a tool that cuts things', ['knife']),
      ('Переведите слово «knife»', ['knife']),
      ('he/she', ['he, she']),
      // A transcription makes a whole phrase a word.
      (
        'it is raining cats and dogs /ɪt ɪz ˈreɪnɪŋ/',
        ['it is raining cats and dogs'],
      ),
      // Ordinary questions.
      ('What is spaced repetition?', <String>[]),
      ('What is NDT?', <String>[]),
      ('Which weld defect is planar and/or linear in form', <String>[]),
      ('Which one is a metal?\nSteel\nWood', <String>[]),
      ('Какой стандарт ISO 9712 действует при 5 mm?', <String>[]),
      ('нож', <String>[]),
      ('سكين', <String>[]),
      ('2 + 2', <String>[]),
      ('', <String>[]),
    ]) {
      test('"$stem": $words', () => expect(questionWords(_card(stem)), words));
    }

    test('a word added by hand, however long it is', () {
      const phrase = 'How long have you been learning English?';
      expect(questionWords(_card(phrase, uid: 'own:1')), [phrase]);
    });

    test('nothing for a true or false statement', () {
      expect(questionWords(_card('Steel rusts', qtype: 'truefalse')), isEmpty);
    });
  });

  group('the answer says', () {
    test('the English word of a card that asks in Russian', () {
      final card = _card(
        'нож',
        options: ['spoon', 'knife /naɪf/'],
        correct: [1],
      );
      expect(questionWords(card), isEmpty);
      expect(answerWords(card), ['knife']);
    });

    test('the word that fills a gap', () {
      final card = _card('Cut it with a ___.', options: ['knife', 'spoon']);
      expect(questionWords(card), isEmpty);
      expect(answerWords(card), ['knife']);
    });

    test('nothing when the question has the word', () {
      expect(answerWords(_card('knife')), isEmpty);
      expect(
        answerWords(_card('Синоним к knife', options: ['blade', 'cup'])),
        isEmpty,
      );
    });

    test('nothing for an ordinary English question', () {
      final card = _card('Which one is a metal?', options: ['Steel', 'Wood']);
      expect(answerWords(card), isEmpty);
    });

    test('nothing when the options are damaged', () {
      expect(answerWords(_card('нож', correct: [7])), isEmpty);
    });
  });

  group('read aloud as a whole:', () {
    for (final (stem, text) in [
      ('What is NDT?', 'What is NDT?'),
      ('Что такое коррозия?', 'Что такое коррозия?'),
      ('A code is ____ by ASME.', 'A code is  …  by ASME.'),
      // Vocabulary cards have buttons for their words.
      ('knife /naɪf/', null),
      ('2 + 2 = ?', null),
      ('', null),
    ]) {
      test('"$stem"', () => expect(questionToRead(_card(stem)), text));
    }

    test('not a translation whose answer is the English word', () {
      expect(questionToRead(_card('нож', options: ['knife', 'cup'])), isNull);
    });

    test('a Russian question whose answer is an English term', () {
      const stem = 'Какой метод самый точный?';
      expect(questionToRead(_card(stem, options: ['Radiography', 'x'])), stem);
    });

    test('true or false statements too', () {
      const stem = 'Steel rusts';
      expect(questionToRead(_card(stem, qtype: 'truefalse')), stem);
    });
  });
}
