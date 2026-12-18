import '../../widgets/appearance_sheet.dart';

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/presentation/controllers/theme_controller.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/data/utp_repository.dart';
import 'package:utp_hub/presentation/views/academic/widgets/gpa_simulator.dart';
import 'package:utp_hub/presentation/views/academic/widgets/final_exam_calculator_modal.dart';
import 'package:utp_hub/presentation/views/schedule/widgets/campus_classroom_modal.dart';
import 'package:utp_hub/presentation/views/spen/spen_canvas_modal.dart';

class SearchResultItem {
  final String title;
  final String subtitle;
  final String tag;
  final IconData icon;
  final Color? iconBg;
  final VoidCallback onTap;

  SearchResultItem({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.icon,
    this.iconBg,
    required this.onTap,
  });
}

class SpotlightSearchModal extends StatefulWidget {
  final Function(int)? onNavigateToTab;

  const SpotlightSearchModal({super.key, this.onNavigateToTab});

  static void show(BuildContext context, {Function(int)? onNavigateToTab}) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SpotlightSearchModal(onNavigateToTab: onNavigateToTab),
    );
  }

  @override
  State<SpotlightSearchModal> createState() => _SpotlightSearchModalState();
}

class _SpotlightSearchModalState extends State<SpotlightSearchModal> {
  final TextEditingController _controller = TextEditingController();
  String _query = "";

