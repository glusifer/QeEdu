import 'package:flutter/semantics.dart';

/// Centralized service for triggering screen reader announcements.
class QeSemantics {
  /// Announces a message via the screen reader (e.g., TalkBack or Narrator).
  static void announce(String message) {
    // ignore: deprecated_member_use
    SemanticsService.announce(message, TextDirection.ltr);
  }
}
