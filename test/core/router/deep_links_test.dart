import 'package:flutter_test/flutter_test.dart';
import 'package:qe_edu/core/db/qe_database.dart';
import 'package:qe_edu/core/router/deep_links.dart';

void main() {
  test('the daily-session link opens the session route (F-02)', () {
    // From a reminder payload, and from the OS (host "session" dropped).
    expect(deepLinkRedirect('/session/daily', null), '/session');
    expect(deepLinkRedirect('/daily', null), '/session');
  });

  test('routes that need in-app data fall back instead of crashing (F-31)', () {
    expect(deepLinkRedirect('/sessionSummary', null), '/home');
    expect(deepLinkRedirect('/stats/sessions/1', null), '/stats/sessions');
    expect(
      deepLinkRedirect('/stats/sessions/1', 'not a session'),
      '/stats/sessions',
    );
  });

  test('ordinary navigation is left alone', () {
    expect(deepLinkRedirect('/home', null), isNull);
    expect(deepLinkRedirect('/session', null), isNull);
    expect(deepLinkRedirect('/sessionSummary', <String, dynamic>{}), isNull);
    const session = Session(
      id: 1,
      startedAt: 0,
      mode: 'daily',
      state: 'finished',
      queueJson: '[]',
      singleRun: false,
      plannedCount: 0,
      answeredCount: 0,
      correctCount: 0,
      xpEarned: 0,
    );
    expect(deepLinkRedirect('/stats/sessions/1', session), isNull);
  });
}
