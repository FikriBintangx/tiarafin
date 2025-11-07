import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';

class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.text,
    this.onPressed, // ✅ sekarang nullable
    this.icon,
    this.color,
    this.textColor = Colors.white,
    this.borderRadius,
    this.padding,
  });

  final String text;
  final VoidCallback? onPressed; // ✅ fix di sini
  final IconData? icon;
  final Color? color;
  final Color textColor;
  final dynamic borderRadius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius;
    if (borderRadius is int || borderRadius is double) {
      radius = BorderRadius.circular(borderRadius.toDouble());
    } else if (borderRadius is BorderRadius) {
      radius = borderRadius as BorderRadius;
    } else {
      radius = BorderRadius.circular(16);
    }

    final bool isDisabled = onPressed == null;

    return Opacity(
      opacity: isDisabled ? 0.6 : 1.0, // efek transparan kalau disable
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: InkWell(
            onTap: isDisabled ? null : onPressed, // ✅ cek aman
            splashColor: Colors.white.withOpacity(0.1),
            highlightColor: Colors.white.withOpacity(0.05),
            child: Container(
              padding: padding ??
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: (color ?? kBiruPastel.withOpacity(0.25)),
                borderRadius: radius,
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: textColor, size: 18),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
