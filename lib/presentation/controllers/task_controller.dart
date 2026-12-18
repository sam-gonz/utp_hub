import 'package:flutter/foundation.dart';

import '../../core/services/account_service.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/core/di/injection_container.dart';
import 'package:utp_hub/core/services/background_sync_service.dart';
import 'package:utp_hub/core/services/widget_sync_service.dart';
import 'package:utp_hub/core/utils/task_date_helper.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';

class TaskController {
  static const String prefKeyDoneTasks = "moodle_locally_done_tasks";
  static const String prefKeyKnownTasks = "utp_known_task_ids";
  static const String prefKeyUrgencyNotifiedTasks =
      "utp_urgency_notified_task_ids";

  static final ValueNotifier<Set<String>> completedTaskIds =
      ValueNotifier<Set<String>>({});
  static final ValueNotifier<List<AssignmentTask>> assignments =
      ValueNotifier<List<AssignmentTask>>([]);
  static final ValueNotifier<bool> isSyncing = ValueNotifier<bool>(false);
  static final ValueNotifier<Map<String, String>> syncErrors = ValueNotifier(
    {},
  );
  static final ValueNotifier<Map<String, DateTime>> platformLastSync =
      ValueNotifier({});
  static Future<int>? _syncFuture;
  static final ValueNotifier<DateTime?> lastSync = ValueNotifier<DateTime?>(
    null,
  );

