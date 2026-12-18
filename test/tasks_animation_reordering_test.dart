import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/presentation/views/moodle/moodle_view.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.init();
    await TaskController.init();
    TaskController.completedTaskIds.value = {};

    // 4 actividades de prueba sin completar
    TaskController.assignments.value = [
      const AssignmentTask(
        id: "TASK-1",
        title: "Actividad 1",
        course: "Gerencia",
        deadline: "10 Sep 2026",
        remainingTime: "En 2 días",
        isSubmitted: false,
        platform: "Moodle",
      ),
      const AssignmentTask(
        id: "TASK-2",
        title: "Actividad 2",
        course: "Gerencia",
        deadline: "11 Sep 2026",
        remainingTime: "En 3 días",
        isSubmitted: false,
        platform: "Moodle",
      ),
      const AssignmentTask(
        id: "TASK-3",
        title: "Actividad 3",
        course: "Gerencia",
        deadline: "12 Sep 2026",
        remainingTime: "En 4 días",
        isSubmitted: false,
        platform: "Teams",
      ),
      const AssignmentTask(
        id: "TASK-4",
        title: "Actividad 4",
        course: "Gerencia",
        deadline: "13 Sep 2026",
        remainingTime: "En 5 días",
        isSubmitted: false,
        platform: "Teams",
      ),
    ];
  });

  testWidgets('Tareas sin completar están arriba y al completarlas se mueven a COMPLETADAS', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MoodleView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verificar etiquetas iniciales
    expect(find.text("PENDIENTES (4)"), findsOneWidget);
    expect(find.text("COMPLETADAS (0)"), findsOneWidget);

    // 2. Verificar que las 4 actividades están presentes
    expect(find.text("Actividad 1"), findsOneWidget);
    expect(find.text("Actividad 2"), findsOneWidget);
    expect(find.text("Actividad 3"), findsOneWidget);
    expect(find.text("Actividad 4"), findsOneWidget);

    // 3. Marcar Actividad 2
    await tester.ensureVisible(find.byKey(const ValueKey('checkbox_TASK-2')));
    await tester.tap(find.byKey(const ValueKey('checkbox_TASK-2')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Ahora PENDIENTES tiene 3 y COMPLETADAS tiene 1
    expect(find.text("PENDIENTES (3)"), findsOneWidget);
    expect(find.text("COMPLETADAS (1)"), findsOneWidget);

    // 4. Marcar Actividad 3
    await tester.ensureVisible(find.byKey(const ValueKey('checkbox_TASK-3')));
    await tester.tap(find.byKey(const ValueKey('checkbox_TASK-3')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Ahora PENDIENTES tiene 2 (Actividad 1 y 4) y COMPLETADAS tiene 2 (Actividad 2 y 3)
    expect(find.text("PENDIENTES (2)"), findsOneWidget);
    expect(find.text("COMPLETADAS (2)"), findsOneWidget);

    // 5. Verificar que TaskController refleja los estados
    expect(TaskController.isTaskIdCompleted("TASK-1"), isFalse);
    expect(TaskController.isTaskIdCompleted("TASK-4"), isFalse);
    expect(TaskController.isTaskIdCompleted("TASK-2"), isTrue);
    expect(TaskController.isTaskIdCompleted("TASK-3"), isTrue);
  });
}
