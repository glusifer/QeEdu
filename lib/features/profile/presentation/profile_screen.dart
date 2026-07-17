import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qe_edu/core/router/routes.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.goNamed(QeRoutes.settings),
          ),
        ],
      ),
      body: const Center(child: Text('ProfileScreen Stub')),
    );
  }
}
