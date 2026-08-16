import 'dart:ui';

import 'package:flutter/material.dart';

/// iOS-style floating glassmorphism navigation bar.
///
/// Creates a dock-like floating navigation bar with:
/// - Rounded capsule/pill shape
/// - Backdrop blur effect (frosted glass)
/// - Semi-transparent background with theme adaptation
/// - Subtle shadow for elevation
/// - Edge highlight for depth
/// - Bottom and side margins for floating appearance
class GlassmorphismNavigationBar extends StatelessWidget {
  final Widget child;
  final double blurSigma;
  final double backgroundOpacity;
  final bool enableEffect;
  final double borderRadius;
  final EdgeInsets margin;

  const GlassmorphismNavigationBar({
    super.key,
    required this.child,
    this.blurSigma = 15.0,
    this.backgroundOpacity = 0.75,
    this.enableEffect = true,
    this.borderRadius = 28.0,
    this.margin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
  });

  @override
  Widget build(BuildContext context) {
    if (!enableEffect) {
      return Padding(
        padding: margin,
        child: child,
      );
    }

    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // iOS-style opacity adjustment
    final effectiveOpacity = isDark
        ? backgroundOpacity * 0.80
        : backgroundOpacity * 0.90;

    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
            tileMode: TileMode.clamp,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainer.withOpacity(effectiveOpacity),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.white.withOpacity(0.3),
                width: 1.0,
              ),
              boxShadow: [
                // Main shadow
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.3 : 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                  spreadRadius: 0,
                ),
                // Subtle inner glow
                BoxShadow(
                  color: Colors.white.withOpacity(isDark ? 0.03 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -1),
                  spreadRadius: -2,
                ),
              ],
              // Top edge highlight
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(isDark ? 0.08 : 0.15),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.3],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