  List<SearchResultItem> _getSuggestedShortcuts() {
    return [
      SearchResultItem(
        title: "Próxima Clase: Gerencia de Proyectos",
        subtitle: "Aula 3-411 (Laboratorio) • 17:50 - 19:25",
        tag: "EN CAMPUS",
        icon: LucideIcons.mapPin,
        iconBg: AppTheme.pastelSage,
        onTap: () {
          Navigator.pop(context);
          CampusClassroomModal.show(context, "Aula 3-411 (Laboratorio)");
        },
      ),
      SearchResultItem(
        title: "Taller #1 Individual - Empresa Sherman S.A.",
        subtitle: "Administración Financiera I • Entrega activa",
        tag: "URGENTE",
        icon: LucideIcons.alertCircle,
        iconBg: AppTheme.pastelPeach,
        onTap: () {
          Navigator.pop(context);
          widget.onNavigateToTab?.call(2);
        },
      ),
      SearchResultItem(
        title: "Calculadora de Metas Semestrales",
        subtitle: "Ponderación oficial UTP: Parciales, Labs y Semestral",
        tag: "ACADÉMICO",
        icon: LucideIcons.target,
        iconBg: AppTheme.pastelSage,
        onTap: () {
          Navigator.pop(context);
          FinalExamCalculatorModal.show(context);
        },
      ),
      SearchResultItem(
        title: "Simulador What-If de Índice (GPA)",
        subtitle: "Proyecta tu índice acumulado oficial UTP",
        tag: "SIMULADOR",
        icon: LucideIcons.calculator,
        iconBg: AppTheme.pastelLilac,
        onTap: () {
          Navigator.pop(context);
          GpaSimulatorModal.show(context);
        },
      ),
      SearchResultItem(
        title: "Lienzo de Apuntes S-Pen",
        subtitle: "Cuaderno digital táctil para clases y diagramas",
        tag: "S-PEN",
        icon: LucideIcons.penTool,
        iconBg: AppTheme.pastelSand,
        onTap: () {
          Navigator.pop(context);
          SpenCanvasModal.show(context, title: "Notas Rápidas: Campus FISC");
        },
      ),
      SearchResultItem(
        title: "Apariencia: automático, claro u oscuro",
        subtitle: "Elige un tema o sigue el de tu dispositivo",
        tag: "SISTEMA",
        icon: ThemeController.isDarkMode.value
            ? LucideIcons.sun
            : LucideIcons.moon,
        iconBg: AppTheme.pastelButter,
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.pop(context);
          AppearanceSheet.show(context);
        },
      ),
    ];
  }

  List<SearchResultItem> _getAllItems() {
    final list = <SearchResultItem>[];

    // Clases
    for (final s in UtpRepository.allClasses) {
      list.add(
        SearchResultItem(
          title: s.subject,
          subtitle: "${s.day} ${s.time} • ${s.room}",
          tag: "AULA",
          icon: LucideIcons.mapPin,
          iconBg: AppTheme.pastelSage,
          onTap: () {
            Navigator.pop(context);
            CampusClassroomModal.show(context, s.room);
          },
        ),
      );
    }

    // Tareas Moodle / Teams
    for (final t in TaskController.currentAssignments) {
      list.add(
        SearchResultItem(
          title: t.title,
          subtitle: "${t.course} • ${t.deadline}",
          tag: t.platform.toUpperCase(),
          icon: t.platform.toLowerCase().contains("team")
              ? LucideIcons.externalLink
              : LucideIcons.fileCheck,
          iconBg: AppTheme.pastelPeach,
          onTap: () {
            Navigator.pop(context);
            ExternalLauncher.openTask(t);
          },
        ),
      );
    }

    // Anuncios
    for (final a in UtpRepository.announcements) {
      list.add(
        SearchResultItem(
          title: a.snippet,
          subtitle: "${a.author} • ${a.course}",
          tag: "TEAMS",
          icon: LucideIcons.messageSquare,
          iconBg: AppTheme.pastelBlue,
          onTap: () {
            Navigator.pop(context);
            ExternalLauncher.openAnnouncement(a);
          },
        ),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final allItems = _getAllItems();
    final results = _query.isEmpty
        ? _getSuggestedShortcuts()
        : allItems.where((item) {
            final q = _query.toLowerCase();
            return item.title.toLowerCase().contains(q) ||
                item.subtitle.toLowerCase().contains(q) ||
                item.tag.toLowerCase().contains(q);
          }).toList();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: AppTheme.glassDockBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppTheme.glassBorder, width: 1.2),
            ),
            boxShadow: AppTheme.floatingShadows,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.paddingOf(context).bottom + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Campo de Búsqueda Glass
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.glassSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.glassBorder, width: 1.1),
                ),
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.search,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: false,
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 13.5,
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText:
                              "Buscar materias, aulas, tareas o anuncios...",
                          hintStyle: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 12.5,
                            color: AppTheme.textMuted,
                          ),
                          isDense: true,
                          border: InputBorder.none,
                        ),
                        onChanged: (val) => setState(() => _query = val.trim()),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _controller.clear();
                          setState(() => _query = "");
                        },
                        child: Icon(
                          LucideIcons.x,
                          size: 16,
                          color: AppTheme.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Divider(
                height: 1,
                thickness: 1,
                color: AppTheme.glassBorderSubtle,
              ),
              const SizedBox(height: 12),

              Text(
                _query.isEmpty
                    ? "ACCESOS RÁPIDOS SUGERIDOS"
                    : "RESULTADOS (${results.length})",
                style: TextStyle(
                  fontFamily: 'HubSans',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: results.isEmpty
                    ? Center(
                        child: Text(
                          "No se encontraron resultados para '$_query'",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            color: AppTheme.textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: results.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final item = results[idx];
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              item.onTap();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: AppTheme.glassDecoration(radius: 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: item.iconBg ?? AppTheme.pastelSand,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      size: 16,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: TextStyle(
                                            fontFamily: 'HubSans',
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitle,
                                          style: TextStyle(
                                            fontFamily: 'HubSans',
                                            fontSize: 10.5,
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
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.pastelSand,
                                      border: Border.all(
                                        color: AppTheme.borderSubtle,
                                        width: 1.0,
                                      ),
                                    ),
                                    child: Text(
                                      item.tag,
                                      style: TextStyle(
                                        fontFamily: 'HubSans',
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
