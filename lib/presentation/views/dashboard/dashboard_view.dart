import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/core/services/widget_sync_service.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/data/utp_repository.dart';
import 'package:utp_hub/presentation/widgets/badge_pill.dart';
import 'package:utp_hub/presentation/views/schedule/widgets/campus_classroom_modal.dart';
import 'package:utp_hub/presentation/views/search/spotlight_search_modal.dart';
import 'package:utp_hub/presentation/views/spen/spen_canvas_modal.dart';

class DashboardView extends StatefulWidget {
  final Function(int) onNavigateToTab;

  const DashboardView({super.key, required this.onNavigateToTab});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  DateTime _lastSync = DateTime.now();
  bool _isSyncing = false;

  Future<void> _handleRefresh() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    HapticFeedback.mediumImpact();

    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() {
        _lastSync = DateTime.now();
        _isSyncing = false;
      });
      HapticFeedback.lightImpact();

      await WidgetSyncService.updateWidgetData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.bgCard,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: BorderSide(color: AppTheme.borderSubtle, width: 1.0),
            ),
            content: Row(
              children: [
                Icon(LucideIcons.check, size: 14, color: AppTheme.pastelSageText),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "UTP Hub sincronizado correctamente.",
                    style: GoogleFonts.nunito(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final timeStr = DateFormat('h:mm a').format(_lastSync);
    final todayClasses = UtpRepository.todayClasses;
    final primaryClass = todayClasses.isNotEmpty ? todayClasses.first : null;
    final latestAnnouncement = UtpRepository.announcements.isNotEmpty ? UtpRepository.announcements.first : null;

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
              120, // Espacio suficiente para no colisionar con la barra de navegación
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. BARRA SUPERIOR MINIMALISTA CON TÍTULO UTP HUB
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF16A34A), // Indicador verde en línea
                        shape: BoxShape.rectangle,
                      ),
                    ),
                    Text(
                      "UTP HUB",
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const Spacer(),

                    // Botones de acción planos con división de 1px
                    _buildActionButton(
                      icon: LucideIcons.search,
                      onTap: () => SpotlightSearchModal.show(context, onNavigateToTab: widget.onNavigateToTab),
                    ),
                    const SizedBox(width: 6),
                    _buildActionButton(
                      icon: LucideIcons.penTool,
                      onTap: () => SpenCanvasModal.show(context, title: "Notas Rápidas: Campus FISC"),
                    ),
                    const SizedBox(width: 6),
                    ValueListenableBuilder<bool>(
                      valueListenable: ThemeController.isDarkMode,
                      builder: (context, isDark, _) => _buildActionButton(
                        icon: isDark ? LucideIcons.sun : LucideIcons.moon,
                        onTap: () => ThemeController.toggle(),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _buildActionButton(
                      icon: LucideIcons.refreshCw,
                      isLoading: _isSyncing,
                      onTap: _isSyncing ? null : _handleRefresh,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 12),

                // 2. IDENTIDAD ESTUDIANTIL LINEAL
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UtpRepository.studentName,
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Cédula ${UtpRepository.studentCedula} • FISC • Sync $timeStr",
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
                    const BadgePill(label: "II SEMESTRE 2026"),
                  ],
                ),
                const SizedBox(height: 14),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 18),

                // 3. SECCIÓN: HOY EN CAMPUS (CLASE EN VIVO / PRÓXIMA)
                _buildSectionHeader(
                  title: "HOY EN CAMPUS",
                  actionText: "Horario →",
                  onAction: () => widget.onNavigateToTab(1),
                ),
                const SizedBox(height: 8),

                if (primaryClass != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          color: AppTheme.pastelBlue,
                          child: Text(
                            primaryClass.time,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.pastelBlueText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                primaryClass.subject,
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "${primaryClass.code} • ${primaryClass.room}",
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
                          onTap: () => CampusClassroomModal.show(context, primaryClass.room),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.bgSurface,
                              border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                            ),
                            child: Text(
                              "Salón",
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      "No hay sesiones de clase programadas para hoy.",
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 18),

                // 4. SECCIÓN: TAREAS & ENTREGAS PENDIENTES
                ValueListenableBuilder<Set<String>>(
                  valueListenable: TaskController.completedTaskIds,
                  builder: (context, doneIds, _) {
                    final pending = TaskController.pendingTasks;
                    final totalDone = TaskController.completedTasks.length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeader(
                          title: "TAREAS & ENTREGAS",
                          actionText: "Ver todas ($totalDone hechas) →",
                          onAction: () => widget.onNavigateToTab(2),
                        ),
                        const SizedBox(height: 8),

                        if (pending.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.bgCard,
                              border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 3,
                                  height: 32,
                                  color: AppTheme.pastelPeachText,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pending.first.title,
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.textPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        "${pending.first.course} • ${pending.first.deadline}",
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
                                  onTap: () => ExternalLauncher.openTask(pending.first),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppTheme.pastelPeach,
                                      border: Border.all(
                                        color: AppTheme.isDark ? const Color(0xFF4D2A22) : const Color(0xFFF9D8CE),
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Text(
                                      "Abrir",
                                      style: GoogleFonts.nunito(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.pastelPeachText,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.pastelSage.withValues(alpha: 0.3),
                              border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                            ),
                            child: Row(
                              children: [
                                Icon(LucideIcons.checkCheck, size: 15, color: AppTheme.pastelSageText),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Todo al día. No hay entregas pendientes.",
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.pastelSageText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 18),

                // 5. SECCIÓN: ÚLTIMO AVISO ACADÉMICO
                _buildSectionHeader(
                  title: "AVISOS DE CANALES",
                  actionText: "Ver Teams →",
                  onAction: () => widget.onNavigateToTab(3),
                ),
                const SizedBox(height: 8),

                if (latestAnnouncement != null) ...[
                  GestureDetector(
                    onTap: () => widget.onNavigateToTab(3),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  color: AppTheme.pastelLilac,
                                  child: Text(
                                    latestAnnouncement.course,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.nunito(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.pastelLilacText,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                latestAnnouncement.date,
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            latestAnnouncement.snippet,
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // División 1px
                Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                const SizedBox(height: 18),

                // 6. SECCIÓN: MÉTRICAS ACADÉMICAS LINEALES
                _buildSectionHeader(
                  title: "ESTADO ACADÉMICO",
                  actionText: "Ver Kardex →",
                  onAction: () => widget.onNavigateToTab(4),
                ),
                const SizedBox(height: 8),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildMetricItem(
                          label: "ÍNDICE",
                          value: UtpRepository.currentIndex.toStringAsFixed(2),
                          sublabel: "Acumulado",
                          color: AppTheme.pastelSageText,
                        ),
                      ),
                      Container(width: 1, height: 48, color: AppTheme.borderSubtle),
                      Expanded(
                        child: _buildMetricItem(
                          label: "CRÉDITOS",
                          value: "${UtpRepository.totalCredits}",
                          sublabel: "Aprobados",
                          color: AppTheme.pastelBlueText,
                        ),
                      ),
                      Container(width: 1, height: 48, color: AppTheme.borderSubtle),
                      Expanded(
                        child: _buildMetricItem(
                          label: "SALDO",
                          value: "\$${UtpRepository.pendingBalance.toStringAsFixed(2)}",
                          sublabel: "Pendiente",
                          color: AppTheme.pastelButterText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onAction();
          },
          behavior: HitTestBehavior.opaque,
          child: Text(
            actionText,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required String sublabel,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            sublabel,
            style: GoogleFonts.nunito(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    VoidCallback? onTap,
    bool isLoading = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
        ),
        child: Center(
          child: isLoading
              ? SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.4,
                    color: AppTheme.textPrimary,
                  ),
                )
              : Icon(icon, size: 15, color: AppTheme.textPrimary),
        ),
      ),
    );
  }
}
