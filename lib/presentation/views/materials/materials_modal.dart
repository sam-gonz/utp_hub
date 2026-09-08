import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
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
    final files = [
      MaterialFileItem(
        title: "Taller N°1_Individual.pdf",
        course: "Administración Financiera I (Empresa Sherman)",
        size: "348 KB",
        source: "Teams General",
        localPath: "/home/sam/Downloads/Taller N°1_Individual.pdf",
      ),
      MaterialFileItem(
        title: "Syllabus_Topicos_II_2026.pdf",
        course: "Tópicos Especiales II (IA Aplicada)",
        size: "1.2 MB",
        source: "Moodle UTP",
        localPath: "",
      ),
      MaterialFileItem(
        title: "Guía_Laboratorio_02_Checksum.pdf",
        course: "Sistemas de Información Gerencial",
        size: "820 KB",
        source: "Moodle UTP",
        localPath: "",
      ),
      MaterialFileItem(
        title: "Casos_Estudio_Proyectos.docx",
        course: "Gerencia de Proyectos Informáticos",
        size: "512 KB",
        source: "Teams Archivos",
        localPath: "",
      ),
    ];

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.72,
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle, width: 1.0)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.paddingOf(context).bottom + 14),
      child: Column(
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
                      "Materiales & Descargas",
                      style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "Acceso rápido a PDFs de Moodle y Teams",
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
                  color: AppTheme.pastelBlue,
                  border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                ),
                child: Text(
                  "${files.length} ARCHIVOS",
                  style: GoogleFonts.nunito(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.pastelBlueText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
          const SizedBox(height: 12),

          Expanded(
            child: ListView.separated(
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      border: Border.all(
                        color: AppTheme.borderSubtle,
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          color: isDownloaded ? AppTheme.pastelSage : AppTheme.pastelSand,
                          child: Icon(
                            isDownloaded ? LucideIcons.fileCheck : LucideIcons.fileText,
                            size: 16,
                            color: isDownloaded ? AppTheme.pastelSageText : AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                f.title,
                                style: GoogleFonts.nunito(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${f.course} • ${f.size}",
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDownloaded ? AppTheme.pastelSage : AppTheme.pastelBlue,
                            border: Border.all(color: AppTheme.borderSubtle, width: 1.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isDownloaded ? "Ver PDF" : "Bajar",
                                style: GoogleFonts.nunito(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDownloaded ? AppTheme.pastelSageText : AppTheme.pastelBlueText,
                                ),
                              ),
                              if (isDownloaded) ...[
                                const SizedBox(width: 4),
                                Icon(LucideIcons.eye, size: 10, color: AppTheme.pastelSageText),
                              ],
                            ],
                          ),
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
    );
  }
}
