import '../models/models.dart';

class TaskDateHelper {
  static final RegExp _deadlineRegex = RegExp(
    r'(\d{1,2})\s+([A-Za-z]{3,4})\s+(\d{4})(?:\s*[•-]?\s*(\d{1,2}):(\d{2}))?',
  );

  static final RegExp _isoAmPmRegex = RegExp(
    r'(\d{4})-(\d{2})-(\d{2})(?:\s+(\d{1,2}):(\d{2})(?:\s*(AM|PM))?)?',
    caseSensitive: false,
  );

  static final RegExp _deMesRegex = RegExp(
    r'(\d{1,2})\s+de\s+([A-Za-z]{3,4})',
    caseSensitive: false,
  );

  static const Map<String, int> _monthMap = {
    'ene': 1,
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'abr': 4,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'ago': 8,
    'aug': 8,
    'sep': 9,
    'set': 9,
    'oct': 10,
    'nov': 11,
    'dic': 12,
    'dec': 12,
  };

  /// Parsea fechas de entregas en formatos en español, ISO y Teams
  static DateTime? parseDeadline(String deadlineStr) {
    if (RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(deadlineStr)) {
      return DateTime.tryParse(deadlineStr)?.toLocal();
    }
    // 1. Formato '15 Sep 2026 • 23:59'
    final match = _deadlineRegex.firstMatch(deadlineStr);
    if (match != null) {
      final day = int.tryParse(match.group(1) ?? '');
      final monthStr = match.group(2)?.toLowerCase();
      final year = int.tryParse(match.group(3) ?? '');
      final month = _monthMap[monthStr ?? ''];

      if (day != null && year != null && month != null) {
        final hour = int.tryParse(match.group(4) ?? '') ?? 23;
        final minute = int.tryParse(match.group(5) ?? '') ?? 59;
        return _checkedDate(year, month, day, hour, minute);
      }
    }

    // 2. Formato '2026-09-15 11:59 PM' o '2026-09-15'
    final isoMatch = _isoAmPmRegex.firstMatch(deadlineStr);
    if (isoMatch != null) {
      final y = int.tryParse(isoMatch.group(1) ?? '');
      final m = int.tryParse(isoMatch.group(2) ?? '');
      final d = int.tryParse(isoMatch.group(3) ?? '');
      var h = int.tryParse(isoMatch.group(4) ?? '') ?? 23;
      final min = int.tryParse(isoMatch.group(5) ?? '') ?? 59;
      final ampm = isoMatch.group(6)?.toUpperCase();
      if (ampm == 'PM' && h < 12) h += 12;
      if (ampm == 'AM' && h == 12) h = 0;
      if (y != null && m != null && d != null) {
        return _checkedDate(y, m, d, h, min);
      }
    }

    // 3. Formato '14 de sep.' (notificaciones de Teams)
    final deMatch = _deMesRegex.firstMatch(deadlineStr);
    if (deMatch != null) {
      final d = int.tryParse(deMatch.group(1) ?? '');
      final mStr = deMatch.group(2)?.toLowerCase();
      final m = _monthMap[mStr ?? ''];
      if (d != null && m != null) {
        final currentYear = DateTime.now().year;
        return _checkedDate(currentYear, m, d, 23, 59);
      }
    }

    return DateTime.tryParse(deadlineStr);
  }

  static DateTime? _checkedDate(
    int year,
    int month,
    int day,
    int hour,
    int minute,
  ) {
    if (month < 1 ||
        month > 12 ||
        day < 1 ||
        day > 31 ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    final date = DateTime(year, month, day, hour, minute);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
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

    // Solo avisar de tareas que todavía no hayan vencido.
    return difference >= Duration.zero && difference <= threshold;
  }

  /// ID numérico único y estable para notificaciones regulares de tareas
  static int getNotificationId(String taskId) {
    if (taskId == "TEAMS-01") return 101;
    return _stableHash(taskId) + 1000;
  }

  /// ID numérico único y estable para alertas de urgencia (por vencer)
  static int getUrgencyNotificationId(String taskId) {
    if (taskId == "TEAMS-01") return 102;
    return _stableHash(taskId) + 1073741000;
  }

  static int _stableHash(String value) {
    var hash = 2166136261;
    for (final byte in value.codeUnits) {
      hash = ((hash ^ byte) * 16777619) & 0x3fffffff;
    }
    return hash % 1073740000;
  }

  static int compareTasks(AssignmentTask a, AssignmentTask b) {
    if (a.isSubmitted != b.isSubmitted) return a.isSubmitted ? 1 : -1;
    if (a.dueDate == null && b.dueDate == null) return a.id.compareTo(b.id);
    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;
    return a.dueDate!.compareTo(b.dueDate!);
  }

  static String formatDeadline(DateTime? date) {
    if (date == null) return 'Sin fecha límite';
    const months = [
      'Ene',
      'Feb',
      'Mar',
      'Abr',
      'May',
      'Jun',
      'Jul',
      'Ago',
      'Sep',
      'Oct',
      'Nov',
      'Dic',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year} • ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String remainingLabel(AssignmentTask task, {DateTime? now}) {
    if (task.isSubmitted) return 'Entregado';
    final due = task.dueDate ?? parseDeadline(task.deadline);
    if (due == null) return 'Sin fecha límite';
    final diff = due.difference(now ?? DateTime.now());
    if (diff.isNegative) return 'Vencida';
    if (diff.inHours == 0) return 'Vence en ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Vence en ${diff.inHours} h';
    return 'Vence en ${diff.inDays} días';
  }
}
