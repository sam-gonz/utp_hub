import '../entities/academic_entities.dart';

abstract class AcademicRepository {
  StudentProfile getStudentProfile();
  List<ClassSession> getSchedule({String? day});
  ClassSession getLiveClassToday();
  List<AssignmentTask> getAssignments();
  List<CampusAnnouncement> getAnnouncements();
  List<GpaPoint> getGpaHistory();
}
