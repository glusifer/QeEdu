import 'package:qe_edu/core/db/qe_database.dart';

import 'routes.dart';

/// Redirects for locations that arrive from outside the app (audit F-02,
/// F-31): reminder payloads, the home-screen widget and `qeedu://` links.
///
/// - `qeedu://session/daily` reaches the router as `/session/daily` from a
///   notification and as `/daily` from an OS deep link (the URI host,
///   `session`, is dropped). Both open the daily session.
/// - Routes that need in-app `extra` data fall back to their parent screen
///   when opened without it, instead of throwing in the builder.
String? deepLinkRedirect(String path, Object? extra) {
  if (path == '/${QeRoutes.session}/daily' || path == '/daily') {
    return '/${QeRoutes.session}';
  }
  if (path == '/${QeRoutes.sessionSummary}' && extra is! Map) {
    return '/${QeRoutes.home}';
  }
  if (_sessionDetail.hasMatch(path) && extra is! Session) {
    return '/${QeRoutes.stats}/sessions';
  }
  return null;
}

final _sessionDetail = RegExp('^/${QeRoutes.stats}/sessions/[^/]+\$');
