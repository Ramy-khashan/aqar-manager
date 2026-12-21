import 'dart:ui';

import 'package:flutter/material.dart';

import '../utils/constants/app_colors.dart';

/// iOS and macOS get the translucent "liquid glass" look; Android gets Material 3.
bool isCupertino(BuildContext context) {
  final p = Theme.of(context).platform;
  return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
}

/// Frosted, translucent surface: blur + tinted fill + a light top edge.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.border = true,
    this.shadow = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final bool border;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final sigma = isCupertino(context) ? 30.0 : 20.0;
    Widget glass = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.cardColor(
              context,
            ).withValues(alpha: dark ? .66 : .74),
            borderRadius: borderRadius,
            border: border
                ? Border.all(
                    color: Colors.white.withValues(alpha: dark ? .12 : .55),
                    width: .8,
                  )
                : null,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: dark ? .06 : .22),
                Colors.white.withValues(alpha: 0),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
    if (shadow) {
      glass = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? .45 : .12),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: glass,
      );
    }
    return glass;
  }
}
