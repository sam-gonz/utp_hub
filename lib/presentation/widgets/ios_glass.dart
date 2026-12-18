import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Compatibility wrapper for existing callers, using the shared matte surface.
class IosGlassBox extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final bool hasBlur;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Gradient? customGradient;
  final List<BoxShadow>? customShadows;
  const IosGlassBox({
    super.key,
    required this.child,
    this.radius = AppTheme.radiusCard,
    this.blur = 20,
    this.hasBlur = false,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.customGradient,
    this.customShadows,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: padding,
    margin: margin,
    decoration: AppTheme.glassDecoration(
      radius: radius,
      gradient: customGradient,
      shadows: customShadows,
    ),
    child: child,
  );
}
