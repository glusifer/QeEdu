import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const QeAppBar(title: 'Library'),
      body: const Center(
        child: QeEmptyState(
          title: 'Coming soon',
          hint: 'This screen is under construction.',
          icon: Icons.construction,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/${QeRoutes.import}'),
        child: const Icon(Icons.file_upload),
      ),
    );
  }
}
