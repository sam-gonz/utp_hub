import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';
import 'package:utp_hub/data/utp_repository.dart';
import '../materials/materials_modal.dart';

class TeamsView extends StatefulWidget {
  const TeamsView({super.key});

  @override
  State<TeamsView> createState() => _TeamsViewState();
}

class _TeamsViewState extends State<TeamsView> {
  String selectedCourseFilter = "Todos";

  final courses = [
    "Todos",
    "Gerencia",
    "IA Aplicada",
    "Admin Financiera",
    "SIG",
  ];

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final allAnnouncements = UtpRepository.announcements;

    final filteredAnnouncements = selectedCourseFilter == "Todos"
        ? allAnnouncements
        : allAnnouncements.where((a) => a.course.toLowerCase().contains(selectedCourseFilter.toLowerCase())).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            16,
            topInset > 0 ? topInset + 12 : 20,
            16,
            120, // Previene desborde inferior
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Minimalista
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "MICROSOFT TEAMS",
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
                          "Canales & Materiales de Clase",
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          MaterialsModal.show(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.pastelBlue,
                            border: Border.all(
                              color: AppTheme.isDark ? const Color(0xFF233B57) : const Color(0xFFCADDEE),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.folderDown, size: 12, color: AppTheme.pastelBlueText),
                              const SizedBox(width: 5),
                              Text(
                                "ARCHIVOS",
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.pastelBlueText,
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
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.bgSurface,
                            border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                          ),
                          child: Icon(LucideIcons.externalLink, size: 13, color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 14),

              // Equipos del Semestre (Canales Rápidos)
              Text(
                "EQUIPOS INSTITUCIONALES",
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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
                    _buildTeamChip("8241", "Gerencia de Proyectos", null),
                    const SizedBox(width: 8),
                    _buildTeamChip("8242", "IA Aplicada", UtpRepository.announcements[0].url),
                    const SizedBox(width: 8),
                    _buildTeamChip("8243", "Admin Financiera I", UtpRepository.announcements[1].url),
                    const SizedBox(width: 8),
                    _buildTeamChip("8244", "Sistemas de Información", null),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 14),

              // Filtros de Materias
              Text(
                "AVISOS & NOTIFICACIONES",
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isSel ? AppTheme.pastelLilac : AppTheme.bgCard,
                          border: Border.all(
                            color: isSel ? AppTheme.pastelLilacText : AppTheme.borderSubtle,
                            width: 1.0,
                          ),
                        ),
                        child: Text(
                          c,
                          style: GoogleFonts.nunito(
                            fontSize: 11.5,
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? AppTheme.pastelLilacText : AppTheme.textMuted,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Lista de Avisos Lineal
              if (filteredAnnouncements.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                  ),
                  child: Center(
                    child: Text(
                      "No hay anuncios para esta asignatura.",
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
                    itemCount: filteredAnnouncements.length,
                    separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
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
    );
  }

  Widget _buildTeamChip(String code, String name, String? url) {
    return GestureDetector(
      onTap: () => ExternalLauncher.openTeams(customUri: url),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              color: AppTheme.pastelBlue,
              child: Text(
                code,
                style: GoogleFonts.nunito(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.pastelBlueText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: GoogleFonts.nunito(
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
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppTheme.pastelLilac,
                    child: Text(
                      a.course,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.pastelLilacText,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  a.date,
                  style: GoogleFonts.nunito(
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
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              a.snippet,
              style: GoogleFonts.nunito(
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
                  Icon(LucideIcons.paperclip, size: 12, color: AppTheme.pastelBlueText),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      a.attachments.join(", "),
                      style: GoogleFonts.nunito(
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
