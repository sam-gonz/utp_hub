import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/academic_entities.dart';
import '../models/assignment_model.dart';

abstract class AcademicLocalDataSource {
  StudentProfile getStudentProfile();
  List<ClassSession> getSchedule({String? day});
  ClassSession getLiveClassToday();
  List<AssignmentTask> getAssignments();
  List<CampusAnnouncement> getAnnouncements();
  List<GpaPoint> getGpaHistory();
  Future<void> saveAssignments(List<AssignmentTask> assignments);
  Future<void> saveAnnouncements(List<CampusAnnouncement> announcements);
  Future<void> loadCachedData();
}

class AcademicLocalDataSourceImpl implements AcademicLocalDataSource {
  static const String prefKeyCachedAssignments =
      "utp_cached_assignments_v2_json";
  static const String prefKeyCachedAnnouncements =
      "utp_cached_announcements_v2_json";

  List<AssignmentTask>? _cachedAssignments;
  List<CampusAnnouncement>? _cachedAnnouncements;

  @override
  Future<void> loadCachedData() async {
    _cachedAssignments = [];
    _cachedAnnouncements = [];
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final assignStrings = prefs.getStringList(prefKeyCachedAssignments);
      if (assignStrings != null) {
        _cachedAssignments = assignStrings.map<AssignmentTask>((s) {
          final map = json.decode(s) as Map<String, dynamic>;
          final task = AssignmentModel.fromJson(map);
          return task;
        }).toList();
      }

      final annStrings = prefs.getStringList(prefKeyCachedAnnouncements);
      if (annStrings != null) {
        _cachedAnnouncements = annStrings.map<CampusAnnouncement>((s) {
          final map = json.decode(s) as Map<String, dynamic>;
          return AnnouncementModel.fromJson(map);
        }).toList();
      }
    } catch (_) {}
  }

  @override
  Future<void> saveAssignments(List<AssignmentTask> assignments) async {
    _cachedAssignments = List.from(assignments);
    try {
      final prefs = await SharedPreferences.getInstance();
      final stringList = assignments.map((t) {
        final model = AssignmentModel.fromEntity(t);
        return json.encode(model.toJson());
      }).toList();
      await prefs.setStringList(prefKeyCachedAssignments, stringList);
    } catch (_) {}
  }

  @override
  Future<void> saveAnnouncements(List<CampusAnnouncement> announcements) async {
    _cachedAnnouncements = List.from(announcements);
    try {
      final prefs = await SharedPreferences.getInstance();
      final stringList = announcements.map((a) {
        final model = AnnouncementModel.fromEntity(a);
        return json.encode(model.toJson());
      }).toList();
      await prefs.setStringList(prefKeyCachedAnnouncements, stringList);
    } catch (_) {}
  }

  @override
  StudentProfile getStudentProfile() {
    return const StudentProfile(
      name: "Samuel González",
      cedula: "8-000-0000",
      career: "Licenciatura en Desarrollo de Software",
      faculty: "Facultad de Ingeniería de Sistemas Computacionales (FISC)",
      semester: "II Semestre 2026",
      currentIndex: 2.25,
      totalCredits: 142,
      pendingBalance: 0.00,
    );
  }

  @override
  ClassSession getLiveClassToday() {
    final now = DateTime.now();
    const days = [
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    final today = getSchedule(day: days[now.weekday - 1]);
    final minutes = now.hour * 60 + now.minute;
    for (final session in today) {
      final times = RegExp(r'(\d{1,2}):(\d{2})')
          .allMatches(session.time)
          .toList();
      if (times.length != 2) continue;
      final start = int.parse(times[0][1]!) * 60 + int.parse(times[0][2]!);
      final end = int.parse(times[1][1]!) * 60 + int.parse(times[1][2]!);
      if (minutes >= start && minutes < end) return session;
    }
    return const ClassSession(
      day: '',
      time: '',
      subject: 'Sin clase en curso',
      code: '',
      room: '',
    );
  }

  @override
  List<ClassSession> getSchedule({String? day}) {
    if (day != null) {
      return fullSchedule.where((c) => c.day == day).toList();
    }
    return fullSchedule;
  }

  List<ClassSession> get fullSchedule {
    return const [
      ClassSession(
        day: "Lunes",
        time: "17:50 - 19:25",
        subject: "Tópicos Especiales II (IA Aplicada)",
        code: "DSAIA-1GS241",
        room: "Aula 3-306",
        isLab: false,
      ),
      ClassSession(
        day: "Lunes",
        time: "19:30 - 21:55",
        subject: "Gerencia de Recursos Tecnológicos",
        code: "GER.REC.TECN.IN",
        room: "Aula 3-306",
        isLab: false,
      ),
      ClassSession(
        day: "Martes",
        time: "17:50 - 20:15",
        subject: "Gerencia de Proyectos Informáticos",
        code: "GERENC.PROY.INF",
        room: "Aula 3-306",
        isLab: false,
      ),
      ClassSession(
        day: "Martes",
        time: "20:20 - 21:55",
        subject: "Sistemas de Información Gerencial (Lab)",
        code: "SIST. INF. GER.(L)",
        room: "Aula 3-411 (Laboratorio)",
        isLab: true,
      ),
      ClassSession(
        day: "Miércoles",
        time: "17:50 - 19:25",
        subject: "Gerencia de Proyectos Informáticos (Lab)",
        code: "GERENC.PROY.INF(L)",
        room: "Aula 3-411 (Laboratorio)",
        isLab: true,
      ),
      ClassSession(
        day: "Miércoles",
        time: "19:30 - 21:05",
        subject: "Tópicos Especiales II (Lab)",
        code: "TÓP. ESP. II(L)",
        room: "Aula 3-411 (Laboratorio)",
        isLab: true,
      ),
      ClassSession(
        day: "Jueves",
        time: "17:50 - 20:15",
        subject: "Sistemas de Información Gerencial",
        code: "SIST. INF. GER.",
        room: "Aula 3-306",
        isLab: false,
      ),
      ClassSession(
        day: "Jueves",
        time: "20:20 - 21:55",
        subject: "Administración Financiera I",
        code: "1GS241-ADMIN",
        room: "Aula 3-306",
        isLab: false,
      ),
      ClassSession(
        day: "Viernes",
        time: "17:50 - 19:25",
        subject: "Administración Financiera I (Lab)",
        code: "ADMINISTRACION (L)",
        room: "Aula 3-306",
        isLab: true,
      ),
      ClassSession(
        day: "Viernes",
        time: "19:30 - 21:05",
        subject: "Gerencia de Recursos Tecnológicos (Lab)",
        code: "GER.REC.TECN.IN(L)",
        room: "Aula 3-306",
        isLab: true,
      ),
      ClassSession(
        day: "Sábado",
        time: "17:50 - 21:55",
        subject: "Trabajo de Graduación II",
        code: "TRAB.GRAD.II(L)",
        room: "Aula 3-306",
        isLab: true,
      ),
    ];
  }

  @override
  List<AssignmentTask> getAssignments() => _cachedAssignments ?? [];

  @override
  List<CampusAnnouncement> getAnnouncements() => _cachedAnnouncements ?? [];

  @override
  List<GpaPoint> getGpaHistory() {
    return const [
      GpaPoint(semester: "2023-I", index: 1.67, credits: 18, points: 30),
      GpaPoint(semester: "2023-II", index: 1.67, credits: 39, points: 65),
      GpaPoint(semester: "2024-V", index: 1.82, credits: 44, points: 80),
      GpaPoint(semester: "2024-I", index: 1.93, credits: 59, points: 114),
      GpaPoint(semester: "2024-II", index: 2.04, credits: 78, points: 159),
      GpaPoint(semester: "2025-V", index: 2.07, credits: 84, points: 174),
      GpaPoint(semester: "2025-I", index: 2.20, credits: 106, points: 233),
      GpaPoint(semester: "2025-II", index: 2.18, credits: 123, points: 268),
      GpaPoint(semester: "2026-V", index: 2.20, credits: 126, points: 277),
      GpaPoint(semester: "2026-I", index: 2.25, credits: 142, points: 319),
    ];
  }
}
