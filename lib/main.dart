import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';

import 'package:utp_hub/core/di/injection_container.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/core/services/background_sync_service.dart';
import 'package:utp_hub/core/services/widget_sync_service.dart';
import 'package:utp_hub/presentation/widgets/frosted_dock.dart';
import 'package:utp_hub/presentation/views/dashboard/dashboard_view.dart';
import 'package:utp_hub/presentation/views/schedule/schedule_view.dart';
import 'package:utp_hub/presentation/views/moodle/moodle_view.dart';
import 'package:utp_hub/presentation/views/teams/teams_view.dart';
import 'package:utp_hub/presentation/views/academic/academic_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicialización de inyección de dependencias
  ServiceLocator.instance.init();

  // Inicialización de tema, tareas, widget y sincronización en segundo plano
  await ThemeController.init();
  await TaskController.init();

  // Configuración Edge-to-Edge nativa para Android moderno (Samsung One UI / S24 Ultra)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  LicenseRegistry.addLicense(() async* {
    final notice = await rootBundle.loadString('assets/fonts/NOTICE.txt');
    final license = await rootBundle.loadString('assets/fonts/LICENSE.txt');
    yield LicenseEntryWithLineBreaks(['Open Sans'], '$notice\n$license');
  });

  runApp(const UtpHubApp());
  unawaited(_startServices());
  unawaited(WidgetSyncService.updateWidgetData());
}

Future<void> _startServices() async {
  try {
    await BackgroundSyncService.initialize();
  } catch (_) {}
  await TaskController.sync();
}

class UtpHubApp extends StatelessWidget {
  const UtpHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        ThemeController.mode,
        ThemeController.isDarkMode,
      ]),
      builder: (context, _) {
        return MaterialApp(
          title: 'UTP Hub',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeController.mode.value,
          home: const MainShellScreen(),
        );
      },
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen>
    with WidgetsBindingObserver {
  Timer? _refreshTimer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(TaskController.sync()),
    );
    TaskController.assignments.addListener(_refreshView);
  }

  void _refreshView() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(TaskController.sync());
    if (state != AppLifecycleState.resumed) {
      _refreshTimer?.cancel();
    } else {
      _refreshTimer?.cancel();
      _refreshTimer = Timer.periodic(
        const Duration(minutes: 1),
        (_) => unawaited(TaskController.sync()),
      );
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    TaskController.assignments.removeListener(_refreshView);
    super.dispose();
  }

  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.isDarkMode.value;
    final screens = [
      DashboardView(
        onNavigateToTab: (idx) => setState(() => _currentTab = idx),
      ),
      const ScheduleView(),
      const MoodleView(),
      const TeamsView(),
      const AcademicView(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bgCanvas,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
        child: Stack(
          children: [
            // Solid backdrop shared by every section.
            Positioned.fill(child: ColoredBox(color: AppTheme.bgCanvas)),

            // Contenido de las pestañas
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: KeyedSubtree(
                  key: ValueKey<int>(_currentTab),
                  child: screens[_currentTab],
                ),
              ),
            ),

            // Persistent navigation above the device safe area.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FrostedDock(
                selectedIndex: _currentTab,
                onItemSelected: (idx) {
                  setState(() => _currentTab = idx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
