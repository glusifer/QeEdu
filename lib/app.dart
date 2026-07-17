import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/router/app_router.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/theme/qe_motion.dart';
import 'package:qe_edu/core/theme/qe_theme.dart';

/// The root widget of the qeEdu application.
class QeApp extends ConsumerWidget {
  const QeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final reduceMotion = ref.watch(reduceMotionProvider);

    return QeMotion(
      reduceMotion: reduceMotion,
      child: MaterialApp.router(
        title: 'qeEdu',
        debugShowCheckedModeBanner: false,
        theme: QeTheme.lightTheme,
        darkTheme: QeTheme.darkTheme,
        themeMode: themeMode,
        routerConfig: router,
      ),
    );
  }
}
