import '../entities/academic_entities.dart';
import '../repositories/academic_repository.dart';

class GetScheduleUseCase {
  final AcademicRepository repository;

  GetScheduleUseCase(this.repository);

  List<ClassSession> call({String? day}) {
    return repository.getSchedule(day: day);
  }

  ClassSession getLiveToday() {
    return repository.getLiveClassToday();
  }
}
