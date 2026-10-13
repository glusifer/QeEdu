import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/features/learning/domain/option_order.dart';

void main() {
  const options = ['Alpha', 'Bravo', 'Charlie', 'Delta', 'Echo'];

  List<int> order({
    List<String> opts = options,
    String qtype = 'single',
    int session = 7,
    int position = 0,
  }) => optionOrder(
    options: opts,
    qtype: qtype,
    questionUid: 'q-1',
    sessionId: session,
    position: position,
  );

  test('same uid, session and position give the same order', () {
    expect(order(), order());
    expect(order()..sort(), [0, 1, 2, 3, 4]);
  });

  test('a re-ask at a later position gets a new order', () {
    final orders = {for (var p = 0; p < 10; p++) order(position: p).join()};
    expect(orders.length, greaterThan(1));
  });

  test('"All of the above" pins the whole question to authored order', () {
    for (var p = 0; p < 20; p++) {
      expect(order(opts: ['A', 'B', 'C', '  All of the ABOVE '], position: p), [
        0,
        1,
        2,
        3,
      ]);
    }
  });

  test('every exemption phrase pins the order', () {
    for (final phrase in [
      'none of the above',
      'both a and b',
      'a and b',
      'true',
      'false',
    ]) {
      for (var p = 0; p < 20; p++) {
        expect(order(opts: ['x', 'y', 'z', phrase], position: p), [
          0,
          1,
          2,
          3,
        ], reason: phrase);
      }
    }
  });

  test('truefalse never shuffles', () {
    for (var p = 0; p < 20; p++) {
      expect(order(opts: ['Yes', 'No'], qtype: 'truefalse', position: p), [
        0,
        1,
      ]);
    }
  });
}
