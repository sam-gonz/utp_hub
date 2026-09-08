import '../entities/academic_entities.dart';
import '../repositories/academic_repository.dart';

class GetAssignmentsUseCase {
  final AcademicRepository repository;

  GetAssignmentsUseCase(this.repository);

  List<AssignmentTask> call() {
    return repository.getAssignments();
  }
}
