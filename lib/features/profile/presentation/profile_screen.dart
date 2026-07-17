import 'package:flutter/material.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: QeAppBar(title: 'Profile'),
      body: Center(
        child: QeEmptyState(
          title: 'Coming soon',
          hint: 'This screen is under construction.',
          icon: Icons.construction,
        ),
      ),
    );
  }
}
