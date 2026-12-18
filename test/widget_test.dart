import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/presentation/views/academic/academic_view.dart';
import 'package:utp_hub/presentation/views/dashboard/dashboard_view.dart';
import 'package:utp_hub/presentation/views/moodle/moodle_view.dart';
import 'package:utp_hub/presentation/views/schedule/schedule_view.dart';
import 'package:utp_hub/presentation/views/teams/teams_view.dart';
import 'package:utp_hub/main.dart';
import 'package:utp_hub/presentation/views/accounts/accounts_view.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.init();
    await TaskController.init();
  });

  testWidgets('UtpHubApp smoke test and title verification', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UtpHubApp());
    await tester.pumpAndSettle();

    expect(find.byType(UtpHubApp), findsOneWidget);
    expect(find.text("UTP HUB"), findsOneWidget);
    expect(find.byType(DashboardView), findsOneWidget);
  });

  testWidgets('Navigation across all tabs renders without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const UtpHubApp());
    await tester.pumpAndSettle();

    // Tab 0: Inicio
    expect(find.byType(DashboardView), findsOneWidget);

    // Tab 1: Clases
    await tester.tap(find.text('Clases'));
    await tester.pumpAndSettle();
    expect(find.byType(ScheduleView), findsOneWidget);

    // Tab 2: Tareas
    await tester.tap(find.text('Tareas'));
    await tester.pumpAndSettle();
    expect(find.byType(MoodleView), findsOneWidget);

    // Tab 3: Anuncios
    await tester.tap(find.text('Anuncios'));
    await tester.pumpAndSettle();
    expect(find.byType(TeamsView), findsOneWidget);

    // Tab 4: Kardex
    await tester.tap(find.text('Kardex'));
    await tester.pumpAndSettle();
    expect(find.byType(AcademicView), findsOneWidget);
  });

  testWidgets('Compact screen (360x640) renders without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const UtpHubApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Check each tab on compact screen
    await tester.tap(find.text('Clases'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Tareas'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Anuncios'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Kardex'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'Account setup stays usable on a compact screen and obscures the Moodle token',
    (tester) async {
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: AccountsView()));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).obscureText,
        true,
      );
      expect(find.text('Cuentas y sincronización'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
