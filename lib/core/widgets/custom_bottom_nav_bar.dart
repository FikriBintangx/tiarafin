import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:tiara_fin/core/widgets/glass_card.dart';
import 'package:tiara_fin/core/theme/app_theme.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.icons,
    required this.labels,
    this.compact = true,
  });

  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final List<IconData> icons;
  final List<String> labels;

  /// compact=true menampilkan gaya “pill” kecil (cocok untuk header).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    assert(icons.length == labels.length, 'icons & labels length must match');

    // Glass pill container
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      borderRadius: BorderRadius.circular(22),
      color: kPutihTransparan, // tetap transparan elegan
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(icons.length, (i) {
          final isActive = i == selectedIndex;
          return Expanded(
            child: _NavItem(
              icon: icons[i],
              label: labels[i],
              active: isActive,
              compact: compact,
              onTap: () => onItemSelected(i),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          vertical: compact ? 8 : 10,
          horizontal: compact ? 6 : 10,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: active ? Colors.white.withOpacity(0.14) : Colors.transparent,
          border: active
              ? Border.all(color: Colors.white.withOpacity(0.22), width: 1)
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? 20 : 24,
              color: active ? Colors.white : kTextSecondary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? Colors.white : kTextSecondary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
