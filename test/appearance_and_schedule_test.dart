import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/core/utils/schedule_date_helper.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/main.dart';

ClassSession session(String code, String day, String time) => ClassSession(
  day: day,
  time: time,
  subject: code,
  code: code,
  room: 'Aula 3-306',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Recurring timetable', () {
    test('Unsorted classes select the current and next session', () {
      final result = ScheduleDateHelper.resolve([
        session('later', 'Lunes', '19:30 - 21:55'),
        session('current', 'Lunes', '17:50 - 19:25'),
      ], now: DateTime(2026, 10, 5, 18));
      expect(result.current?.session.code, 'current');
      expect(result.next?.session.code, 'later');
    });
    test('End boundary and gaps never show a finished class as current', () {
      final result = ScheduleDateHelper.resolve([
        session('ended', 'Lunes', '17:50 - 19:25'),
        session('next', 'Lunes', '19:30 - 21:55'),
      ], now: DateTime(2026, 10, 5, 19, 25));
      expect(result.current, isNull);
      expect(result.next?.session.code, 'next');
    });
    test('Next class crosses the weekend', () {
      final result = ScheduleDateHelper.resolve([
        session('monday', 'Lunes', '17:50 - 19:25'),
      ], now: DateTime(2026, 10, 9, 22));
      expect(result.current, isNull);
      expect(result.next?.start, DateTime(2026, 10, 12, 17, 50));
    });
    test('After the last class next can be the same weekday next week', () {
      final result = ScheduleDateHelper.resolve([
        session('monday', 'Lunes', '17:50 - 19:25'),
      ], now: DateTime(2026, 10, 5, 22));
      expect(result.next?.start, DateTime(2026, 10, 12, 17, 50));
    });
    test('Empty and invalid timetable has no fabricated class', () {
      final result = ScheduleDateHelper.resolve([
        session('bad', 'Lunes', '28:00 - 29:00'),
        session('backwards', 'Lunes', '18:00 - 17:00'),
      ], now: DateTime(2026, 10, 5));
      expect(result.current, isNull);
      expect(result.next, isNull);
      expect(ScheduleDateHelper.resolve([]).next, isNull);
    });
  });

  testWidgets(
    'Automatic theme follows the system; manual selection survives changes and restart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await ThemeController.init();
      expect(ThemeController.mode.value, ThemeMode.system);
      expect(ThemeController.isDarkMode.value, false);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      expect(ThemeController.isDarkMode.value, true);
      await ThemeController.setMode(ThemeMode.light);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      expect(ThemeController.isDarkMode.value, false);
      await ThemeController.init();
      expect(ThemeController.mode.value, ThemeMode.light);
      await ThemeController.setMode(ThemeMode.system);
      expect(ThemeController.isDarkMode.value, true);
      await ThemeController.init();
      expect(ThemeController.mode.value, ThemeMode.system);
    },
  );

  testWidgets('Legacy explicit theme preference is preserved', (tester) async {
    SharedPreferences.setMockInitialValues({'utp_is_dark_mode': true});
    await ThemeController.init();
    expect(ThemeController.mode.value, ThemeMode.dark);
    expect(
      (await SharedPreferences.getInstance()).getString(
        ThemeController.preferenceKey,
      ),
      'dark',
    );
  });

  testWidgets(
    'Home prioritizes deliveries, updates completion and exposes all themes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await ThemeController.init();
      await TaskController.init();
      TaskController.assignments.value = [
        AssignmentTask(
          id: 'later',
          title: 'Entrega posterior',
          course: 'Proyectos',
          deadline: '',
          remainingTime: '',
          isSubmitted: false,
          platform: 'Teams',
          dueDate: DateTime.now().add(const Duration(days: 3)),
        ),
        AssignmentTask(
          id: 'first',
          title: 'Entrega urgente',
          course: 'Finanzas',
          deadline: '',
          remainingTime: '',
          isSubmitted: false,
          platform: 'Moodle',
          dueDate: DateTime.now().add(const Duration(hours: 2)),
        ),
      ];
      await tester.pumpWidget(const UtpHubApp());
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Entrega urgente')).dy,
        lessThan(tester.getTopLeft(find.text('Entrega posterior')).dy),
      );
      expect(find.text('SIGUIENTE CLASE'), findsOneWidget);
      TaskController.completedTaskIds.value = {'first'};
      await tester.pumpAndSettle();
      expect(find.text('Entrega urgente'), findsNothing);
      await tester.tap(find.byTooltip('Apariencia'));
      await tester.pumpAndSettle();
      expect(find.text('Automático'), findsOneWidget);
      await tester.tap(find.text('Oscuro'));
      await tester.pumpAndSettle();
      expect(ThemeController.mode.value, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.text('Apariencia'))).brightness,
        Brightness.dark,
      );
      await tester.tap(find.text('Claro'));
      await tester.pumpAndSettle();
      expect(ThemeController.mode.value, ThemeMode.light);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      TaskController.assignments.value = [];
      TaskController.completedTaskIds.value = {};
    },
  );

  testWidgets('Home and appearance fit a compact screen with enlarged text', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await ThemeController.init();
    await TaskController.init();
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'HubSans'),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: const MainShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Apariencia'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
