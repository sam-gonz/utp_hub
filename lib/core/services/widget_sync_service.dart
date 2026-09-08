import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/data/utp_repository.dart';

class WidgetSyncService {
  static const String appWidgetProvider = 'UtpAppWidgetProvider';

  static Future<void> updateWidgetData() async {
    if (kIsWeb) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final doneTaskIds = (prefs.getStringList("moodle_locally_done_tasks") ?? []).toSet();

      final todayClass = UtpRepository.todayClasses.first;
      final pendingTasks = UtpRepository.assignments.where(
        (t) => !t.isSubmitted && !doneTaskIds.contains(t.id),
      ).toList();

      final taskText = pendingTasks.isNotEmpty
          ? pendingTasks.first.title
          : "Sin entregas pendientes";

      await HomeWidget.saveWidgetData<String>('widget_class_title', todayClass.subject);
      await HomeWidget.saveWidgetData<String>('widget_class_room', "${todayClass.room} • ${todayClass.time}");
      await HomeWidget.saveWidgetData<String>('widget_task_text', taskText);

      await HomeWidget.updateWidget(name: appWidgetProvider);
    } catch (_) {}
  }
}
