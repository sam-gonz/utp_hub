import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/schedule_date_helper.dart';
import '../../../core/utils/task_date_helper.dart';
import '../../../data/utp_repository.dart';
import '../../../domain/entities/academic_entities.dart';
import '../../controllers/task_controller.dart';
import '../../widgets/appearance_sheet.dart';
import '../../widgets/connection_status_card.dart';
import '../search/spotlight_search_modal.dart';
import '../accounts/accounts_view.dart';
import '../spen/spen_canvas_modal.dart';

class DashboardView extends StatefulWidget {
  final ValueChanged<int> onNavigateToTab;
  final DateTime Function()? clock;
  const DashboardView({super.key, required this.onNavigateToTab, this.clock});
  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  Timer? _clock;
  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    await TaskController.sync();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          TaskController.syncErrors.value.isEmpty
              ? 'Tus tareas están actualizadas.'
              : 'No se pudo consultar todo. Revisa tus cuentas.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.clock?.call() ?? DateTime.now();
    final classes = ScheduleDateHelper.resolve(
      UtpRepository.fullSchedule,
      now: now,
    );
    final typography = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: Listenable.merge([
        TaskController.assignments,
        TaskController.completedTaskIds,
        TaskController.syncErrors,
        TaskController.platformLastSync,
        TaskController.isSyncing,
      ]),
      builder: (context, _) {
        final tasks = TaskController.pendingTasks
          ..sort(TaskDateHelper.compareTasks);
        final requiresConnection =
            TaskController.syncErrors.value.isNotEmpty ||
            TaskController.platformLastSync.value.isEmpty;
        final urgentCount = tasks
            .where((t) => TaskDateHelper.isNearExpiration(t, now: now))
            .length;
        final overdueCount = tasks.where((t) {
          final due = t.dueDate ?? TaskDateHelper.parseDeadline(t.deadline);
          return due != null && due.isBefore(now);
        }).length;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.paddingOf(context).top + 12,
                  20,
                  120 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'UTP HUB',
                            style: typography.labelLarge?.copyWith(
                              letterSpacing: 2,
                              color: AppTheme.accentMinimal,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Buscar en la app',
                          icon: const Icon(LucideIcons.search, size: 21),
                          onPressed: () => SpotlightSearchModal.show(
                            context,
                            onNavigateToTab: widget.onNavigateToTab,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Apariencia',
                          icon: const Icon(
                            LucideIcons.slidersHorizontal,
                            size: 21,
                          ),
                          onPressed: () => AppearanceSheet.show(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${ScheduleDateHelper.days[now.weekday - 1]}, ${now.day} ${_month(now.month)}',
                      style: typography.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Tu día, en orden.', style: typography.headlineMedium),
                    const SizedBox(height: 24),
                    _sectionHeader(
                      'Tareas pendientes',
                      tasks.isEmpty ? null : '${tasks.length}',
                      onTap: () => widget.onNavigateToTab(2),
                      action: 'Ver todas',
                    ),
                    const SizedBox(height: 8),
                    if (tasks.isEmpty)
                      _emptyTasks(requiresConnection)
                    else ...[
                      if (urgentCount > 0 || overdueCount > 0)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (urgentCount > 0)
                                _status(
                                  '$urgentCount ${urgentCount == 1 ? 'vence' : 'vencen'} en 24 h',
                                  AppTheme.warningText,
                                  AppTheme.statusWarning,
                                ),
                              if (overdueCount > 0)
                                _status(
                                  '$overdueCount ${overdueCount == 1 ? 'vencida' : 'vencidas'}',
                                  AppTheme.dangerText,
                                  AppTheme.statusDanger,
                                ),
                            ],
                          ),
                        ),
                      Container(
                        decoration: AppTheme.glassDecoration(),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var i = 0; i < tasks.take(2).length; i++) ...[
                              if (i > 0)
                                Divider(
                                  height: 1,
                                  indent: 18,
                                  endIndent: 18,
                                  color: AppTheme.borderSubtle,
                                ),
                              _taskRow(tasks[i], now),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    _sectionHeader(
                      'Tus clases',
                      null,
                      onTap: () => widget.onNavigateToTab(1),
                      action: 'Horario',
                    ),
                    const SizedBox(height: 8),
                    _classesCard(classes, now),
                    const SizedBox(height: 8),
                    Text(
                      'Según tu horario local.',
                      style: typography.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const ConnectionStatusCard(),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => SpenCanvasModal.show(
                            context,
                            title: 'Notas rápidas',
                          ),
                          icon: const Icon(LucideIcons.penTool, size: 17),
                          label: const Text('Notas rápidas'),
                        ),
                        OutlinedButton.icon(
                          onPressed: TaskController.isSyncing.value
                              ? null
                              : _refresh,
                          icon: Icon(LucideIcons.refreshCw, size: 17),
                          label: Text(
                            TaskController.isSyncing.value
                                ? 'Consultando…'
                                : 'Actualizar',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sectionHeader(
    String title,
    String? count, {
    required VoidCallback onTap,
    required String action,
  }) => Row(
    children: [
      Expanded(
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (count != null)
              _status(count, AppTheme.accentMinimal, AppTheme.accentMuted),
          ],
        ),
      ),
      TextButton(onPressed: onTap, child: Text(action)),
    ],
  );

  Widget _status(String text, Color ink, Color fill) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ink),
    ),
  );

