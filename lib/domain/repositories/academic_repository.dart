import '../entities/academic_entities.dart';

abstract class AcademicRepository {
  Map<String, String> get syncErrors;
  Map<String, DateTime> get platformLastSync;
  bool get syncRetryNeeded;
  StudentProfile getStudentProfile();
  List<ClassSession> getSchedule({String? day});
  ClassSession getLiveClassToday();
  List<AssignmentTask> getAssignments();
  List<CampusAnnouncement> getAnnouncements();
  List<GpaPoint> getGpaHistory();
  Future<List<AssignmentTask>> syncAssignments({String? moodleToken});
  Future<List<CampusAnnouncement>> syncAnnouncements({String? teamsToken});
}
