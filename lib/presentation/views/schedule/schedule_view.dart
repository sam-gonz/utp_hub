import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/domain/entities/academic_entities.dart';
import 'package:utp_hub/data/utp_repository.dart';
import 'package:utp_hub/presentation/widgets/badge_pill.dart';
import 'package:utp_hub/presentation/views/schedule/widgets/campus_classroom_modal.dart';
import 'package:utp_hub/core/services/calendar_sync_service.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  late String selectedDay;

  final days = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"];

  @override
  void initState() {
    super.initState();
    selectedDay = _getTodayName();
  }

  String _getTodayName() {
    final now = DateTime.now();
    switch (now.weekday) {
      case DateTime.monday: return "Lunes";
      case DateTime.tuesday: return "Martes";
      case DateTime.wednesday: return "Miércoles";
      case DateTime.thursday: return "Jueves";
      case DateTime.friday: return "Viernes";
      case DateTime.saturday: return "Sábado";
      default: return "Lunes";
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final classesForDay = UtpRepository.allClasses.where((c) => c.day == selectedDay).toList();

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
            120, // Previene cualquier colisión con el dock inferior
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
                          "HORARIO DE CLASES",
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
                          "II Semestre 2026 • FISC",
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
                    onTap: () => CalendarSyncService.exportCalendar(context),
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
                          Icon(LucideIcons.calendarPlus, size: 12, color: AppTheme.pastelBlueText),
                          const SizedBox(width: 5),
                          Text(
                            ".ICS",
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
                ],
              ),
              const SizedBox(height: 14),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 14),

              // Selector de Días Plano Minimalista
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: days.map((day) {
                    final isSelected = day == selectedDay;
                    final isToday = day == _getTodayName();

                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => selectedDay = day);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.pastelSage : AppTheme.bgCard,
                          border: Border.all(
                            color: isSelected ? AppTheme.pastelSageText : AppTheme.borderSubtle,
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isToday) ...[
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.only(right: 4),
                                color: const Color(0xFF16A34A),
                              ),
                            ],
                            Text(
                              day.substring(0, 3).toUpperCase(),
                              style: GoogleFonts.nunito(
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                color: isSelected ? AppTheme.pastelSageText : AppTheme.textSecondary,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              // Título de la sección del día
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "SESIONES • ${selectedDay.toUpperCase()}",
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  if (selectedDay == _getTodayName())
                    const BadgePill(label: "HOY", isLive: true),
                ],
              ),
              const SizedBox(height: 10),

              // Lista de clases lineal sin cuadros pesados ni redondeados
              if (classesForDay.isEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                  ),
                  child: Center(
                    child: Text(
                      "Sin sesiones de clase programadas para este día.",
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
                    itemCount: classesForDay.length,
                    separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                    itemBuilder: (context, idx) {
                      final s = classesForDay[idx];
                      return _buildClassRow(s);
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

  Widget _buildClassRow(ClassSession s) {
    return GestureDetector(
      onTap: () => CampusClassroomModal.show(context, s.room),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Horario en bloque minimalista pastel
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              color: s.isLab ? AppTheme.pastelSage : AppTheme.pastelBlue,
              child: Text(
                s.time,
                style: GoogleFonts.nunito(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: s.isLab ? AppTheme.pastelSageText : AppTheme.pastelBlueText,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Materia y Código con control estricto de overflow
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.subject,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          s.code,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text("•", style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.room,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Etiqueta Tipo
            BadgePill(label: s.isLab ? "LAB" : "TEORÍA"),
          ],
        ),
      ),
    );
  }
}
