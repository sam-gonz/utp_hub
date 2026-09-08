import '../../domain/entities/academic_entities.dart';

abstract class AcademicLocalDataSource {
  StudentProfile getStudentProfile();
  List<ClassSession> getSchedule({String? day});
  ClassSession getLiveClassToday();
  List<AssignmentTask> getAssignments();
  List<CampusAnnouncement> getAnnouncements();
  List<GpaPoint> getGpaHistory();
}

class AcademicLocalDataSourceImpl implements AcademicLocalDataSource {
  @override
  StudentProfile getStudentProfile() {
    return const StudentProfile(
      name: "Estudiante UTP",
      cedula: "8-000-0000",
      career: "Licenciatura en Desarrollo de Software",
      faculty: "Facultad de Ingeniería de Sistemas Computacionales (FISC)",
      semester: "II Semestre 2026",
      currentIndex: 2.15,
      totalCredits: 120,
      pendingBalance: 0.00,
    );
  }

  @override
  ClassSession getLiveClassToday() {
    return const ClassSession(
      day: "Miércoles",
      time: "17:50 - 19:25",
      subject: "Gerencia de Proyectos Informáticos",
      code: "GERENC.PROY.INF(L)",
      room: "Edificio 3 • Aula 3-411 (Lab)",
      isLab: true,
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
  List<AssignmentTask> getAssignments() {
    return const [
      AssignmentTask(
        id: "TEAMS-01",
        title: "Taller Práctico #1 - Individual",
        course: "Administración Financiera I",
        deadline: "07 Sep 2026 • 23:59",
        remainingTime: "Vence en 3 días",
        isSubmitted: false,
        platform: "Teams",
        url: "https://teams.microsoft.com",
      ),
      AssignmentTask(
        id: "73235",
        title: "LABORATORIO #2 (Checksum / SHA-256)",
        course: "Sistemas de Información Gerencial",
        deadline: "08 Sep 2026 • 23:59",
        remainingTime: "Entregado con anticipación",
        isSubmitted: true,
        platform: "Moodle",
        score: "Pendiente calificar",
        url: "https://virtual.utp.ac.pa",
      ),
      AssignmentTask(
        id: "73131",
        title: "LABORATORIO #1",
        course: "Sistemas de Información Gerencial",
        deadline: "01 Sep 2026 • 23:59",
        remainingTime: "Entregado",
        isSubmitted: true,
        platform: "Moodle",
        url: "https://virtual.utp.ac.pa",
      ),
      AssignmentTask(
        id: "72384",
        title: "INVESTIGACION #1",
        course: "Sistemas de Información Gerencial",
        deadline: "27 Ago 2026 • 23:59",
        remainingTime: "Entregado",
        isSubmitted: true,
        platform: "Moodle",
        url: "https://virtual.utp.ac.pa",
      ),
    ];
  }

  @override
  List<CampusAnnouncement> getAnnouncements() {
    return const [
      CampusAnnouncement(
        id: "AN-01",
        author: "Profesor de Inteligencia Artificial",
        course: "DSAIA-1GS241 (Tópicos Especiales II)",
        date: "31 Ago 2026 • 18:00",
        snippet: "Estimados estudiantes, comparto material correspondiente a los dos primeros temas introductorios del semestre: Historia de la IA e Historia de la IA Generativa.",
        attachments: ["Tema1_Historia_IA.pdf", "Tema2_IA_Generativa.pdf"],
        url: "https://teams.microsoft.com",
      ),
      CampusAnnouncement(
        id: "AN-02",
        author: "Profesor de Finanzas",
        course: "1GS241-Administración Financiera",
        date: "27 Ago 2026 • 21:24",
        snippet: "Publicado en la carpeta de Materiales de clase el Taller Práctico #1 Individual sobre análisis financiero.",
        attachments: ["Taller N°1_Individual.pdf", "Estados Financieros y sus Componentes.pdf"],
        url: "https://teams.microsoft.com",
      ),
    ];
  }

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
