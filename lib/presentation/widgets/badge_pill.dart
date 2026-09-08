import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final l = label.toUpperCase();
    Color bg = AppTheme.pastelSand;
    Color fg = AppTheme.pastelSandText;
    Color border = AppTheme.borderSubtle;

    if (l.contains("LIVE") || l.contains("CAMPUS") || l.contains("ENTREGADO") || l.contains("OFICIAL") || l.contains("MATRÍCULA") || l.contains("OFICIAL UTP") || l.contains("COMPLETADA")) {
      bg = AppTheme.pastelSage;
      fg = AppTheme.pastelSageText;
      border = AppTheme.isDark ? const Color(0xFF284830) : const Color(0xFFD4E6D7);
    } else if (l.contains("TEAMS") || l.contains("TEORÍA") || l.contains("BLUE") || l.contains("GRAPH")) {
      bg = AppTheme.pastelBlue;
      fg = AppTheme.pastelBlueText;
      border = AppTheme.isDark ? const Color(0xFF233B57) : const Color(0xFFD3E3F5);
    } else if (l.contains("PENDIENTE") || l.contains("AVISO") || l.contains("URGENTE")) {
      bg = AppTheme.pastelPeach;
      fg = AppTheme.pastelPeachText;
      border = AppTheme.isDark ? const Color(0xFF4D2A22) : const Color(0xFFF9D8CE);
    } else if (l.contains("MOODLE") || l.contains("LABORATORIO") || l.contains("LAB")) {
      bg = AppTheme.pastelLilac;
      fg = AppTheme.pastelLilacText;
      border = AppTheme.isDark ? const Color(0xFF3F2B57) : const Color(0xFFE2D6F0);
    }

    if (color != null) {
      fg = color!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.zero, // Minimalista sin esquinas redondeadas
        border: Border.all(color: border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLive) ...[
            Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.only(right: 6),
              color: fg,
            ),
          ] else if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label.toUpperCase(),
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: fg,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
