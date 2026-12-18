import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:utp_platform/utp_platform.dart';
import 'package:utp_hub/data/utp_repository.dart';

class CalendarSyncService {
  static String _escape(String text) => text
      .replaceAll('\\', '\\\\')
      .replaceAll('\n', r'\n')
      .replaceAll(',', r'\,')
      .replaceAll(';', r'\;');
  static String _stamp(DateTime date) =>
      '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}T${date.hour.toString().padLeft(2, '0')}${date.minute.toString().padLeft(2, '0')}${date.second.toString().padLeft(2, '0')}Z';

  static String generateIcsContent({DateTime? now}) {
    final today = now ?? DateTime.now();
    const days = {
      'Lunes': 1,
      'Martes': 2,
      'Miércoles': 3,
      'Jueves': 4,
      'Viernes': 5,
      'Sábado': 6,
      'Domingo': 7,
    };
    const codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];
    final lines = [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//UTP Hub//Horario Estudiantil//ES',
      'CALSCALE:GREGORIAN',
    ];
    for (final session in UtpRepository.fullSchedule) {
      final day = days[session.day];
      final times = RegExp(r'(\d{1,2}):(\d{2})')
          .allMatches(session.time)
          .toList();
      if (day == null || times.length != 2) continue;
      final first = DateTime(
        today.year,
        today.month,
        today.day,
      ).add(Duration(days: (day - today.weekday + 7) % 7));
      // Panama is UTC-5 throughout the year; construct UTC explicitly regardless of device timezone.
      final start = DateTime.utc(
        first.year,
        first.month,
        first.day,
        int.parse(times[0][1]!) + 5,
        int.parse(times[0][2]!),
      );
      var end = DateTime.utc(
        first.year,
        first.month,
        first.day,
        int.parse(times[1][1]!) + 5,
        int.parse(times[1][2]!),
      );
      if (!end.isAfter(start)) end = end.add(const Duration(days: 1));
      lines.addAll([
        'BEGIN:VEVENT',
        'UID:${Uri.encodeComponent('${session.code}-${session.day}-${session.time}')}@utp.ac.pa',
        'DTSTAMP:${_stamp(today.toUtc())}',
        'DTSTART:${_stamp(start)}',
        'DTEND:${_stamp(end)}',
        'SUMMARY:${_escape(session.subject)}',
        'LOCATION:${_escape(session.room)}',
        'RRULE:FREQ=WEEKLY;BYDAY=${codes[day - 1]};COUNT=16',
        'BEGIN:VALARM',
        'TRIGGER:-PT15M',
        'ACTION:DISPLAY',
        'DESCRIPTION:Clase UTP en 15 minutos',
        'END:VALARM',
        'END:VEVENT',
      ]);
    }
    lines.add('END:VCALENDAR');
    // Conservative folding keeps UTF-8 lines below RFC 5545's 75-octet limit.
    final folded = <String>[];
    for (final line in lines) {
      final runes = line.runes.toList();
      for (var offset = 0; offset < runes.length; offset += 18) {
        folded.add(
          '${offset == 0 ? '' : ' '}${String.fromCharCodes(runes.skip(offset).take(18))}',
        );
      }
    }
    return '${folded.join('\r\n')}\r\n';
  }

  static Future<void> exportCalendar(BuildContext context) async {
    HapticFeedback.mediumImpact();
    try {
      await UtpPlatform.channel.invokeMethod<void>('shareCalendar', {
        'content': generateIcsContent(),
      });
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo abrir la exportación del calendario en este dispositivo.',
          ),
        ),
      );
    }
  }
}
