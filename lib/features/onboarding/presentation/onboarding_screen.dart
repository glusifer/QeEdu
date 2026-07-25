import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qe_edu/core/settings/settings_providers.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const QeAppBar(title: 'Welcome'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const QeEmptyState(
              title: 'Onboarding',
              hint: 'Welcome to QE Edu!',
              icon: Icons.waving_hand,
            ),
            const SizedBox(height: 24),
            QePrimaryButton(
              label: 'Get Started',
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
