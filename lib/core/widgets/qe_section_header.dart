import 'package:flutter/material.dart';
import '../theme/qe_tokens.dart';

class QeSectionHeader extends StatelessWidget {
  final String title;

  const QeSectionHeader({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: QeSpace.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
