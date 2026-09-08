import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';

class ExternalLauncher {
  /// Abre Microsoft Teams en la app de Android.
  /// Si se le pasa un deep link específico lo abre, o abre la app directamente.
  static Future<bool> openTeams({String? customUri}) async {
    HapticFeedback.mediumImpact();
    
    if (customUri != null && customUri.isNotEmpty) {
      try {
        final uri = Uri.parse(customUri);
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return true;
      } catch (_) {}
    }

    // Abre directamente la aplicación de Teams en Android sin forzar canal
    try {
      final appScheme = Uri.parse("msteams://");
      final launched = await launchUrl(
        appScheme,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return true;
    } catch (_) {}

    // Fallback a web
    final webUrl = Uri.parse("https://teams.microsoft.com/");
    return await launchUrl(webUrl, mode: LaunchMode.externalApplication);
  }

  /// Abre Moodle UTP directamente asegurando la ruta institucional /moodle/
  static Future<bool> openMoodle({String? targetUrl}) async {
    HapticFeedback.lightImpact();
    String finalUrl = targetUrl ?? "https://virtual.utp.ac.pa/moodle/my/";
    
    // Si la URL carece de /moodle, se le inserta para evitar el error 404
    if (!finalUrl.contains("virtual.utp.ac.pa/moodle")) {
      finalUrl = finalUrl.replaceFirst(
        "virtual.utp.ac.pa/",
        "virtual.utp.ac.pa/moodle/",
      );
    }
    
    final url = Uri.parse(finalUrl);
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  /// Abre Portal de Matrícula SIU UTP
  static Future<bool> openMatricula() async {
    HapticFeedback.lightImpact();
    final url = Uri.parse("https://matricula.utp.ac.pa/");
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  /// Maneja el clic en una tarea (abre Teams o Moodle según corresponda)
  static Future<void> openTask(AssignmentTask task) async {
    if (task.platform.toUpperCase().contains("TEAM")) {
      await openTeams(customUri: task.url);
    } else {
      await openMoodle(targetUrl: task.url);
    }
  }

  /// Maneja el clic en un aviso docente de Teams
  static Future<void> openAnnouncement(CampusAnnouncement announcement) async {
    await openTeams(customUri: announcement.url);
  }
}
