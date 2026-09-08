import '../../domain/entities/academic_entities.dart';
import '../../domain/repositories/academic_repository.dart';
import '../datasources/academic_local_data_source.dart';

class AcademicRepositoryImpl implements AcademicRepository {
  final AcademicLocalDataSource localDataSource;

  AcademicRepositoryImpl({required this.localDataSource});

  @override
  StudentProfile getStudentProfile() {
    return localDataSource.getStudentProfile();
  }

  @override
  List<ClassSession> getSchedule({String? day}) {
    return localDataSource.getSchedule(day: day);
  }

  @override
  ClassSession getLiveClassToday() {
    return localDataSource.getLiveClassToday();
  }

  @override
  List<AssignmentTask> getAssignments() {
    return localDataSource.getAssignments();
  }

  @override
  List<CampusAnnouncement> getAnnouncements() {
    return localDataSource.getAnnouncements();
  }

  @override
  List<GpaPoint> getGpaHistory() {
    return localDataSource.getGpaHistory();
  }
}
