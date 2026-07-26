import 'dart:collection';
import 'package:flutter/foundation.dart';

class QeLogEntry {
  final DateTime timestamp;
  final String level;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;

  QeLogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
  });

  @override
  String toString() {
    final errStr = error != null ? ' | Error: $error' : '';
    return '[${timestamp.toIso8601String()}] [$level] $message$errStr';
  }
}

class QeLog {
  static const int maxCapacity = 200;
  static final Queue<QeLogEntry> _buffer = Queue<QeLogEntry>();

  static List<QeLogEntry> get logs => List.unmodifiable(_buffer);

  static void add(
    String level,
    String message, [
    Object? error,
    StackTrace? stackTrace,
  ]) {
    final entry = QeLogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );

    if (_buffer.length >= maxCapacity) {
      _buffer.removeFirst();
    }
    _buffer.add(entry);

    if (kDebugMode) {
      debugPrint(entry.toString());
      if (stackTrace != null) {
        debugPrint(stackTrace.toString());
      }
    }
  }

  static void info(String message) => add('INFO', message);
  static void warning(String message, [Object? error, StackTrace? stack]) =>
      add('WARN', message, error, stack);
  static void error(String message, [Object? error, StackTrace? stack]) =>
      add('ERROR', message, error, stack);

  static String exportLogs() {
    return _buffer.map((e) => e.toString()).join('\n');
  }

  static void clear() {
    _buffer.clear();
  }
}
