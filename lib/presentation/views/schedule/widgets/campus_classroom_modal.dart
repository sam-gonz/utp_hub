import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (_) => CampusClassroomModal(roomName: roomName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = CampusRepository.getInfo(roomName);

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
            MediaQuery.paddingOf(context).bottom + 20,
          ),
          child: SingleChildScrollView(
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
                            info.code,
                            style: TextStyle(
                              fontFamily: 'HubSans',
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            "${info.building} • ${info.floor}",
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
                    BadgePill(
                      label: info.type.contains("Lab")
                          ? "LABORATORIO"
                          : "TEORÍA",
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

                // Descripción
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.glassDecoration(
                    radius: 16,
                    color: AppTheme.glassSurface,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        LucideIcons.info,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          info.description,
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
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
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.glassDecoration(
                    radius: 16,
                    color: AppTheme.glassSurface,
                  ),
                  child: Text(
                    info.directions,
                    style: TextStyle(
                      fontFamily: 'HubSans',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Puntos de referencia
                Text(
                  "PUNTOS DE REFERENCIA",
                  style: TextStyle(
                    fontFamily: 'HubSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.glassDecoration(
                    radius: 16,
                    color: AppTheme.glassSurface,
                  ),
                  child: Column(
                    children: info.landmarks
                        .map(
                          (landmark) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Icon(
                                  LucideIcons.mapPin,
                                  size: 14,
                                  color: AppTheme.pastelSageText,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    landmark,
                                    style: TextStyle(
                                      fontFamily: 'HubSans',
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
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Botón cerrar plano
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: AppTheme.glassDecoration(
                        radius: AppTheme.radiusButton,
                        color: AppTheme.glassButtonBg,
                        borderColor: AppTheme.glassButtonBorder,
                      ),
                      child: Center(
                        child: Text(
                          "Cerrar",
                          style: TextStyle(
                            fontFamily: 'HubSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}
