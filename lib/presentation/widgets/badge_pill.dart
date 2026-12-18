import 'package:flutter/material.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class BadgePill extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final bool isLive;

  const BadgePill({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark;
    final fg = color ?? AppTheme.neutralPillText;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: AppTheme.neutralPill,
        borderRadius: BorderRadius.circular(AppTheme.radiusBadge),
        border: Border.all(color: AppTheme.neutralPillBorder, width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLive) ...[
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                color: isDark ? Colors.white : const Color(0xFF18181B),
                shape: BoxShape.circle,
              ),
            ),
          ],
          if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: fg,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
