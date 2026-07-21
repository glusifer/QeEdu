import 'package:flutter/material.dart';
import 'package:qe_edu/core/theme/qe_tokens.dart';
import 'package:qe_edu/core/widgets/qe_widgets.dart';
import 'package:qe_edu/core/utils/l10n_extension.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  int _segmentedValue = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const QeAppBar(title: 'QE Dev Gallery'),
      body: ListView(
        padding: const EdgeInsets.all(QeSpace.lg),
        children: [
          const QeSectionHeader(title: 'Panels & Tiles'),
          const QePanel(
            child: Text(context.l10n.thisIsAQepanelItHasACustomBackgroundColorAndSmallBorderRadius),
          ),
          const SizedBox(height: QeSpace.md),
          const QeStatTile(
            value: '1,234',
            caption: 'Total Reviews',
            icon: Icons.star,
          ),
          const SizedBox(height: QeSpace.md),
          const QeExpansionCard(
            title: 'Expandable Card',
            child: Text(context.l10n.thisContentIsRevealedWhenExpanded),
          ),

          const SizedBox(height: QeSpace.xl),
          const QeDividerCategory(label: 'Buttons'),
          const SizedBox(height: QeSpace.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              QePrimaryButton(
                label: 'Primary',
                onPressed: () => QeSnack.show(context, 'Primary clicked'),
              ),
              QeSecondaryButton(
                label: 'Secondary',
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: QeSpace.md),
          QeDestructiveButton(
            label: 'Destructive / Dialog',
            onPressed: () => QeConfirmDialog.show(
              context,
              title: 'Delete Data',
              content: 'Are you sure you want to delete everything?',
            ),
          ),

          const SizedBox(height: QeSpace.xl),
          const QeSectionHeader(title: 'Inputs'),
          const QeTextField(
            label: 'Standard Input',
          ),
          const SizedBox(height: QeSpace.md),
          QeTextField.numeric(
            label: 'Numeric Input',
          ),
          const SizedBox(height: QeSpace.md),
          QeSegmented<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text(context.l10n.one)),
              ButtonSegment(value: 1, label: Text(context.l10n.two)),
            ],
            selected: {_segmentedValue},
            onSelectionChanged: (val) {
              setState(() => _segmentedValue = val.first);
            },
          ),

          const SizedBox(height: QeSpace.xl),
          const QeDividerCategory(label: 'States & Indicators'),
          const SizedBox(height: QeSpace.lg),
          const Center(
            child: QeProgressRing(
              progress: 0.75,
              valueText: '75%',
            ),
          ),
          const SizedBox(height: QeSpace.md),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              QeBadgeChip(label: 'Due', count: '12'),
              SizedBox(width: QeSpace.sm),
              QeBadgeChip(label: 'Weak', count: '3'),
            ],
          ),
          const SizedBox(height: QeSpace.md),
          const QeSkeleton(height: 100),
          const SizedBox(height: QeSpace.md),
          const QeEmptyState(
            title: 'No data yet',
            hint: 'Import a pack to get started.',
            icon: Icons.inbox,
          ),
        ],
      ),
    );
  }
}
