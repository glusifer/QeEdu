import 'dart:math';

import 'package:qe_edu/features/learning/domain/fnv_hash.dart';
import 'package:qe_edu/features/learning/domain/qtypes.dart';

/// Options that make a question depend on authored order (spec §13.4.5).
const _orderSensitive = {
  'all of the above',
  'none of the above',
  'both a and b',
  'a and b',
  'true',
  'false',
};

/// Display order of a question's options, as indices into [options]
/// (spec §13.4.4–13.4.5).
///
/// Fisher-Yates seeded with `fnv1a32("uid|sessionId|position")`, so the same
/// question gets the same order at the same position and a new order when
/// re-asked later. `truefalse` questions, and any question with an option
/// such as "All of the above", keep their authored order entirely.
List<int> optionOrder({
  required List<String> options,
  required String qtype,
  required String questionUid,
  required int sessionId,
  required int position,
}) {
  final order = List.generate(options.length, (i) => i);
  if (qtype == QTypes.truefalse) return order;
  if (options.any((o) => _orderSensitive.contains(o.trim().toLowerCase()))) {
    return order;
  }
  final seed = fnv1a32('$questionUid|$sessionId|$position');
  return order..shuffle(Random(seed));
}
