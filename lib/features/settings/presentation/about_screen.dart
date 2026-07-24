import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';
  String _buildNumber = '';

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) {
      setState(() {
        _version = info.version;
        _buildNumber = info.buildNumber;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const QeAppBar(title: 'About qeEdu'),
      body: ListView(
        padding: const EdgeInsets.all(QeSpace.lg),
        children: [
          Center(
            child: Icon(
              Icons.school,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: QeSpace.md),
          Center(
            child: Text(
              'qeEdu',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Center(
            child: Text(
              'Version $_version ($_buildNumber)',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: QeSpace.xl),
          const Text(
            'Engineering certification preparation app utilizing spaced repetition.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: QeSpace.xl),
          ListTile(
            leading: const Icon(Icons.description),
            title: Text(context.l10n.openSourceLicenses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'qeEdu',
                applicationVersion: _version,
                applicationIcon: const Icon(Icons.school, size: 40),
              );
            },
          ),
        ],
      ),
    );
  }
}
