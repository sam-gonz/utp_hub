import 'package:flutter/material.dart';

import '../../../core/utils/task_date_helper.dart';
import '../../widgets/connection_status_card.dart';

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/presentation/widgets/badge_pill.dart';

class MoodleView extends StatefulWidget {
  const MoodleView({super.key});

  @override
  State<MoodleView> createState() => _MoodleViewState();
}

class _MoodleViewState extends State<MoodleView> {
  String statusFilter = "Todas";
  String courseFilter = "Todas";
  Set<String> locallyDoneTaskIds = {};

  // Conjuntos de IDs transicionando con animación suave antes de conmutar de sección
  final Set<String> _animatingOutPending = {};
  final Set<String> _animatingOutCompleted = {};

  @override
  void initState() {
    super.initState();
    locallyDoneTaskIds = TaskController.completedTaskIds.value;
    TaskController.completedTaskIds.addListener(_onTasksChanged);
    TaskController.assignments.addListener(_onTasksChanged);
  }

  @override
  void dispose() {
    TaskController.completedTaskIds.removeListener(_onTasksChanged);
    TaskController.assignments.removeListener(_onTasksChanged);
    super.dispose();
  }

  void _onTasksChanged() {
    if (mounted) {
      setState(() {
        locallyDoneTaskIds = TaskController.completedTaskIds.value;
      });
    }
  }

