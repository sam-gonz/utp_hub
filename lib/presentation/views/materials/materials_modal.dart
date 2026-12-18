import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:utp_hub/core/theme/app_theme.dart';
import 'package:utp_hub/core/utils/external_launcher.dart';

import 'pdf_viewer_screen.dart';

class MaterialFileItem {
  final String title;
  final String course;
  final String size;
  final String source;
  final String localPath;

  MaterialFileItem({
    required this.title,
    required this.course,
    required this.size,
    required this.source,
    required this.localPath,
  });
}

class MaterialsModal extends StatelessWidget {
  const MaterialsModal({super.key});

  static void show(BuildContext context) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const MaterialsModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final files = <MaterialFileItem>[];

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          height: MediaQuery.sizeOf(context).height * 0.72,
          decoration: BoxDecoration(
            color: AppTheme.glassDockBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: AppTheme.glassBorder, width: 1.2),
            ),
            boxShadow: AppTheme.floatingShadows,
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.paddingOf(context).bottom + 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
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
                          "Materiales & Descargas",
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
                          "Acceso rápido a PDFs de Moodle y Teams",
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
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pastelBlue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.pastelBlueText.withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      "${files.length} ARCHIVOS",
                      style: TextStyle(
                        fontFamily: 'HubSans',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.pastelBlueText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                thickness: 1,
                color: AppTheme.glassBorderSubtle,
              ),
              const SizedBox(height: 12),

              Expanded(
                child: files.isEmpty
                    ? const Center(
                        child: Text(
                          'Abre Moodle o Teams para consultar los materiales publicados. No hay archivos descargados en este dispositivo.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        itemCount: files.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, idx) {
                          final f = files[idx];
                          final isDownloaded = f.localPath.isNotEmpty;

                          return GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              if (isDownloaded) {
                                PdfViewerScreen.open(
                                  context,
                                  title: f.title,
                                  course: f.course,
                                  filePath: f.localPath,
                                );
                              } else {
                                if (f.source.contains("Teams")) {
                                  ExternalLauncher.openTeams();
                                } else {
                                  ExternalLauncher.openMoodle();
                                }
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: AppTheme.glassDecoration(radius: 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isDownloaded
                                          ? AppTheme.pastelSage
                                          : AppTheme.pastelSand,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      isDownloaded
                                          ? LucideIcons.fileCheck
                                          : LucideIcons.fileText,
                                      size: 18,
                                      color: isDownloaded
                                          ? AppTheme.pastelSageText
                                          : AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          f.title,
                                          style: TextStyle(
                                            fontFamily: 'HubSans',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.textPrimary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "${f.course} • ${f.size} • ${f.source}",
                                          style: TextStyle(
                                            fontFamily: 'HubSans',
                                            fontSize: 11,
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
                                  Icon(
                                    isDownloaded
                                        ? LucideIcons.eye
                                        : LucideIcons.cloudDownload,
                                    size: 16,
                                    color: isDownloaded
                                        ? AppTheme.pastelSageText
                                        : AppTheme.textMuted,
                                  ),
                                ],
                              ),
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
}
