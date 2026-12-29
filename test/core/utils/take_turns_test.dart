import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/utils/take_turns.dart';

void main() {
  test('each list gives one item in turn, in its own order', () {
    expect(
      takeTurns([
        ['a1', 'a2', 'a3'],
        ['b1', 'b2', 'b3'],
      ], 5),
      ['a1', 'b1', 'a2', 'b2', 'a3'],
    );
  });

  test('a list that runs out is skipped', () {
    expect(
      takeTurns([
        ['a1'],
        <String>[],
        ['c1', 'c2', 'c3'],
      ], 10),
      ['a1', 'c1', 'c2', 'c3'],
    );
  });

  test('one list keeps its order, and nothing gives nothing', () {
    expect(
      takeTurns([
        [1, 2, 3],
      ], 2),
      [1, 2],
    );
    expect(takeTurns(<List<int>>[], 5), isEmpty);
    expect(
      takeTurns([
        [1],
      ], 0),
      isEmpty,
    );
  });
}
