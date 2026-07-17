import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings_providers.dart';
import '../../../core/theme/qe_tokens.dart';
import '../../../core/widgets/qe_primary_button.dart';

/// Minimal functional onboarding (plan §6.3, placeholder level for M2).
///
/// The full 3-page flow with goal setup and reminder opt-in arrives in M24.
/// Until then this screen must still let the user complete onboarding,
/// otherwise the router redirect gate (§9.4) traps them here.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QeSpace.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.school_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: QeSpace.xl),
              Text(
                'Welcome to qeEdu',
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: QeSpace.sm),
              Text(
                'Learn engineering certifications with daily practice '
                'and spaced repetition.',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: QeSpace.xxxl),
              QePrimaryButton(
                label: 'Start learning',
                onPressed: () {
                  // Router watches onboardingProvider and redirects to /home.
                  ref.read(onboardingProvider.notifier).completeOnboarding();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
