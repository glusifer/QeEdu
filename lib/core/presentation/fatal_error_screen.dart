import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qe_edu/core/logging/qe_log.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/l10n/app_localizations.dart';
import 'package:qe_edu/l10n/localizations_delegates.dart';

class FatalErrorScreen extends StatelessWidget {
  final Object error;
  final StackTrace? stackTrace;

  const FatalErrorScreen({super.key, required this.error, this.stackTrace});

  @override
  Widget build(BuildContext context) {
    final logDetails = QeLog.exportLogs();
    final fullDetails = logDetails.isNotEmpty
        ? logDetails
        : 'Error: $error\n${stackTrace ?? ""}';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: qeLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Builder gives a context below MaterialApp, so l10n resolves.
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFF121212),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.redAccent,
                    size: 64,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.appFailedToStart,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.errorWithDetails('$error'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          fullDetails,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: fullDetails));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(context.l10n.errorDetailsCopied),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: Text(context.l10n.copyDetails),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
