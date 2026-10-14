import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// The reading direction of pack content (stems, options, explanations),
/// judged from the text itself rather than the app language: an English
/// pack read with the Arabic UI must stay left-to-right, or its
/// punctuation jumps to the wrong end ("?What is…").
TextDirection contentDirection(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
