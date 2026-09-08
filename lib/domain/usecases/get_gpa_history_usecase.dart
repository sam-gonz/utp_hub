import '../entities/academic_entities.dart';
import '../repositories/academic_repository.dart';

class GetGpaHistoryUseCase {
  final AcademicRepository repository;

  GetGpaHistoryUseCase(this.repository);

  List<GpaPoint> call() {
    return repository.getGpaHistory();
  }
}
