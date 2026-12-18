import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';
import 'package:utp_hub/core/di/injection_container.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/core/services/widget_sync_service.dart';

import '../utils/task_date_helper.dart';

const String utpSyncTaskKey = "pa.ac.utp.sync_task";
const String notificationChannelId = "utp_academic_alerts";
const String notificationChannelName = "Alertas Académicas UTP";
const String notificationChannelDesc =
    "Avisos de Teams, tareas pendientes en Moodle y recordatorios de clases";

// Top-level dispatcher que se ejecuta en segundo plano cuando la app está en segundo plano o cerrada
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      final notificationsPlugin = FlutterLocalNotificationsPlugin();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await notificationsPlugin.initialize(settings: initSettings);

      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final doneTaskIds =
          (prefs.getStringList("moodle_locally_done_tasks") ?? []).toSet();
      final knownTaskIds = (prefs.getStringList("utp_known_task_ids") ?? [])
          .toSet();
      final urgencyNotifiedIds =
          (prefs.getStringList("utp_urgency_notified_task_ids") ?? []).toSet();

      // 1. Cancelar cualquier notificación de tareas completadas
      if (doneTaskIds.contains("TEAMS-01")) {
        await notificationsPlugin.cancel(id: 101);
        await notificationsPlugin.cancel(id: 102);
      }
      for (final id in doneTaskIds) {
        await notificationsPlugin.cancel(
          id: TaskDateHelper.getNotificationId(id),
        );
        await notificationsPlugin.cancel(
          id: TaskDateHelper.getUrgencyNotificationId(id),
        );
      }

      // 2. SINCRONIZAR TAREAS REMOTAS (MOODLE & TEAMS)
      sl.init();
      await sl.academicLocalDataSource.loadCachedData();
      List<AssignmentTask> tasks = [];
      tasks = await sl.academicRepository.syncAssignments();

      for (final id in knownTaskIds) {
        final matches = tasks.where((t) => t.id == id);
        if (matches.isEmpty || matches.first.isSubmitted) {
          await notificationsPlugin.cancel(
            id: TaskDateHelper.getNotificationId(id),
          );
          await notificationsPlugin.cancel(
            id: TaskDateHelper.getUrgencyNotificationId(id),
          );
        }
      }
      // 3. Obtener tareas pendientes reales (no entregadas y no marcadas como hechas)
      final pendingTasks = tasks
          .where(
            (t) =>
                !t.isSubmitted &&
                !doneTaskIds.contains(t.id) &&
                !sl.academicRepository.syncErrors.containsKey(t.platform),
          )
          .toList();

      const androidDetails = AndroidNotificationDetails(
        notificationChannelId,
        notificationChannelName,
        channelDescription: notificationChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
        icon: 'ic_notification',
        color: Color(0xFF38A169),
      );
      const notificationDetails = NotificationDetails(android: androidDetails);

      for (final platform in ['Moodle', 'Teams']) {
        if (!sl.academicRepository.syncErrors.containsKey(platform) &&
            !(prefs.getBool('utp_notification_baseline_$platform') ?? false)) {
          knownTaskIds.addAll(
            tasks.where((t) => t.platform == platform).map((t) => t.id),
          );
          await prefs.setBool('utp_notification_baseline_$platform', true);
        }
      }
      // CASO 1: Notificar al haber una NUEVA tarea encontrada en Moodle o Teams
      if (!prefs.containsKey("utp_known_task_ids")) {
        final allIds = tasks.map((t) => t.id).toSet();
        await prefs.setStringList("utp_known_task_ids", allIds.toList());
      } else {
        final newTasks = pendingTasks
            .where((t) => !knownTaskIds.contains(t.id))
            .toList();
        for (final newTask in newTasks) {
          await notificationsPlugin.show(
            id: TaskDateHelper.getNotificationId(newTask.id),
            title: 'UTP: Nueva tarea disponible',
            body:
                '${newTask.title} (${newTask.course}) • Entrega: ${newTask.deadline}',
            notificationDetails: notificationDetails,
          );
          knownTaskIds.add(newTask.id);
        }
        if (newTasks.isNotEmpty) {
          await prefs.setStringList(
            "utp_known_task_ids",
            knownTaskIds.toList(),
          );
        }
      }

      knownTaskIds.addAll(tasks.map((t) => t.id));
      await prefs.setStringList("utp_known_task_ids", knownTaskIds.toList());
      // CASO 2: Notificar cuando una tarea pendiente esté PRÓXIMA A EXPIRAR (<= 24 horas)
      final now = DateTime.now();
      bool urgencyUpdated = false;
      for (final task in pendingTasks) {
        if (TaskDateHelper.isNearExpiration(
          task,
          now: now,
          threshold: const Duration(hours: 24),
        )) {
          if (!urgencyNotifiedIds.contains(task.id)) {
            await notificationsPlugin.show(
              id: TaskDateHelper.getUrgencyNotificationId(task.id),
              title: '⚠️ UTP: Tarea próxima a expirar',
              body:
                  '"${task.title}" vence pronto (${task.deadline}). ¡No olvides entregarla!',
              notificationDetails: notificationDetails,
            );
            urgencyNotifiedIds.add(task.id);
            urgencyUpdated = true;
          }
        }
      }

      if (urgencyUpdated) {
        await prefs.setStringList(
          "utp_urgency_notified_task_ids",
          urgencyNotifiedIds.toList(),
        );
      }

      // Actualizar AppWidget
      try {
        await WidgetSyncService.updateWidgetData();
      } catch (_) {}

      // Process the successful platform before retrying a temporary failure.
      // Disconnected accounts and consent errors wait for user action instead.
      return !sl.academicRepository.syncRetryNeeded;
    } catch (e) {
      return false;
    }
  });
}

