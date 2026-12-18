import 'package:flutter/material.dart';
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
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                topInset > 0 ? topInset + 12 : 20,
                16,
                110, // Previene desborde inferior con la barra de navegación
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Datos académicos locales. El índice, saldo y créditos no se consultan en SIU.',
                    ),
                  ),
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
                              "KARDEX & FINANZAS",
                              style: TextStyle(
                                fontFamily: 'HubSans',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                                color: AppTheme.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Secretaría General & Matrícula SIU",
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => FinalExamCalculatorModal.show(context),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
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
                                    LucideIcons.target,
                                    size: 12,
                                    color: AppTheme.textPrimary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "METAS",
                                    style: TextStyle(
                                      fontFamily: 'HubSans',
                                      fontSize: 10.5,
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
                            onTap: () => GpaSimulatorModal.show(context),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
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
                                    LucideIcons.calculator,
                                    size: 12,
                                    color: AppTheme.textPrimary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "SIMULAR",
                                    style: TextStyle(
                                      fontFamily: 'HubSans',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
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

                  // Tabla Glassmórfica de Métricas
                  Container(
                    decoration: AppTheme.glassDecoration(radius: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildMetricTile(
                            label: "ÍNDICE ACTUAL",
                            value: UtpRepository.currentIndex.toStringAsFixed(
                              2,
                            ),
                            sublabel: "/ 3.00 (+0.05)",
                            color: AppTheme.pastelSageText,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 56,
                          color: AppTheme.glassBorderSubtle,
                        ),
                        Expanded(
                          child: _buildMetricTile(
                            label: "CRÉDITOS",
                            value: "${UtpRepository.totalCredits}",
                            sublabel: "de 160 aprobados",
                            color: AppTheme.pastelBlueText,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 56,
                          color: AppTheme.glassBorderSubtle,
                        ),
                        Expanded(
                          child: _buildMetricTile(
                            label: "SALDO SIU",
                            value:
                                "B/. ${UtpRepository.pendingBalance.toStringAsFixed(2)}",
                            sublabel: "Pendiente pago",
                            color: AppTheme.pastelPeachText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Carrera y Facultad
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "${UtpRepository.career} • ${UtpRepository.faculty}",
                          style: TextStyle(
                            fontFamily: 'HubSans',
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
                  const SizedBox(height: 18),

                  // Gráfica de Línea en Tarjeta Glassmórfica
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "EVOLUCIÓN DEL ÍNDICE ACADÉMICO",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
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
                    decoration: AppTheme.glassDecoration(radius: 22),
                    child: SizedBox(
                      height: 130,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 0.2,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: AppTheme.glassBorderSubtle,
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 0.3,
                                getTitlesWidget: (val, meta) => Text(
                                  val.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontFamily: 'HubSans',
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
                                      style: TextStyle(
                                        fontFamily: 'HubSans',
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
                              barWidth: 2.5,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: index == spots.length - 1
                                        ? 4.5
                                        : 2.5,
                                    color: AppTheme.pastelSageText,
                                    strokeWidth: 1.5,
                                    strokeColor: AppTheme.bgCard,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppTheme.pastelSage.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Historial Semestral en Tarjeta Glassmórfica
                  Text(
                    "HISTORIAL POR SEMESTRE",
                    style: TextStyle(
                      fontFamily: 'HubSans',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Container(
                    decoration: AppTheme.glassDecoration(radius: 22),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: history.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTheme.glassBorderSubtle,
                      ),
                      itemBuilder: (context, idx) {
                        final g = history.reversed.toList()[idx];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3.5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.pastelBlue,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  g.semester,
                                  style: TextStyle(
                                    fontFamily: 'HubSans',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.pastelBlueText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "${g.credits} Créditos • ${g.points} Puntos",
                                  style: TextStyle(
                                    fontFamily: 'HubSans',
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
                                style: TextStyle(
                                  fontFamily: 'HubSans',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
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
          ],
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
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'HubSans',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sublabel,
            style: TextStyle(
              fontFamily: 'HubSans',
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
