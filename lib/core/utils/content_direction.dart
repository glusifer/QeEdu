import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// The reading direction of pack content (stems, options, explanations),
/// judged from the text itself rather than the app language: an English
/// pack read with the Arabic UI must stay left-to-right, or its
/// punctuation jumps to the wrong end ("?What is…").
TextDirection contentDirection(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;

/// Aligns content text to the start edge of the UI (the right in Arabic),
/// whatever the content's own direction: left-to-right text in an RTL
/// layout would otherwise hug the far side, next to whatever is there.
TextAlign contentAlign(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? TextAlign.right
    : TextAlign.left;
