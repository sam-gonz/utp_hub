import 'package:flutter/material.dart';

import '../../widgets/connection_status_card.dart';

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/presentation/controllers/task_controller.dart';
import 'package:utp_hub/data/utp_repository.dart';

import '../materials/materials_modal.dart';

class TeamsView extends StatefulWidget {
  const TeamsView({super.key});

  @override
  State<TeamsView> createState() => _TeamsViewState();
}

class _TeamsViewState extends State<TeamsView> {
  String selectedCourseFilter = "Todos";

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final allAnnouncements = UtpRepository.announcements;
    final courses = ['Todos', ...allAnnouncements.map((a) => a.course).toSet()];
    if (!courses.contains(selectedCourseFilter)) selectedCourseFilter = 'Todos';

    final filteredAnnouncements = selectedCourseFilter == "Todos"
        ? allAnnouncements
        : allAnnouncements
              .where(
                (a) => a.course.toLowerCase().contains(
                  selectedCourseFilter.toLowerCase(),
                ),
              )
              .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Stack(
          children: [
            RefreshIndicator(
              onRefresh: () async {
                HapticFeedback.mediumImpact();
                await TaskController.sync();
                if (mounted) {
                  setState(() {});
                  HapticFeedback.lightImpact();
                }
              },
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
                  110, // Espacio para terminar limpiamente antes del dock flotante
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ConnectionStatusCard(),
                    // Header Glassmórfico
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "ANUNCIOS & AVISOS",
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
                                "Canales & Materiales de Clase",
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
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                MaterialsModal.show(context);
                              },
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
                                      LucideIcons.folderDown,
                                      size: 12,
                                      color: AppTheme.textPrimary,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      "ARCHIVOS",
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
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => ExternalLauncher.openTeams(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.glassButtonBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.glassButtonBorder,
                                    width: 1.0,
                                  ),
                                ),
                                child: Icon(
                                  LucideIcons.externalLink,
                                  size: 13,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Equipos del Semestre (Canales Rápidos)
                    Text(
                      "EQUIPOS INSTITUCIONALES",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          for (final course
                              in allAnnouncements.map((a) => a.course).toSet())
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _buildTeamChip(
                                'Teams',
                                course,
                                allAnnouncements
                                    .firstWhere((a) => a.course == course)
                                    .url,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Filtros de Materias en Cápsulas Glassmórficas
                    Text(
                      "AVISOS & NOTIFICACIONES",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: courses.map((c) {
                          final isSel = selectedCourseFilter == c;
                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() => selectedCourseFilter = c);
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
                                    ? AppTheme.pastelLilac
                                    : AppTheme.glassSurface,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusPill,
                                ),
                                border: Border.all(
                                  color: isSel
                                      ? AppTheme.pastelLilacText.withValues(
                                          alpha: 0.5,
                                        )
                                      : AppTheme.glassBorderSubtle,
                                  width: 1.0,
                                ),
                                boxShadow: isSel
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.pastelLilacText
                                              .withValues(alpha: 0.18),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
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
                                      ? AppTheme.pastelLilacText
                                      : AppTheme.textMuted,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Lista de Avisos en Tarjeta Glassmórfica
                    if (filteredAnnouncements.isEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 24,
                          horizontal: 16,
                        ),
                        decoration: AppTheme.glassDecoration(radius: 20),
                        child: Center(
                          child: Text(
                            "No hay anuncios para esta asignatura.",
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
                      Container(
                        decoration: AppTheme.glassDecoration(radius: 22),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredAnnouncements.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            thickness: 1,
                            color: AppTheme.glassBorderSubtle,
                          ),
                          itemBuilder: (context, idx) {
                            final a = filteredAnnouncements[idx];
                            return _buildAnnouncementRow(a);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeamChip(String code, String name, String? url) {
    return GestureDetector(
      onTap: () => ExternalLauncher.openTeams(customUri: url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: AppTheme.glassDecoration(radius: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
              decoration: BoxDecoration(
                color: AppTheme.pastelBlue,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                code,
                style: TextStyle(
                  fontFamily: 'HubSans',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.pastelBlueText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontFamily: 'HubSans',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementRow(CampusAnnouncement a) {
    return GestureDetector(
      onTap: () => ExternalLauncher.openTeams(customUri: a.url),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pastelLilac,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      a.course,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pastelLilacText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  a.date,
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              a.author,
              style: TextStyle(
                fontFamily: 'HubSans',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              a.snippet,
              style: TextStyle(
                fontFamily: 'HubSans',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (a.attachments.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    LucideIcons.paperclip,
                    size: 12,
                    color: AppTheme.pastelBlueText,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      a.attachments.join(", "),
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pastelBlueText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
