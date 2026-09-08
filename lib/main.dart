import 'package:flutter/material.dart';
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
  await BackgroundSyncService.initialize();
  await WidgetSyncService.updateWidgetData();
  
  // Configuración Edge-to-Edge nativa para Android moderno (Samsung One UI / S24 Ultra)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  runApp(const UtpHubApp());
}

class UtpHubApp extends StatelessWidget {
  const UtpHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.isDarkMode,
      builder: (context, isDark, _) {
        return MaterialApp(
          title: 'UTP Hub',
          debugShowCheckedModeBanner: false,
          theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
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

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentTab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardView(onNavigateToTab: (idx) => setState(() => _currentTab = idx)),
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
          statusBarIconBrightness: ThemeController.isDarkMode.value ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: ThemeController.isDarkMode.value ? Brightness.light : Brightness.dark,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(
            key: ValueKey<int>(_currentTab),
            child: screens[_currentTab],
          ),
        ),
      ),
      bottomNavigationBar: FrostedDock(
        selectedIndex: _currentTab,
        onItemSelected: (idx) {
          HapticFeedback.lightImpact();
          setState(() => _currentTab = idx);
        },
      ),
    );
  }
}
