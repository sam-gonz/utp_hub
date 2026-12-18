import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:utp_hub/core/theme/app_theme.dart';

class FinalExamCalculatorModal extends StatefulWidget {
  const FinalExamCalculatorModal({super.key});

  static void show(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FinalExamCalculatorModal(),
    );
  }

  @override
  State<FinalExamCalculatorModal> createState() =>
      _FinalExamCalculatorModalState();
}

class _FinalExamCalculatorModalState extends State<FinalExamCalculatorModal> {
  final courses = [
    "Gerencia de Proyectos Informáticos",
    "Tópicos Especiales II (IA Aplicada)",
    "Administración Financiera I",
    "Sistemas de Información Gerencial",
  ];

  late String selectedCourse;
  double parciales = 88;
  double labs = 92;
  double proyecto = 85;

  @override
  void initState() {
    super.initState();
    selectedCourse = courses[0];
  }

  double get preExamScore =>
      (parciales * 0.35) + (labs * 0.25) + (proyecto * 0.15);

  double neededFor(double target) {
    final diff = target - preExamScore;
    if (diff <= 0) return 0;
    return (diff / 0.25).clamp(0, 150);
  }

  @override
  Widget build(BuildContext context) {
    final pre = preExamScore;
    final needA = neededFor(91);
    final needB = neededFor(81);
    final needC = neededFor(71);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(
          top: BorderSide(color: AppTheme.borderSubtle, width: 1.0),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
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
                        "Calculadora Semestral",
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
                        "Ponderación Oficial UTP (Semestral: 25%)",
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
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.pastelSage,
                    border: Border.all(
                      color: AppTheme.borderSubtle,
                      width: 1.0,
                    ),
                  ),
                  child: Text(
                    "PONDERADA",
                    style: TextStyle(
                      fontFamily: 'HubSans',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.pastelSageText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 14),

            // Selector de Materia
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: courses.map((c) {
                  final isSel = selectedCourse == c;
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => selectedCourse = c);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSel ? AppTheme.pastelSage : AppTheme.bgSurface,
                        border: Border.all(
                          color: isSel
                              ? AppTheme.pastelSageText
                              : AppTheme.borderSubtle,
                          width: 1.0,
                        ),
                      ),
                      child: Text(
                        c.split(' ').first,
                        style: TextStyle(
                          fontFamily: 'HubSans',
                          fontSize: 11,
                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                          color: isSel
                              ? AppTheme.pastelSageText
                              : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Tarjeta de Meta para "A"
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: needA <= 100
                    ? AppTheme.pastelSage.withValues(alpha: 0.35)
                    : AppTheme.pastelPeach.withValues(alpha: 0.35),
                border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "PARA OBTENER 'A' (91+):",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: needA <= 100
                                ? AppTheme.pastelSageText
                                : AppTheme.pastelPeachText,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          needA == 0
                              ? "¡Asegurada! (0/100)"
                              : needA <= 100
                              ? "Necesitas ${needA.toStringAsFixed(1)} / 100"
                              : "Inalcanzable (${needA.toStringAsFixed(1)})",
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
                          "Puntaje acumulado previo al examen: ${pre.toStringAsFixed(1)} / 75.0",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 11.5,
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      needA <= 100 ? "Meta 'A'" : "Meta 'B'",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Resumen de Metas B y C
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.pastelBlue.withValues(alpha: 0.35),
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "PARA 'B' (81+)",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.pastelBlueText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          needB == 0
                              ? "Asegurada (0)"
                              : "${needB.toStringAsFixed(1)} / 100",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.pastelSand.withValues(alpha: 0.35),
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "PARA 'C' (71+)",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          needC == 0
                              ? "Asegurada (0)"
                              : "${needC.toStringAsFixed(1)} / 100",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 16),

            // Controles de Parciales, Labs y Proyecto
            _buildGradeSlider(
              "Parciales (35%)",
              parciales,
              (val) => setState(() => parciales = val),
            ),
            _buildGradeSlider(
              "Labs & Tareas (25%)",
              labs,
              (val) => setState(() => labs = val),
            ),
            _buildGradeSlider(
              "Proyecto Final (15%)",
              proyecto,
              (val) => setState(() => proyecto = val),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeSlider(
    String title,
    double value,
    Function(double) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'HubSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: AppTheme.pastelSand,
                child: Text(
                  "${value.toInt()} / 100",
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.textPrimary,
              inactiveTrackColor: AppTheme.pastelSand,
              thumbColor: AppTheme.textPrimary,
              trackHeight: 2.0,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            ),
            child: Slider(
              value: value,
              min: 50,
              max: 100,
              divisions: 50,
              onChanged: (v) {
                onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}
