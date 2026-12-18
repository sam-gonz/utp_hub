import 'package:utp_hub/core/di/injection_container.dart';

import '../domain/entities/academic_entities.dart';

class UtpRepository {
  static String weekdayName(int weekday) => const [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ][weekday - 1];

  static StudentProfile get student => sl.getStudentProfileUseCase();

  static String get studentName => student.name;
  static String get studentCedula => student.cedula;
  static String get career => student.career;
  static String get faculty => student.faculty;
  static String get semester => student.semester;
  static double get currentIndex => student.currentIndex;
  static int get totalCredits => student.totalCredits;
  static double get pendingBalance => student.pendingBalance;

  static ClassSession get liveClassToday =>
      sl.getScheduleUseCase.getLiveToday();
  static List<ClassSession> get todayClasses =>
      sl.getScheduleUseCase(day: weekdayName(DateTime.now().weekday));
  static List<ClassSession> get allClasses => sl.getScheduleUseCase();
  static List<ClassSession> get fullSchedule => sl.getScheduleUseCase();

  static List<AssignmentTask> get assignments => sl.getAssignmentsUseCase();
  static List<CampusAnnouncement> get announcements =>
      sl.getAnnouncementsUseCase();
  static List<GpaPoint> get gpaHistory => sl.getGpaHistoryUseCase();
}
