import 'package:flutter/material.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const QeAppBar(title: 'Welcome'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const QeEmptyState(
              title: 'Onboarding',
              hint: 'Welcome to qeEdu!',
              icon: Icons.waving_hand,
            ),
            const SizedBox(height: 24),
            QePrimaryButton(
              label: 'Get Started',
              onPressed: () {
                // In a real app this would set a flag in SharedPreferences
                context.goNamed(QeRoutes.home);
              },
            ),
          ],
        ),
      ),
    );
  }
}
