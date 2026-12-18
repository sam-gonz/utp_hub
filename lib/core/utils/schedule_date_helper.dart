import '../../domain/entities/academic_entities.dart';

class ScheduledClass {
  final ClassSession session;
  final DateTime start;
  final DateTime end;
  const ScheduledClass(this.session, this.start, this.end);
}

class ScheduleSnapshot {
  final ScheduledClass? current;
  final ScheduledClass? next;
  const ScheduleSnapshot({this.current, this.next});
}

class ScheduleDateHelper {
  static const days = [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ];

  /// Resolves the local recurring timetable, including the next school day.
  /// End times are exclusive; a class starting now is already current.
  static ScheduleSnapshot resolve(
    List<ClassSession> sessions, {
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();
    final upcoming = <ScheduledClass>[];
    for (var offset = 0; offset <= 7; offset++) {
      final day = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day + offset,
      );
      for (final session in sessions.where(
        (s) => s.day == days[day.weekday - 1],
      )) {
        final times = RegExp(r'(\d{1,2}):(\d{2})')
            .allMatches(session.time)
            .toList();
        if (times.length != 2) continue;
        final hours = times.map((t) => int.parse(t[1]!)).toList();
        final minutes = times.map((t) => int.parse(t[2]!)).toList();
        if (hours.any((h) => h > 23) || minutes.any((m) => m > 59)) continue;
        final start = DateTime(
          day.year,
          day.month,
          day.day,
          hours[0],
          minutes[0],
        );
        final end = DateTime(
          day.year,
          day.month,
          day.day,
          hours[1],
          minutes[1],
        );
        if (!end.isAfter(start)) continue;
        if (end.isAfter(currentTime)) {
          upcoming.add(ScheduledClass(session, start, end));
        }
      }
    }
    upcoming.sort((a, b) => a.start.compareTo(b.start));
    ScheduledClass? live;
    ScheduledClass? next;
    for (final entry in upcoming) {
      if (!entry.start.isAfter(currentTime)) {
        live ??= entry;
      } else {
        next ??= entry;
      }
    }
    return ScheduleSnapshot(current: live, next: next);
  }

  static String dayLabel(DateTime date, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final difference = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime(today.year, today.month, today.day)).inDays;
    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Mañana';
    return '${days[date.weekday - 1]} ${date.day}/${date.month}';
  }
}