class BackgroundSyncService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    if (kIsWeb || !Platform.isAndroid) return;

    // 1. Inicializar notificaciones locales
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _notifications.initialize(settings: initSettings);

    // Cancelar notificaciones de tareas completadas al iniciar la app
    try {
      final prefs = await SharedPreferences.getInstance();
      final doneTaskIds =
          (prefs.getStringList("moodle_locally_done_tasks") ?? []).toSet();
      if (doneTaskIds.contains("TEAMS-01")) {
        await _notifications.cancel(id: 101);
        await _notifications.cancel(id: 102);
      }
      for (final id in doneTaskIds) {
        await _notifications.cancel(id: TaskDateHelper.getNotificationId(id));
        await _notifications.cancel(
          id: TaskDateHelper.getUrgencyNotificationId(id),
        );
      }
    } catch (_) {}

    // Solicitar permisos en Android 13+ (S24 Ultra usa Android 14/16)
    if (Platform.isAndroid) {
      final androidPlatform = _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlatform?.requestNotificationsPermission();
    }

    // 2. Inicializar WorkManager para sincronización inteligente en segundo plano
    try {
      await Workmanager().initialize(callbackDispatcher);

      await Workmanager().registerPeriodicTask(
        "utp_periodic_sync_id",
        utpSyncTaskKey,
        frequency: const Duration(minutes: 15),
        initialDelay: const Duration(minutes: 15),
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: false,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(minutes: 1),
      );
    } catch (e) {
      // Manejo silencioso en plataformas sin soporte
    }
  }

  // Notificar nueva tarea encontrada
  static Future<void> showNewTaskNotification(AssignmentTask task) async {
    if (kIsWeb || !Platform.isAndroid) return;

    const androidDetails = AndroidNotificationDetails(
      notificationChannelId,
      notificationChannelName,
      channelDescription: notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      color: Color(0xFF38A169),
    );
    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: TaskDateHelper.getNotificationId(task.id),
      title: 'UTP: Nueva tarea disponible',
      body: '${task.title} (${task.course}) • Entrega: ${task.deadline}',
      notificationDetails: details,
    );
  }

  // Notificar tarea próxima a expirar
  static Future<void> showUrgentTaskNotification(AssignmentTask task) async {
    if (kIsWeb || !Platform.isAndroid) return;

    const androidDetails = AndroidNotificationDetails(
      notificationChannelId,
      notificationChannelName,
      channelDescription: notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      color: Color(0xFFE53E3E),
    );
    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: TaskDateHelper.getUrgencyNotificationId(task.id),
      title: '⚠️ UTP: Tarea próxima a expirar',
      body:
          '"${task.title}" vence pronto (${task.deadline}). ¡No olvides entregarla!',
      notificationDetails: details,
    );
  }

  // Cancelar una notificación específica
  static Future<void> cancelNotification(int id) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _notifications.cancel(id: id);
    } catch (_) {}
  }

  // Cancelar todas las notificaciones
  static Future<void> cancelAllNotifications() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await _notifications.cancelAll();
    } catch (_) {}
  }

  // Cancelar tarea periódica de WorkManager
  static Future<void> cancelPeriodicSync() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await Workmanager().cancelByUniqueName("utp_periodic_sync_id");
    } catch (_) {}
  }

  // Notificación manual o de prueba inmediata
  static Future<void> triggerInstantTestNotification({
    String? title,
    String? body,
  }) async {
    if (kIsWeb || !Platform.isAndroid) return;

    const androidDetails = AndroidNotificationDetails(
      notificationChannelId,
      notificationChannelName,
      channelDescription: notificationChannelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
      color: Color(0xFF38A169),
    );
    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: 999,
      title: title ?? 'UTP Nexus: Sincronización en Segundo Plano Activa',
      body: body ?? 'La app continuará verificando nuevas tareas en Moodle y avisos de Teams aun cuando esté cerrada.',
      notificationDetails: details,
    );
  }
}
