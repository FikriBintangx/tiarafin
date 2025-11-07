import 'dart:ui';
import 'package:flutter/material.dart';

class Glassmorphism extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double radius;
  final double border;
  final Color borderColor;
  final LinearGradient linearGradient;
  final double? width;
  final double? height;

  const Glassmorphism({
    super.key,
    required this.child,
    this.blur = 10.0,
    this.opacity = 0.15,
    this.radius = 16.0,
    this.border = 1.0,
    this.borderColor = Colors.white,
    required this.linearGradient,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: linearGradient,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            color: borderColor.withOpacity(0.2),
            width: border,
          ),
        ),
        child: Stack(
          children: [
            // efek blur di background
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Container(
                color: Colors.white.withOpacity(opacity),
              ),
            ),
            // isi konten
            child,
          ],
        ),
      ),
    );
  }
}
