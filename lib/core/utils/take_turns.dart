/// The first [limit] items when each of [lists] gives one in turn. A list that
/// has run out is skipped; items of one list keep their order.
List<T> takeTurns<T>(List<List<T>> lists, int limit) {
  final result = <T>[];
  for (var round = 0; result.length < limit; round++) {
    var given = false;
    for (final list in lists) {
      if (round >= list.length) continue;
      if (result.length == limit) break;
      result.add(list[round]);
      given = true;
    }
    if (!given) break;
  }
  return result;
}
