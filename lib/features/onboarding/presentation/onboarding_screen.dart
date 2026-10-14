import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: QeAppBar(title: context.l10n.welcome),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QeEmptyState(
              title: context.l10n.onboarding,
              hint: context.l10n.welcomeToQeEdu,
              icon: Icons.waving_hand,
            ),
            const SizedBox(height: 24),
            QePrimaryButton(
              label: context.l10n.getStarted,
              onPressed: () {
                // Persists the flag; the router watches onboardingProvider
                // and its redirect then sends the user to /home.
                ref.read(onboardingProvider.notifier).completeOnboarding();
              },
            ),
          ],
        ),
      ),
    );
  }
}
