import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class CourseSimulation {
  final String code;
  final String name;
  final int credits;
  String grade;

  CourseSimulation({
    required this.code,
    required this.name,
    required this.credits,
    this.grade = "A",
  });

  double get gradePoint {
    switch (grade) {
      case "A": return 3.0;
      case "B": return 2.0;
      case "C": return 1.0;
      case "D": return 0.0;
      case "F": return 0.0;
      default: return 3.0;
    }
  }
}

class GpaSimulatorModal extends StatefulWidget {
  const GpaSimulatorModal({super.key});

  static void show(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GpaSimulatorModal(),
    );
  }

  @override
  State<GpaSimulatorModal> createState() => _GpaSimulatorModalState();
}

class _GpaSimulatorModalState extends State<GpaSimulatorModal> {
  final int currentCredits = 142;
  final int currentPoints = 319;
  final double currentGpa = 2.25;

  late List<CourseSimulation> simulatedCourses;

  @override
  void initState() {
    super.initState();
    simulatedCourses = [
      CourseSimulation(code: "8241", name: "Gerencia de Proyectos Informáticos", credits: 3, grade: "A"),
      CourseSimulation(code: "8242", name: "Tópicos Especiales II (IA Aplicada)", credits: 3, grade: "A"),
      CourseSimulation(code: "8243", name: "Administración Financiera I", credits: 3, grade: "B"),
      CourseSimulation(code: "8244", name: "Sistemas de Información Gerencial", credits: 3, grade: "A"),
    ];
    _loadSavedGrades();
  }

  Future<void> _loadSavedGrades() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        for (final c in simulatedCourses) {
          final saved = prefs.getString("gpa_sim_${c.code}");
          if (saved != null) {
            c.grade = saved;
          }
        }
      });
    } catch (_) {}
  }

  Future<void> _saveGrade(String code, String grade) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("gpa_sim_$code", grade);
    } catch (_) {}
  }

  double get projectedGpa {
    int additionalCredits = 0;
    double additionalPoints = 0;
    for (final c in simulatedCourses) {
      additionalCredits += c.credits;
      additionalPoints += (c.credits * c.gradePoint);
    }
    final totalCreds = currentCredits + additionalCredits;
    if (totalCreds == 0) return currentGpa;
    return (currentPoints + additionalPoints) / totalCreds;
  }

  @override
  Widget build(BuildContext context) {
    final projected = projectedGpa;
    final diff = projected - currentGpa;
    final isPositive = diff >= 0;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle, width: 1.0)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(context).bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 32,
              height: 2,
              color: AppTheme.borderSubtle,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Simulador de Índice",
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "Algoritmo Oficial UTP (Base: 142 créditos)",
                      style: GoogleFonts.nunito(
                        fontSize: 11.5,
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
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.pastelLilac,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: Text(
                  "WHAT-IF",
                  style: GoogleFonts.nunito(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.pastelLilacText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
          const SizedBox(height: 14),

          // Tarjeta de Resultado Proyectado Minimalista Pastel
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isPositive ? AppTheme.pastelSage.withValues(alpha: 0.35) : AppTheme.pastelPeach.withValues(alpha: 0.35),
              border: Border.all(
                color: AppTheme.borderSubtle,
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ÍNDICE PROYECTADO",
                        style: GoogleFonts.nunito(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isPositive ? AppTheme.pastelSageText : AppTheme.pastelPeachText,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            projected.toStringAsFixed(2),
                            style: GoogleFonts.nunito(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            " / 3.00",
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                  ),
                  child: Text(
                    "${isPositive ? '+' : ''}${diff.toStringAsFixed(2)} pts",
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isPositive ? AppTheme.pastelSageText : AppTheme.pastelPeachText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
          const SizedBox(height: 14),

          Text(
            "AJUSTA LAS CALIFICACIONES DEL SEMESTRE:",
            style: GoogleFonts.nunito(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textSecondary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),

          ...simulatedCourses.map((course) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.name,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          "${course.credits} Créditos • Código ${course.code}",
                          style: GoogleFonts.nunito(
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
                  // Selector A, B, C plano
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: ["A", "B", "C"].map((grade) {
                      final isSel = course.grade == grade;
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => course.grade = grade);
                          _saveGrade(course.code, grade);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(left: 4),
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: isSel ? AppTheme.pastelSage : AppTheme.bgSurface,
                            border: Border.all(
                              color: isSel ? AppTheme.pastelSageText : AppTheme.borderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              grade,
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: isSel ? AppTheme.pastelSageText : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
