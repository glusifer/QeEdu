import 'package:material_ui/material_ui.dart';

import '../theme/qe_tokens.dart';

/// v2 "Deep Titanium" expressive surface — the biggest, most prominent card
/// (Home's Daily Goal, Profile's level banner). Subtle vertical gradient,
/// a soft corner highlight, and an optional primary-color glow.
class QeHeroCard extends StatelessWidget {
  final Widget child;
  final bool glow;
  final EdgeInsetsGeometry? padding;

  const QeHeroCard({
    super.key,
    required this.child,
    this.glow = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.surfaceContainerHigh,
            colorScheme.surfaceContainer,
          ],
        ),
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: QeBorderRadius.xl,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.35),
                  blurRadius: 24,
                  spreadRadius: -4,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: QeBorderRadius.xl,
        child: Stack(
          // Content spans the card's width; a loose Stack shrank it to its
          // natural size and parked it at the start (Profile screenshot).
          fit: StackFit.passthrough,
          children: [
            // Soft top-left highlight, approximating the design system's
            // glass radial-gradient overlay.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topLeft,
                    radius: 1.4,
                    colors: [
                      Colors.white.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: padding ?? const EdgeInsets.all(QeSpace.xxl),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}