  static Future<void> init() async {
    try {
      // 1. Cargar caché local de asignaciones guardadas previamente
      await sl.academicLocalDataSource.loadCachedData();
      assignments.value = sl.getAssignmentsUseCase();

      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final times = <String, DateTime>{};
      for (final platform in ['Moodle', 'Teams']) {
        final time = DateTime.tryParse(
          prefs.getString('utp_last_sync_$platform') ?? '',
        );
        if (time != null) times[platform] = time;
      }
      platformLastSync.value = times;
      lastSync.value = times.isEmpty
          ? null
          : (times.values.toList()..sort()).last;
      syncErrors.value = {
        for (final platform in ['Moodle', 'Teams'])
          platform: 'Conecta o actualiza $platform para verificar tus tareas.',
      };

      // 2. Cargar IDs de tareas completadas
      final list = await sl.taskLocalDataSource.getCompletedTaskIds();
      completedTaskIds.value = list.toSet();

      // 3. Sembrar tareas conocidas si es la primera vez
      final hasKnown = await sl.taskLocalDataSource.hasKnownTasksKey();
      if (!hasKnown) {
        final initialIds = assignments.value.map((t) => t.id).toList();
        await sl.taskLocalDataSource.saveKnownTaskIds(initialIds);
      }

      // 4. Cancelar notificaciones de tareas ya completadas
      if (isTaskIdCompleted("TEAMS-01")) {
        await BackgroundSyncService.cancelNotification(101);
        await BackgroundSyncService.cancelNotification(102);
      }
      for (final id in completedTaskIds.value) {
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getNotificationId(id),
        );
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getUrgencyNotificationId(id),
        );
      }
    } catch (_) {}
  }

  /// Sincroniza las tareas y avisos con Moodle UTP y Microsoft Teams
  static Future<int> sync({bool triggerNotifications = true}) {
    return _syncFuture ??= _performSync(
      triggerNotifications: triggerNotifications,
    ).whenComplete(() => _syncFuture = null);
  }

  static Future<int> _performSync({required bool triggerNotifications}) async {
    isSyncing.value = true;

    try {
      // 1. Sincronizar asignaciones y avisos mediante los repositorios
      final freshTasks = await sl.academicRepository.syncAssignments();
      assignments.value = freshTasks;
      await sl.academicRepository.syncAnnouncements();
      assignments.value = List.from(freshTasks);
      syncErrors.value = Map.from(sl.academicRepository.syncErrors);
      platformLastSync.value = {
        ...platformLastSync.value,
        ...sl.academicRepository.platformLastSync,
      };
      if (sl.academicRepository.platformLastSync.isNotEmpty) {
        lastSync.value =
            (sl.academicRepository.platformLastSync.values.toList()..sort())
                .last;
      }

      for (final task in freshTasks.where((t) => t.isSubmitted)) {
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getNotificationId(task.id),
        );
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getUrgencyNotificationId(task.id),
        );
      }
      // 2. Comprobar notificaciones inteligentes si está activado
      if (triggerNotifications) {
        final prefs = await SharedPreferences.getInstance();
        final knownTaskIds = (prefs.getStringList(prefKeyKnownTasks) ?? [])
            .toSet();
        final urgencyNotifiedIds =
            (prefs.getStringList(prefKeyUrgencyNotifiedTasks) ?? []).toSet();

        final pending = freshTasks
            .where(
              (t) =>
                  !isTaskCompleted(t) &&
                  !syncErrors.value.containsKey(t.platform),
            )
            .toList();

        for (final platform in ['Moodle', 'Teams']) {
          if (!syncErrors.value.containsKey(platform) &&
              !(prefs.getBool('utp_notification_baseline_$platform') ??
                  false)) {
            knownTaskIds.addAll(
              freshTasks.where((t) => t.platform == platform).map((t) => t.id),
            );
            await prefs.setBool('utp_notification_baseline_$platform', true);
          }
        }
        // Notificar tareas nuevas
        final newTasks = pending
            .where((t) => !knownTaskIds.contains(t.id))
            .toList();
        for (final newTask in newTasks) {
          await BackgroundSyncService.showNewTaskNotification(newTask);
          knownTaskIds.add(newTask.id);
        }
        knownTaskIds.addAll(freshTasks.map((t) => t.id));
        await prefs.setStringList(prefKeyKnownTasks, knownTaskIds.toList());

        // Notificar tareas urgentes (<= 24 horas)
        final now = DateTime.now();
        bool urgencyUpdated = false;
        for (final task in pending) {
          if (TaskDateHelper.isNearExpiration(
            task,
            now: now,
            threshold: const Duration(hours: 24),
          )) {
            if (!urgencyNotifiedIds.contains(task.id)) {
              await BackgroundSyncService.showUrgentTaskNotification(task);
              urgencyNotifiedIds.add(task.id);
              urgencyUpdated = true;
            }
          }
        }
        if (urgencyUpdated) {
          await prefs.setStringList(
            prefKeyUrgencyNotifiedTasks,
            urgencyNotifiedIds.toList(),
          );
        }
      }

      // 3. Refrescar el widget del escritorio de Android
      await WidgetSyncService.updateWidgetData();
      return freshTasks.length;
    } catch (e) {
      syncErrors.value = {
        'Conexión': e is ConnectionException
            ? e.message
            : 'No se pudo actualizar. Se conserva la última consulta.',
      };
      return assignments.value.length;
    } finally {
      isSyncing.value = false;
    }
  }

  static bool isTaskCompleted(AssignmentTask task) {
    return task.isSubmitted || completedTaskIds.value.contains(task.id);
  }

  static bool isTaskIdCompleted(String taskId) {
    if (completedTaskIds.value.contains(taskId)) return true;
    final matches = assignments.value.where((t) => t.id == taskId);
    if (matches.isNotEmpty) {
      return matches.first.isSubmitted;
    }
    final fallbackMatches = sl.getAssignmentsUseCase().where(
      (t) => t.id == taskId,
    );
    if (fallbackMatches.isNotEmpty) {
      return fallbackMatches.first.isSubmitted;
    }
    return false;
  }

  static Future<void> disconnect(String platform) async {
    // Wait for any in-flight sync before clearing account data.
    if (_syncFuture != null) await _syncFuture;
    await AccountService.instance.disconnect(platform);
    final removed = currentAssignments
        .where((t) => t.platform == platform)
        .map((t) => t.id)
        .toSet();
    assignments.value = currentAssignments
        .where((t) => t.platform != platform)
        .toList();
    await sl.academicLocalDataSource.saveAssignments(assignments.value);
    completedTaskIds.value = completedTaskIds.value.difference(removed);
    await sl.taskLocalDataSource.saveCompletedTaskIds(
      completedTaskIds.value.toList(),
    );
    if (platform == 'Teams') {
      await sl.academicLocalDataSource.saveAnnouncements([]);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('utp_last_sync_$platform');
    await prefs.remove('utp_notification_baseline_$platform');
    sl.academicRepository.platformLastSync.remove(platform);
    platformLastSync.value = Map.from(platformLastSync.value)..remove(platform);
    lastSync.value = platformLastSync.value.isEmpty
        ? null
        : (platformLastSync.value.values.toList()..sort()).last;
    syncErrors.value = {
      ...syncErrors.value,
      platform: 'Conecta tu cuenta de $platform.',
    };
    for (final id in removed) {
      await BackgroundSyncService.cancelNotification(
        TaskDateHelper.getNotificationId(id),
      );
      await BackgroundSyncService.cancelNotification(
        TaskDateHelper.getUrgencyNotificationId(id),
      );
    }
    await WidgetSyncService.updateWidgetData();
  }

  static Future<void> toggleTask(String taskId) async {
    if (currentAssignments.any(
      (task) => task.id == taskId && task.isSubmitted,
    )) {
      return;
    }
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
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getNotificationId(taskId),
        );
        await BackgroundSyncService.cancelNotification(
          TaskDateHelper.getUrgencyNotificationId(taskId),
        );
      }

      // Sincronizar widget del escritorio
      await WidgetSyncService.updateWidgetData();
    } catch (_) {}
  }

  static List<AssignmentTask> get currentAssignments {
    return assignments.value;
  }

  static List<AssignmentTask> get pendingTasks {
    return currentAssignments.where((t) => !isTaskCompleted(t)).toList();
  }

  static List<AssignmentTask> get completedTasks {
    return currentAssignments.where((t) => isTaskCompleted(t)).toList();
  }
}
