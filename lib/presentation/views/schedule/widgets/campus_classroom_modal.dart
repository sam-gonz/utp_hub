import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/data/campus_data.dart';
import 'package:utp_hub/presentation/widgets/badge_pill.dart';

class CampusClassroomModal extends StatelessWidget {
  final String roomName;

  const CampusClassroomModal({super.key, required this.roomName});

  static void show(BuildContext context, String roomName) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CampusClassroomModal(roomName: roomName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = CampusRepository.getInfo(roomName);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle, width: 1.0)),
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.paddingOf(context).bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        info.code,
                        style: GoogleFonts.nunito(
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "${info.building} • ${info.floor}",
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
                BadgePill(label: info.type.contains("Lab") ? "LABORATORIO" : "TEORÍA"),
              ],
            ),
            const SizedBox(height: 14),

            Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
            const SizedBox(height: 14),

            // Descripción
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.pastelBlue,
                border: Border.all(
                  color: AppTheme.isDark ? const Color(0xFF233B57) : const Color(0xFFD3E3F5),
                  width: 1.0,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(LucideIcons.info, size: 14, color: AppTheme.pastelBlueText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      info.description,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.pastelBlueText,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Cómo llegar
            Text(
              "CÓMO LLEGAR",
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppTheme.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              info.directions,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // Puntos de referencia
            Text(
              "PUNTOS DE REFERENCIA",
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: AppTheme.textSecondary,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            ...info.landmarks.map((landmark) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(LucideIcons.mapPin, size: 12, color: AppTheme.pastelSageText),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      landmark,
                      style: GoogleFonts.nunito(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 18),

            // Botón cerrar plano
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.bgSurface,
                    border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                  ),
                  child: Center(
                    child: Text(
                      "Cerrar",
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