  Widget _emptyTasks(bool requiresConnection) => Container(
    padding: const EdgeInsets.all(20),
    decoration: AppTheme.glassDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          requiresConnection ? LucideIcons.listChecks : LucideIcons.check,
          color: AppTheme.accentMinimal,
          size: 24,
        ),
        const SizedBox(height: 12),
        Text(
          requiresConnection
              ? 'Tus entregas, en un solo lugar.'
              : 'No tienes tareas pendientes.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          requiresConnection
              ? 'Conecta Moodle y Teams para consultar tus tareas. Aquí aparecerán las próximas entregas.'
              : 'Las tareas de la última consulta están completadas.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppTheme.textSecondary,
          ),
        ),
        if (requiresConnection) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => AccountsView.open(context),
            icon: const Icon(LucideIcons.link, size: 17),
            label: const Text('Conectar mis cuentas'),
          ),
        ],
      ],
    ),
  );

  Widget _taskRow(AssignmentTask task, DateTime now) {
    final due = task.dueDate ?? TaskDateHelper.parseDeadline(task.deadline);
    final overdue = due != null && due.isBefore(now);
    final urgent = TaskDateHelper.isNearExpiration(task, now: now);
    final ink = overdue
        ? AppTheme.dangerText
        : urgent
        ? AppTheme.warningText
        : AppTheme.textSecondary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => widget.onNavigateToTab(2),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 3,
                height: 42,
                decoration: BoxDecoration(
                  color: overdue
                      ? AppTheme.dangerText
                      : urgent
                      ? AppTheme.warningText
                      : AppTheme.accentMinimal,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.course} · ${task.platform}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${TaskDateHelper.remainingLabel(task, now: now)}${due == null ? '' : ' · ${due.day} ${_month(due.month)}, ${due.hour.toString().padLeft(2, '0')}:${due.minute.toString().padLeft(2, '0')}'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _classesCard(ScheduleSnapshot schedule, DateTime now) => Container(
    decoration: AppTheme.glassDecoration(),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (schedule.current != null)
          _classRow(schedule.current!, true, now)
        else
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(LucideIcons.clock, size: 20, color: AppTheme.textMuted),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sin clase en curso',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Divider(
          height: 1,
          indent: 18,
          endIndent: 18,
          color: AppTheme.borderSubtle,
        ),
        if (schedule.next != null)
          _classRow(schedule.next!, false, now)
        else
          Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              'No hay otra clase en tu horario.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
      ],
    ),
  );

  Widget _classRow(
    ScheduledClass entry,
    bool current,
    DateTime now,
  ) => Material(
    color: current ? AppTheme.accentMuted : Colors.transparent,
    child: InkWell(
      onTap: () => widget.onNavigateToTab(1),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                current ? LucideIcons.radio : LucideIcons.calendarDays,
                size: 20,
                color: AppTheme.accentMinimal,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    current ? 'CLASE ACTUAL' : 'SIGUIENTE CLASE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentMinimal,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    entry.session.subject,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${ScheduleDateHelper.dayLabel(entry.start, now: now)} · ${entry.session.time}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    entry.session.room,
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _month(int month) => const [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ][month - 1];
}
