import '../entities/academic_entities.dart';
import '../repositories/academic_repository.dart';

class GetStudentProfileUseCase {
  final AcademicRepository repository;

  GetStudentProfileUseCase(this.repository);

  StudentProfile call() {
    return repository.getStudentProfile();
  }
}
