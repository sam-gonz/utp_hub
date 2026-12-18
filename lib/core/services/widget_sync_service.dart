import 'package:flutter/foundation.dart';

import 'dart:io';

import '../di/injection_container.dart';

import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/data/utp_repository.dart';

class WidgetSyncService {
  static const String appWidgetProvider = 'UtpAppWidgetProvider';

  static Future<void> updateWidgetData() async {
    if (kIsWeb || !Platform.isAndroid) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final doneTaskIds =
          (prefs.getStringList("moodle_locally_done_tasks") ?? []).toSet();
      await sl.academicLocalDataSource.loadCachedData();
      final todayClasses = UtpRepository.todayClasses;
      final todayClass = todayClasses.isEmpty ? null : todayClasses.first;
      final pendingTasks = UtpRepository.assignments
          .where((t) => !t.isSubmitted && !doneTaskIds.contains(t.id))
          .toList();

      final taskText = pendingTasks.isNotEmpty
          ? pendingTasks.first.title
          : "Sin entregas pendientes";

      await HomeWidget.saveWidgetData<String>(
        'widget_class_title',
        todayClass?.subject ?? 'Sin clases hoy',
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_class_room',
        todayClass == null ? '' : '${todayClass.room} • ${todayClass.time}',
      );
      await HomeWidget.saveWidgetData<String>('widget_task_text', taskText);

      await HomeWidget.updateWidget(name: appWidgetProvider);
    } catch (_) {}
  }
}
