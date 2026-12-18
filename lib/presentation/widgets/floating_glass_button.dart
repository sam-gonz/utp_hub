import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';

class FloatingGlassButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? textColor;
  final Color? backgroundColor;
  final double size;
  final String? tooltip;
  const FloatingGlassButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.iconColor,
    this.textColor,
    this.backgroundColor,
    this.size = 48,
    this.tooltip,
  });
  @override
  Widget build(BuildContext context) {
    final hasLabel = label?.isNotEmpty == true;
    final style = TextButton.styleFrom(
      minimumSize: Size(size < 48 ? 48 : size, size < 48 ? 48 : size),
      backgroundColor: backgroundColor ?? AppTheme.bgCard,
      foregroundColor: textColor ?? AppTheme.accentMinimal,
      side: BorderSide(color: AppTheme.borderSubtle),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusFloating),
      ),
    );
    final button = TextButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: iconColor ?? AppTheme.accentMinimal),
          if (hasLabel) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Tooltip(
      message: tooltip ?? label ?? 'Acción',
      child: Semantics(
        button: true,
        label: tooltip ?? label ?? 'Acción',
        child: button,
      ),
    );
  }
}
