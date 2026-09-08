import '../models/models.dart';

class TaskDateHelper {
  static final RegExp _deadlineRegex = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3,4})\s+(\d{4})(?:\s*[•-]?\s*(\d{1,2}):(\d{2}))?',
  );

  static const Map<String, int> _monthMap = {
    'ene': 1, 'jan': 1,
    'feb': 2,
    'mar': 3,
    'abr': 4, 'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'ago': 8, 'aug': 8,
    'sep': 9, 'set': 9,
    'oct': 10,
    'nov': 11,
    'dic': 12, 'dec': 12,
  };

  /// Parsea fechas de entregas en formatos como '08 Sep 2026 • 23:59', '2026-09-08', etc.
  static DateTime? parseDeadline(String deadlineStr) {
    final match = _deadlineRegex.firstMatch(deadlineStr);
    if (match != null) {
      final day = int.tryParse(match.group(1) ?? '');
      final monthStr = match.group(2)?.toLowerCase();
      final year = int.tryParse(match.group(3) ?? '');
      final month = _monthMap[monthStr ?? ''];

      if (day != null && year != null && month != null) {
        final hour = int.tryParse(match.group(4) ?? '') ?? 23;
        final minute = int.tryParse(match.group(5) ?? '') ?? 59;
        return DateTime(year, month, day, hour, minute);
      }
    }
    return DateTime.tryParse(deadlineStr);
  }

  /// Verifica si una tarea está próxima a expirar (por defecto dentro de las próximas 24 horas).
  static bool isNearExpiration(
    AssignmentTask task, {
    DateTime? now,
    Duration threshold = const Duration(hours: 24),
  }) {
    if (task.isSubmitted) return false;

    final due = task.dueDate ?? parseDeadline(task.deadline);
    if (due == null) return false;

    final current = now ?? DateTime.now();
    final difference = due.difference(current);

    // Está próxima a expirar si falta menos del umbral y aún no han pasado más de 2 horas desde su vencimiento
    return difference > const Duration(hours: -2) && difference <= threshold;
  }

  /// ID numérico único y estable para notificaciones regulares de tareas
  static int getNotificationId(String taskId) {
    if (taskId == "TEAMS-01") return 101;
    return taskId.hashCode.abs() % 100000;
  }

  /// ID numérico único y estable para alertas de urgencia (por vencer)
  static int getUrgencyNotificationId(String taskId) {
    if (taskId == "TEAMS-01") return 102;
    return (taskId.hashCode.abs() % 100000) + 100000;
  }
}
