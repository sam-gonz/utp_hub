import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/core/utils/task_date_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TaskController.completedTaskIds.value = {};
    TaskController.assignments.value = [
      const AssignmentTask(
        id: 'TEAMS-01',
        title: 'Fixture',
        course: 'Curso',
        deadline: '',
        remainingTime: '',
        isSubmitted: false,
        platform: 'Teams',
      ),
    ];
  });

  test('Inicialmente TEAMS-01 está pendiente', () {
    final pending = TaskController.pendingTasks;
    expect(pending.any((t) => t.id == 'TEAMS-01'), isTrue);
    expect(TaskController.isTaskIdCompleted('TEAMS-01'), isFalse);
  });

  test(
    'Al marcar TEAMS-01 como completada, se excluye de tareas pendientes',
    () async {
      await TaskController.toggleTask('TEAMS-01');

      expect(TaskController.isTaskIdCompleted('TEAMS-01'), isTrue);
      expect(
        TaskController.pendingTasks.any((t) => t.id == 'TEAMS-01'),
        isFalse,
      );

      // Verificar que todas las tareas en UtpRepository estén completadas ahora
      final pending = TaskController.pendingTasks;
      expect(pending.isEmpty, isTrue);

      final completed = TaskController.completedTasks;
      expect(completed.length, equals(TaskController.assignments.value.length));
    },
  );

  test('Desmarcar la tarea la regresa a la lista de pendientes', () async {
    await TaskController.toggleTask('TEAMS-01');
    expect(TaskController.pendingTasks.isEmpty, isTrue);

    await TaskController.toggleTask('TEAMS-01');
    expect(TaskController.pendingTasks.any((t) => t.id == 'TEAMS-01'), isTrue);
    expect(TaskController.isTaskIdCompleted('TEAMS-01'), isFalse);
  });

  test('Init restaura tareas completadas y siembra conocidas desde SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({
      TaskController.prefKeyDoneTasks: ['TEAMS-01'],
    });

    await TaskController.init();
    expect(TaskController.isTaskIdCompleted('TEAMS-01'), isTrue);
    expect(TaskController.pendingTasks.isEmpty, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(TaskController.prefKeyKnownTasks), isTrue);
  });

  group('TaskDateHelper Tests', () {
    test('Parsea fechas en español correctamente', () {
      final dt = TaskDateHelper.parseDeadline('07 Sep 2026 • 23:59');
      expect(dt, isNotNull);
      expect(dt!.year, equals(2026));
      expect(dt.month, equals(9));
      expect(dt.day, equals(7));
      expect(dt.hour, equals(23));
      expect(dt.minute, equals(59));

      final dtAgo = TaskDateHelper.parseDeadline('27 Ago 2026 • 23:59');
      expect(dtAgo, isNotNull);
      expect(dtAgo!.month, equals(8));
      expect(dtAgo.day, equals(27));
    });

    test('isNearExpiration detecta tareas dentro del rango de 24h', () {
      const task = AssignmentTask(
        id: 'TEST-01',
        title: 'Parcial 1',
        course: 'Física',
        deadline: '05 Sep 2026 • 20:00',
        remainingTime: 'Mañana',
        isSubmitted: false,
        platform: 'Moodle',
      );

      // Fecha actual: 4 de Septiembre a las 22:00 (falta 22 horas) -> Próximo a expirar
      final nowNear = DateTime(2026, 9, 4, 22, 0);
      expect(TaskDateHelper.isNearExpiration(task, now: nowNear), isTrue);

      // Fecha actual: 2 de Septiembre (falta 3 días) -> NO próximo a expirar
      final nowFar = DateTime(2026, 9, 2, 10, 0);
      expect(TaskDateHelper.isNearExpiration(task, now: nowFar), isFalse);

      // Tarea ya entregada -> NO próximo a expirar
      const submittedTask = AssignmentTask(
        id: 'TEST-02',
        title: 'Parcial 1',
        course: 'Física',
        deadline: '05 Sep 2026 • 20:00',
        remainingTime: 'Mañana',
        isSubmitted: true,
        platform: 'Moodle',
      );
      expect(
        TaskDateHelper.isNearExpiration(submittedTask, now: nowNear),
        isFalse,
      );
    });

    test('Generación consistente de Notification IDs', () {
      expect(TaskDateHelper.getNotificationId('TEAMS-01'), equals(101));
      expect(TaskDateHelper.getUrgencyNotificationId('TEAMS-01'), equals(102));

      final id = TaskDateHelper.getNotificationId('OTHER-TASK');
      final urgencyId = TaskDateHelper.getUrgencyNotificationId('OTHER-TASK');
      expect(id, isNot(equals(urgencyId)));
      expect(id > 0, isTrue);
      expect(urgencyId > 0, isTrue);
    });

    test('Parsea fechas en formato ISO y formato Teams', () {
      final dtIso = TaskDateHelper.parseDeadline('2026-09-15 11:59 PM');
      expect(dtIso, isNotNull);
      expect(dtIso!.year, equals(2026));
      expect(dtIso.month, equals(9));
      expect(dtIso.day, equals(15));
      expect(dtIso.hour, equals(23));
      expect(dtIso.minute, equals(59));

      final dtTeams = TaskDateHelper.parseDeadline('14 de sep.');
      expect(dtTeams, isNotNull);
      expect(dtTeams!.month, equals(9));
      expect(dtTeams.day, equals(14));
    });
  });

  group('Sync Tests', () {
    test('TaskController.sync() actualiza la lista de asignaciones y guarda en caché', () async {
      final count = await TaskController.sync(triggerNotifications: false);

      expect(count, 0);
      expect(TaskController.assignments.value, isEmpty);
      expect(
        TaskController.syncErrors.value.keys,
        containsAll(['Moodle', 'Teams']),
      );
      expect(TaskController.isSyncing.value, isFalse);
    });
  });
}
