import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import 'package:utp_hub/data/utp_repository.dart';

class CalendarSyncService {
  static String generateIcsContent() {
    final buffer = StringBuffer();
    buffer.writeln("BEGIN:VCALENDAR");
    buffer.writeln("VERSION:2.0");
    buffer.writeln("PRODID:-//UTP Hub//Horario Estudiantil//ES");
    buffer.writeln("CALSCALE:GREGORIAN");
    buffer.writeln("METHOD:PUBLISH");

    for (final s in UtpRepository.todayClasses) {
      final uid = "utp-2026-${s.code}-${s.time.replaceAll(' ', '')}@utp.ac.pa";
      buffer.writeln("BEGIN:VEVENT");
      buffer.writeln("UID:$uid");
      buffer.writeln("SUMMARY:${s.subject}");
      buffer.writeln("DESCRIPTION:Materia UTP: ${s.code} - Modalidad: ${s.isLab ? 'Laboratorio' : 'Teórica'}");
      buffer.writeln("LOCATION:${s.room}, Campus Víctor Levi Sasso");
      buffer.writeln("RRULE:FREQ=WEEKLY;BYDAY=WE;UNTIL=20261205T235959Z");
      buffer.writeln("BEGIN:VALARM");
      buffer.writeln("TRIGGER:-PT15M");
      buffer.writeln("ACTION:DISPLAY");
      buffer.writeln("DESCRIPTION:Recordatorio de clase UTP en 15 min");
      buffer.writeln("END:VALARM");
      buffer.writeln("END:VEVENT");
    }

    buffer.writeln("END:VCALENDAR");
    return buffer.toString();
  }

  static Future<void> exportCalendar(BuildContext context) async {
    HapticFeedback.mediumImpact();
    try {
      final icsText = generateIcsContent();
      final tempDir = Directory.systemTemp;
      final file = File("${tempDir.path}/Horario_UTP.ics");
      await file.writeAsString(icsText);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.bgCard,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: AppTheme.borderSubtle, width: 1.0),
            ),
            content: Row(
              children: [
                Icon(LucideIcons.calendarCheck, size: 16, color: AppTheme.pastelSageText),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "Horario .ics generado para Samsung Calendar y Google Calendar.",
                    style: GoogleFonts.nunito(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.bgCard,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: Color(0xFFE53E3E), width: 1.0),
            ),
            content: Text(
              "Error al generar calendario: $e",
              style: GoogleFonts.nunito(color: const Color(0xFFC53030), fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        );
      }
    }
  }
}
