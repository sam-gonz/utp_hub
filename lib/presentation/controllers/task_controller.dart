import 'package:flutter/foundation.dart';
import 'package:utp_hub/core/di/injection_container.dart';
import 'package:utp_hub/core/services/background_sync_service.dart';
import 'package:utp_hub/core/services/widget_sync_service.dart';
import 'package:utp_hub/core/utils/task_date_helper.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';

class TaskController {
  static const String prefKeyDoneTasks = "moodle_locally_done_tasks";
  static const String prefKeyKnownTasks = "utp_known_task_ids";
  static const String prefKeyUrgencyNotifiedTasks = "utp_urgency_notified_task_ids";

  static final ValueNotifier<Set<String>> completedTaskIds = ValueNotifier<Set<String>>({});

  static Future<void> init() async {
    try {
      final list = await sl.taskLocalDataSource.getCompletedTaskIds();
      completedTaskIds.value = list.toSet();

      // Sembrar tareas conocidas si es la primera vez para no generar spam de tareas ya existentes
      final hasKnown = await sl.taskLocalDataSource.hasKnownTasksKey();
      if (!hasKnown) {
        final initialIds = sl.getAssignmentsUseCase().map((t) => t.id).toList();
        await sl.taskLocalDataSource.saveKnownTaskIds(initialIds);
      }

      // Cancelar cualquier notificación activa de tareas que ya hayan sido completadas
      if (isTaskIdCompleted("TEAMS-01")) {
        await BackgroundSyncService.cancelNotification(101);
        await BackgroundSyncService.cancelNotification(102);
      }
      for (final id in completedTaskIds.value) {
        await BackgroundSyncService.cancelNotification(TaskDateHelper.getNotificationId(id));
        await BackgroundSyncService.cancelNotification(TaskDateHelper.getUrgencyNotificationId(id));
      }
    } catch (_) {}
  }

  static bool isTaskCompleted(AssignmentTask task) {
    return task.isSubmitted || completedTaskIds.value.contains(task.id);
  }

  static bool isTaskIdCompleted(String taskId) {
    if (completedTaskIds.value.contains(taskId)) return true;
    final matches = sl.getAssignmentsUseCase().where((t) => t.id == taskId);
    if (matches.isNotEmpty) {
      return matches.first.isSubmitted;
    }
    return false;
  }

  static Future<void> toggleTask(String taskId) async {
    final current = Set<String>.from(completedTaskIds.value);
    final isNowDone = !current.contains(taskId);

    if (isNowDone) {
      current.add(taskId);
    } else {
      current.remove(taskId);
    }
    completedTaskIds.value = current;

    try {
      await sl.taskLocalDataSource.saveCompletedTaskIds(current.toList());

      if (isNowDone) {
        // Cancelar inmediatamente notificaciones regular y de urgencia
        await BackgroundSyncService.cancelNotification(TaskDateHelper.getNotificationId(taskId));
        await BackgroundSyncService.cancelNotification(TaskDateHelper.getUrgencyNotificationId(taskId));
      }

      // Sincronizar widget del escritorio
      await WidgetSyncService.updateWidgetData();
    } catch (_) {}
  }

  static List<AssignmentTask> get pendingTasks {
    return sl.getAssignmentsUseCase().where((t) => !isTaskCompleted(t)).toList();
  }

  static List<AssignmentTask> get completedTasks {
    return sl.getAssignmentsUseCase().where((t) => isTaskCompleted(t)).toList();
  }
}
