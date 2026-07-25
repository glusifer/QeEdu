// lib/features/widget/presentation/qe_tray_service.dart
//
// F9-12 — Windows system-tray badge service.
//
// Lifecycle:
//   1. [init] called once from [main.dart] after ProviderScope is up (Windows only).
//   2. Listens to [homeStateProvider] via ProviderContainer.listen().
//   3. Updates tooltip/menu on every HomeState change.
//   4. Left-click on tray icon → bring window to front.
//   5. Right-click context menu:
//        • "🔥 Streak: N"  [disabled info label]
//        • "📅 Due: N"     [disabled info label]
//        • ─────────────
//        • "Start Daily Session" → bring to front + go /session?mode=daily
//        • ─────────────
//        • "Quit qeEdu"   → windowManager.close()
//
// Per the approved plan defaults:
//   - Tray exits when the main window closes (no background process).
//   - Left-click = bring to foreground.
//   - "Start Daily Session" = bring to front + navigate.

import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/features/home/presentation/providers/home_state_provider.dart';

/// Windows system-tray service for F9-12.
///
/// Singleton — access via [QeTrayService.instance].
class QeTrayService with TrayListener {
  QeTrayService._();

  /// Singleton instance.
  static final QeTrayService instance = QeTrayService._();

  ProviderSubscription<HomeState>? _sub;

  bool get _isWindows => Platform.isWindows;

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  /// Initialise the tray icon and start listening to [homeStateProvider].
  ///
  /// Call once from [main.dart] after [ProviderScope] is ready.
  /// No-op on non-Windows platforms.
  Future<void> init(ProviderContainer container) async {
    if (!_isWindows) return;

    // Set the tray icon (16×16 + 32×32 embedded in assets/icons/tray_icon.ico)
    await trayManager.setIcon('assets/icons/tray_icon.ico');
    await _updateTray(container.read(homeStateProvider));

    // Watch for state changes
    _sub = container.listen<HomeState>(
      homeStateProvider,
      (_, next) async => _updateTray(next),
      fireImmediately: false,
    );

    trayManager.addListener(this);
  }

  /// Clean up listener and destroy the tray icon.  Call on app shutdown.
  Future<void> dispose() async {
    _sub?.close();
    trayManager.removeListener(this);
    if (_isWindows) {
      await trayManager.destroy();
    }
  }

  // ── Tray update ───────────────────────────────────────────────────────────

  Future<void> _updateTray(HomeState state) async {
    if (!_isWindows) return;

    final tooltip =
        'QE Edu  •  🔥 ${state.streakCurrent} streak  •  📅 ${state.dueNowCount} due';
    await trayManager.setToolTip(tooltip);

    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(
            key: 'streak_info',
            label: '🔥  Streak: ${state.streakCurrent}',
            disabled: true,
          ),
          MenuItem(
            key: 'due_info',
            label: '📅  Due: ${state.dueNowCount}',
            disabled: true,
          ),
          MenuItem.separator(),
          MenuItem(key: 'start_session', label: 'Start Daily Session'),
          MenuItem.separator(),
          MenuItem(key: 'quit', label: 'Quit QE Edu'),
        ],
      ),
    );
  }

  // ── TrayListener callbacks ────────────────────────────────────────────────

  /// Left-click: bring the main window to the foreground.
  @override
  void onTrayIconMouseDown() {
    _bringToFront();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'start_session':
        _bringToFront();
        // Navigate to Daily Session via the global GoRouter (rootNavigatorKey).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          rootNavigatorKey.currentContext?.go(
            '/${QeRoutes.session}',
            extra: <String, dynamic>{'mode': 'daily'},
          );
        });

      case 'quit':
        windowManager.close();
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<void> _bringToFront() async {
    await windowManager.show();
    await windowManager.focus();
  }
}
