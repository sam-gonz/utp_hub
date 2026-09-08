import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/data/utp_repository.dart';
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

  final courses = [
    "Todas",
    "Gerencia",
    "IA Aplicada",
    "Admin Financiera",
    "SIG",
  ];

  @override
  void initState() {
    super.initState();
    locallyDoneTaskIds = TaskController.completedTaskIds.value;
    TaskController.completedTaskIds.addListener(_onTasksChanged);
    _loadLocallyDoneTasks();
  }

  @override
  void dispose() {
    TaskController.completedTaskIds.removeListener(_onTasksChanged);
    super.dispose();
  }

  void _onTasksChanged() {
    if (mounted) {
      setState(() {
        locallyDoneTaskIds = TaskController.completedTaskIds.value;
      });
    }
  }

  Future<void> _loadLocallyDoneTasks() async {
    await TaskController.init();
    if (mounted) {
      setState(() {
        locallyDoneTaskIds = TaskController.completedTaskIds.value;
      });
    }
  }

  Future<void> _toggleTaskDone(String taskId) async {
    HapticFeedback.selectionClick();
    await TaskController.toggleTask(taskId);
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      await _loadLocallyDoneTasks();
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final allTasks = UtpRepository.assignments;

    final filtered = allTasks.where((t) {
      final isDone = t.isSubmitted || locallyDoneTaskIds.contains(t.id);
      final matchesStatus = statusFilter == "Todas"
          ? true
          : statusFilter == "Pendientes"
              ? !isDone
              : isDone;

      final matchesCourse = courseFilter == "Todas"
          ? true
          : t.course.toLowerCase().contains(courseFilter.toLowerCase());

      return matchesStatus && matchesCourse;
    }).toList();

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
              120, // Previene cualquier desborde con el dock
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabecera Minimalista
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "TAREAS & LABS",
                            style: GoogleFonts.nunito(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Moodle UTP & Microsoft Teams",
                            style: GoogleFonts.nunito(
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.pastelLilac,
                          border: Border.all(
                            color: AppTheme.isDark ? const Color(0xFF3F2B57) : const Color(0xFFE2D6F0),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(LucideIcons.globe, size: 12, color: AppTheme.pastelLilacText),
                            const SizedBox(width: 5),
                            Text(
                              "PORTAL",
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.pastelLilacText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 14),

                // Filtros de Estado Planos Minimalistas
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
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isSel ? AppTheme.pastelSage : AppTheme.bgCard,
                            border: Border.all(
                              color: isSel ? AppTheme.pastelSageText : AppTheme.borderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            f.toUpperCase(),
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: isSel ? FontWeight.w900 : FontWeight.w600,
                              color: isSel ? AppTheme.pastelSageText : AppTheme.textSecondary,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Filtros de Materias Desplazables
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
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                          decoration: BoxDecoration(
                            color: isSel ? AppTheme.pastelBlue : AppTheme.bgCard,
                            border: Border.all(
                              color: isSel ? AppTheme.pastelBlueText : AppTheme.borderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            c,
                            style: GoogleFonts.nunito(
                              fontSize: 11.5,
                              fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                              color: isSel ? AppTheme.pastelBlueText : AppTheme.textMuted,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Contador de resultados
                Text(
                  "ENTREGAS (${filtered.length})",
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),

                // Lista de Tareas dividida con líneas de 1px
                if (filtered.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                    ),
                    child: Center(
                      child: Text(
                        "No hay tareas que coincidan con los filtros.",
                        style: GoogleFonts.nunito(
                          color: AppTheme.textMuted,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                      itemBuilder: (context, idx) {
                        final t = filtered[idx];
                        return _buildTaskRow(t);
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskRow(AssignmentTask t) {
    final isLocallyDone = locallyDoneTaskIds.contains(t.id);
    final isDone = t.isSubmitted || isLocallyDone;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Checkbox minimalista cuadrado (0 redondeados)
          GestureDetector(
            onTap: () => _toggleTaskDone(t.id),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(top: 2, right: 10),
              decoration: BoxDecoration(
                color: isDone ? AppTheme.pastelSage : AppTheme.bgSurface,
                border: Border.all(
                  color: isDone ? AppTheme.pastelSageText : AppTheme.borderSubtle,
                  width: 1.2,
                ),
              ),
              child: isDone
                  ? Center(
                      child: Icon(
                        LucideIcons.check,
                        size: 13,
                        color: AppTheme.pastelSageText,
                      ),
                    )
                  : null,
            ),
          ),

          // Contenido con control de overflow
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
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        color: AppTheme.pastelSage,
                        child: Text(
                          "HECHO POR TI",
                          style: GoogleFonts.nunito(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.pastelSageText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        t.deadline,
                        style: GoogleFonts.nunito(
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
                Text(
                  t.title,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isDone ? AppTheme.textMuted : AppTheme.textPrimary,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  t.course,
                  style: GoogleFonts.nunito(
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

          // Botón abrir plano minimalista
          GestureDetector(
            onTap: () => ExternalLauncher.openTask(t),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
              ),
              child: Icon(
                t.platform.toLowerCase().contains("team") ? LucideIcons.externalLink : LucideIcons.globe,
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
