import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/data/utp_repository.dart';
import 'package:utp_hub/presentation/widgets/badge_pill.dart';
import 'package:utp_hub/presentation/views/academic/widgets/gpa_simulator.dart';
import 'package:utp_hub/presentation/views/academic/widgets/final_exam_calculator_modal.dart';

class AcademicView extends StatelessWidget {
  const AcademicView({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final history = UtpRepository.gpaHistory;
    final spots = history.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.index);
    }).toList();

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
            120, // Previene desborde inferior con la barra de navegación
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
                          "KARDEX & FINANZAS",
                          style: GoogleFonts.nunito(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Secretaría General & Matrícula SIU",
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
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => FinalExamCalculatorModal.show(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.pastelSage,
                            border: Border.all(
                              color: AppTheme.isDark ? const Color(0xFF284830) : const Color(0xFFCDDBC7),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.target, size: 12, color: AppTheme.pastelSageText),
                              const SizedBox(width: 4),
                              Text(
                                "METAS",
                                style: GoogleFonts.nunito(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.pastelSageText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => GpaSimulatorModal.show(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.pastelLilac,
                            border: Border.all(
                              color: AppTheme.isDark ? const Color(0xFF3F2B57) : const Color(0xFFDED0EB),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.calculator, size: 12, color: AppTheme.pastelLilacText),
                              const SizedBox(width: 4),
                              Text(
                                "SIMULAR",
                                style: GoogleFonts.nunito(
                                  fontSize: 10.5,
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
                ],
              ),
              const SizedBox(height: 14),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 14),

              // Tabla Minimalista de Métricas (3 Columnas con divisiones de 1px)
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        label: "ÍNDICE ACTUAL",
                        value: UtpRepository.currentIndex.toStringAsFixed(2),
                        sublabel: "/ 3.00 (+0.05)",
                        color: AppTheme.pastelSageText,
                      ),
                    ),
                    Container(width: 1, height: 56, color: AppTheme.borderSubtle),
                    Expanded(
                      child: _buildMetricTile(
                        label: "CRÉDITOS",
                        value: "${UtpRepository.totalCredits}",
                        sublabel: "de 160 aprobados",
                        color: AppTheme.pastelBlueText,
                      ),
                    ),
                    Container(width: 1, height: 56, color: AppTheme.borderSubtle),
                    Expanded(
                      child: _buildMetricTile(
                        label: "SALDO SIU",
                        value: "B/. ${UtpRepository.pendingBalance.toStringAsFixed(2)}",
                        sublabel: "Pendiente pago",
                        color: AppTheme.pastelPeachText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Carrera y Facultad en una línea limpia
              Row(
                children: [
                  Expanded(
                    child: Text(
                      "${UtpRepository.career} • ${UtpRepository.faculty}",
                      style: GoogleFonts.nunito(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 16),

              // Gráfica de Línea en Contenedor Minimalista Plano
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "EVOLUCIÓN DEL ÍNDICE ACADÉMICO",
                      style: GoogleFonts.nunito(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textSecondary,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const BadgePill(label: "HISTÓRICO"),
                ],
              ),
              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: SizedBox(
                  height: 130,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 0.2,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppTheme.borderSubtle,
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 0.3,
                            getTitlesWidget: (val, meta) => Text(
                              val.toStringAsFixed(1),
                              style: GoogleFonts.nunito(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 20,
                            interval: 2,
                            getTitlesWidget: (val, meta) {
                              final idx = val.toInt();
                              if (idx >= 0 && idx < history.length) {
                                return Text(
                                  history[idx].semester,
                                  style: GoogleFonts.nunito(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textMuted,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minY: 1.5,
                      maxY: 2.35,
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: AppTheme.pastelSageText,
                          barWidth: 2.0,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: index == spots.length - 1 ? 4 : 2,
                                color: AppTheme.pastelSageText,
                                strokeWidth: 1,
                                strokeColor: AppTheme.bgCard,
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: AppTheme.pastelSage.withValues(alpha: 0.25),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // División 1px
              Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
              const SizedBox(height: 16),

              // Historial Semestral Lineal
              Text(
                "HISTORIAL POR SEMESTRE",
                style: GoogleFonts.nunito(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  color: AppTheme.bgCard,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: history.length,
                  separatorBuilder: (_, _) => Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
                  itemBuilder: (context, idx) {
                    final g = history.reversed.toList()[idx];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            color: AppTheme.pastelBlue,
                            child: Text(
                              g.semester,
                              style: GoogleFonts.nunito(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.pastelBlueText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "${g.credits} Créditos • ${g.points} Puntos",
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            g.index.toStringAsFixed(2),
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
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

  Widget _buildMetricTile({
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
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sublabel,
            style: GoogleFonts.nunito(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