  Future<void> _toggleTask(
    String taskId, {
    required bool isPendingSection,
  }) async {
    // Evitar doble pulsación mientras una animación esté en curso
    if (_animatingOutPending.contains(taskId) ||
        _animatingOutCompleted.contains(taskId)) {
      return;
    }

    if (TaskController.currentAssignments.any(
      (t) => t.id == taskId && t.isSubmitted,
    )) {
      return;
    }
    HapticFeedback.selectionClick();

    setState(() {
      if (isPendingSection) {
        _animatingOutPending.add(taskId);
      } else {
        _animatingOutCompleted.add(taskId);
      }
    });

    // Duración de la animación fluida de colapso vertical y desvanecimiento
    await Future.delayed(const Duration(milliseconds: 280));

    if (!mounted) return;
    if (isPendingSection) {
      _animatingOutPending.remove(taskId);
    } else {
      _animatingOutCompleted.remove(taskId);
    }

    await TaskController.toggleTask(taskId);

    if (mounted) {
      setState(() {
        locallyDoneTaskIds = TaskController.completedTaskIds.value;
      });
    }
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    await TaskController.sync();
    if (mounted) {
      setState(() {
        locallyDoneTaskIds = TaskController.completedTaskIds.value;
      });
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final allTasks = TaskController.currentAssignments;
    final courses = ['Todas', ...allTasks.map((t) => t.course).toSet()];
    if (!courses.contains(courseFilter)) courseFilter = 'Todas';

    // Filtro por materia
    final courseFiltered = allTasks.where((t) {
      if (courseFilter == "Todas") return true;
      return t.course.toLowerCase().contains(courseFilter.toLowerCase());
    }).toList();

    // Separar en dos colecciones: Pendientes (arriba) y Completadas (abajo)
    final pendingTasks = <AssignmentTask>[];
    final completedTasks = <AssignmentTask>[];

    for (final t in courseFiltered) {
      final isDoneInModel = t.isSubmitted || locallyDoneTaskIds.contains(t.id);

      if (_animatingOutPending.contains(t.id)) {
        // Se mantiene temporalmente en pendientes para la animación suave de salida
        pendingTasks.add(t);
      } else if (_animatingOutCompleted.contains(t.id)) {
        // Se mantiene temporalmente en completadas para la animación suave de salida
        completedTasks.add(t);
      } else if (isDoneInModel) {
        completedTasks.add(t);
      } else {
        pendingTasks.add(t);
      }
    }

    final showPending = statusFilter == "Todas" || statusFilter == "Pendientes";
    final showCompleted =
        statusFilter == "Todas" || statusFilter == "Completadas";
    final hasNoTasksAtAll = pendingTasks.isEmpty && completedTasks.isEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppTheme.textPrimary,
          backgroundColor: AppTheme.bgCard,
          strokeWidth: 2.0,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              topInset > 0 ? topInset + 12 : 20,
              16,
              110, // Espacio para que el contenido termine limpiamente antes del dock
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ConnectionStatusCard(),
                // Cabecera Glassmórfica
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TAREAS & ENTREGAS",
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Moodle UTP & Microsoft Teams",
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textMuted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => ExternalLauncher.openMoodle(),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.neutralPill,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.neutralPillBorder,
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.globe,
                              size: 12,
                              color: AppTheme.textPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "PORTAL",
                              style: TextStyle(
                                fontFamily: 'HubSans',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Filtros de Estado en Cápsulas Glassmórficas Neutras
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: ["Todas", "Pendientes", "Completadas"].map((f) {
                      final isSel = statusFilter == f;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => statusFilter = f);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? AppTheme.neutralActivePill
                                : AppTheme.neutralPill,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusPill,
                            ),
                            border: Border.all(
                              color: isSel
                                  ? AppTheme.glassBorder
                                  : AppTheme.neutralPillBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            f.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 11,
                              fontWeight: isSel
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSel
                                  ? AppTheme.neutralActiveText
                                  : AppTheme.textSecondary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 10),

                // Filtros de Materias en Cápsulas Glassmórficas
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: courses.map((c) {
                      final isSel = courseFilter == c;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => courseFilter = c);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: isSel
                                ? AppTheme.neutralActivePill
                                : AppTheme.neutralPill,
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusPill,
                            ),
                            border: Border.all(
                              color: isSel
                                  ? AppTheme.glassBorder
                                  : AppTheme.neutralPillBorder,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 11.5,
                              fontWeight: isSel
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSel
                                  ? AppTheme.neutralActiveText
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Contenido de Actividades
                if (hasNoTasksAtAll) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 28,
                      horizontal: 16,
                    ),
                    decoration: AppTheme.glassDecoration(radius: 20),
                    child: Center(
                      child: Text(
                        "No hay tareas que coincidan con los filtros.",
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          color: AppTheme.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // 1. SECCIÓN PENDIENTES (Siempre arriba)
                  if (showPending) ...[
                    _buildSectionLabel(
                      title: "PENDIENTES",
                      count: pendingTasks.length,
                      icon: LucideIcons.clock,
                      bgColor: AppTheme.pastelPeach,
                      textColor: AppTheme.pastelPeachText,
                    ),
                    const SizedBox(height: 8),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.topCenter,
                      child: pendingTasks.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 16,
                              ),
                              decoration: AppTheme.glassDecoration(radius: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    LucideIcons.checkCheck,
                                    size: 16,
                                    color: AppTheme.pastelSageText,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "¡Al día! No tienes entregas pendientes.",
                                      style: TextStyle(
                                        fontFamily: 'HubSans',
                                        color: AppTheme.textSecondary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: AppTheme.glassDecoration(radius: 22),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (int i = 0; i < pendingTasks.length; i++)
                                    _buildCollapsingTaskItem(
                                      key: ValueKey(
                                        'pending_${pendingTasks[i].id}',
                                      ),
                                      task: pendingTasks[i],
                                      isPendingSection: true,
                                      isLast: i == pendingTasks.length - 1,
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ],

                  // 2. SEPARADOR Y SECCIÓN COMPLETADAS (Siempre abajo)
                  if (showCompleted) ...[
                    if (showPending) const SizedBox(height: 22),
                    _buildSectionLabel(
                      title: "COMPLETADAS",
                      count: completedTasks.length,
                      icon: LucideIcons.checkCircle2,
                      bgColor: AppTheme.pastelSage,
                      textColor: AppTheme.pastelSageText,
                    ),
                    const SizedBox(height: 8),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOutCubic,
                      alignment: Alignment.topCenter,
                      child: completedTasks.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 16,
                                horizontal: 16,
                              ),
                              decoration: AppTheme.glassDecoration(radius: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    LucideIcons.info,
                                    size: 15,
                                    color: AppTheme.textMuted,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "Las entregas completadas se archivarán aquí.",
                                      style: TextStyle(
                                        fontFamily: 'HubSans',
                                        color: AppTheme.textMuted,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: AppTheme.glassDecoration(radius: 22),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (
                                    int i = 0;
                                    i < completedTasks.length;
                                    i++
                                  )
                                    _buildCollapsingTaskItem(
                                      key: ValueKey(
                                        'completed_${completedTasks[i].id}',
                                      ),
                                      task: completedTasks[i],
                                      isPendingSection: false,
                                      isLast: i == completedTasks.length - 1,
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Etiqueta visual glassmórfica que separa claramente Pendientes de Completadas
  Widget _buildSectionLabel({
    required String title,
    required int count,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: textColor.withValues(alpha: 0.35),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 12, color: textColor),
              const SizedBox(width: 6),
              Text(
                "$title ($count)",
                style: TextStyle(
                  fontFamily: 'HubSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Divider(
            height: 1,
            thickness: 1,
            color: AppTheme.glassBorderSubtle,
          ),
        ),
      ],
    );
  }

  /// Elemento con colapso animado fluido de altura y opacidad
  Widget _buildCollapsingTaskItem({
    required Key key,
    required AssignmentTask task,
    required bool isPendingSection,
    required bool isLast,
  }) {
    final isCollapsing = isPendingSection
        ? _animatingOutPending.contains(task.id)
        : _animatingOutCompleted.contains(task.id);

    final isVisuallyDone = isPendingSection ? isCollapsing : !isCollapsing;

    return ClipRect(
      key: key,
      child: AnimatedAlign(
        alignment: Alignment.topCenter,
        heightFactor: isCollapsing ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOutCubic,
        child: AnimatedOpacity(
          opacity: isCollapsing ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOutCubic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTaskRow(
                task,
                isDone: isVisuallyDone,
                isPendingSection: isPendingSection,
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppTheme.glassBorderSubtle,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fila de la tarea con animaciones suaves estilo iOS en checkbox y título
  Widget _buildTaskRow(
    AssignmentTask t, {
    required bool isDone,
    required bool isPendingSection,
  }) {
    final isLocallyDone = locallyDoneTaskIds.contains(t.id);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox estilo Apple Reminders (squircle redondeado)
          GestureDetector(
            key: ValueKey('checkbox_${t.id}'),
            onTap: () => _toggleTask(t.id, isPendingSection: isPendingSection),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 22,
              height: 22,
              margin: const EdgeInsets.only(top: 2, right: 10),
              decoration: BoxDecoration(
                color: isDone ? AppTheme.pastelSage : AppTheme.glassSurface,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: isDone
                      ? AppTheme.pastelSageText
                      : AppTheme.glassBorder,
                  width: 1.2,
                ),
                boxShadow: isDone
                    ? [
                        BoxShadow(
                          color: AppTheme.pastelSageText.withValues(alpha: 0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ]
                    : null,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                child: isDone
                    ? Icon(
                        LucideIcons.check,
                        key: const ValueKey('checked'),
                        size: 14,
                        color: AppTheme.pastelSageText,
                      )
                    : const SizedBox.shrink(key: ValueKey('unchecked')),
              ),
            ),
          ),

          // Contenido principal de la actividad
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BadgePill(label: t.platform),
                    const SizedBox(width: 6),
                    if (isLocallyDone) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.pastelSage,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "HECHO POR TI",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.pastelSageText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        '${t.deadline} • ${TaskDateHelper.remainingLabel(t)}',
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                    decoration: isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  child: Text(t.title),
                ),
                const SizedBox(height: 2),
                Text(
                  t.course,
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Botón abrir enlace estilo glass
          GestureDetector(
            onTap: () => ExternalLauncher.openTask(t),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.glassButtonBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppTheme.glassButtonBorder,
                  width: 1.0,
                ),
              ),
              child: Icon(
                t.platform.toLowerCase().contains("team")
                    ? LucideIcons.externalLink
                    : LucideIcons.globe,
                size: 13,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
