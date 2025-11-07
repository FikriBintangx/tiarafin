import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.borderWidth = 1,
    this.blur = 24,
    this.borderRadius,
  });

  final Widget? child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final double blur;

  /// Bisa BorderRadius **atau** int (backward compatible)
  final dynamic borderRadius;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius;
    if (borderRadius is int || borderRadius is double) {
      radius = BorderRadius.circular(borderRadius.toDouble());
    } else if (borderRadius is BorderRadius) {
      radius = borderRadius as BorderRadius;
    } else {
      radius = BorderRadius.circular(20);
    }

    final bg = color ?? Colors.white.withOpacity(0.10);
    final stroke = borderColor ?? Colors.white.withOpacity(0.18);

    return Container(
      margin: margin,
      width: width,
      height: height,
      decoration: BoxDecoration(borderRadius: radius),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  bg.withOpacity(0.75),
                  bg.withOpacity(0.35),
                ],
              ),
              border: Border.all(color: stroke, width: borderWidth),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
