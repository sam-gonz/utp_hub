import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      case "A":
        return 3.0;
      case "B":
        return 2.0;
      case "C":
        return 1.0;
      case "D":
        return 0.0;
      case "F":
        return 0.0;
      default:
        return 3.0;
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
      barrierColor: Colors.black.withValues(alpha: 0.35),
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
      CourseSimulation(
        code: "8241",
        name: "Gerencia de Proyectos Informáticos",
        credits: 3,
        grade: "A",
      ),
      CourseSimulation(
        code: "8242",
        name: "Tópicos Especiales II (IA Aplicada)",
        credits: 3,
        grade: "A",
      ),
      CourseSimulation(
        code: "8243",
        name: "Administración Financiera I",
        credits: 3,
        grade: "B",
      ),
      CourseSimulation(
        code: "8244",
        name: "Sistemas de Información Gerencial",
        credits: 3,
        grade: "A",
      ),
    ];
    _loadSavedGrades();
  }

  Future<void> _loadSavedGrades() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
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

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.isDark
                ? const Color(0xEB161820)
                : const Color(0xF2FFFFFF),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppTheme.glassDockBorder, width: 0.8),
            boxShadow: AppTheme.floatingShadows,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.paddingOf(context).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: AppTheme.textMuted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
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
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          "Algoritmo Oficial UTP (Base: 142 créditos)",
                          style: TextStyle(
                            fontFamily: 'HubSans',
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pastelLilac.withValues(
                        alpha: AppTheme.isDark ? 0.4 : 0.85,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      "WHAT-IF",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pastelLilacText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                thickness: 0.8,
                color: AppTheme.glassBorderSubtle,
              ),
              const SizedBox(height: 14),

              // Tarjeta de Resultado Proyectado Glass
              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassDecoration(
                  radius: 18,
                  color: AppTheme.glassSurface,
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
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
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
                                style: TextStyle(
                                  fontFamily: 'HubSans',
                                  fontSize: 30,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                " / 3.00",
                                style: TextStyle(
                                  fontFamily: 'HubSans',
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: AppTheme.glassDecoration(
                        radius: 12,
                        color: AppTheme.neutralPill,
                        borderColor: AppTheme.neutralPillBorder,
                      ),
                      child: Text(
                        "${isPositive ? '+' : ''}${diff.toStringAsFixed(2)} pts",
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Divider(
                height: 1,
                thickness: 0.8,
                color: AppTheme.glassBorderSubtle,
              ),
              const SizedBox(height: 14),

              Text(
                "AJUSTA LAS CALIFICACIONES DEL SEMESTRE:",
                style: TextStyle(
                  fontFamily: 'HubSans',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              ...simulatedCourses.map((course) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: AppTheme.glassDecoration(
                    radius: 16,
                    color: AppTheme.glassSurface,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.name,
                              style: TextStyle(
                                fontFamily: 'HubSans',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              "${course.credits} Créditos • Código ${course.code}",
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
                      // Selector A, B, C squircle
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
                              margin: const EdgeInsets.only(left: 5),
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSel
                                    ? (AppTheme.isDark
                                          ? Colors.white
                                          : const Color(0xFF18181B))
                                    : AppTheme.bgSurface.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: isSel
                                      ? (AppTheme.isDark
                                            ? Colors.white
                                            : const Color(0xFF18181B))
                                      : AppTheme.glassBorderSubtle,
                                  width: isSel ? 1.2 : 0.8,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  grade,
                                  style: TextStyle(
                                    fontFamily: 'HubSans',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: isSel
                                        ? (AppTheme.isDark
                                              ? const Color(0xFF09090B)
                                              : Colors.white)
                                        : AppTheme.textSecondary,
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
        ),
      ),
    );
  }
}
