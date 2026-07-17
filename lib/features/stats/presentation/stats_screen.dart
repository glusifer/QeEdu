import 'package:flutter/material.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: QeAppBar(title: 'Stats'),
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
