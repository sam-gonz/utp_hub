import '../entities/academic_entities.dart';
import '../repositories/academic_repository.dart';

class GetAnnouncementsUseCase {
  final AcademicRepository repository;

  GetAnnouncementsUseCase(this.repository);

  List<CampusAnnouncement> call() {
    return repository.getAnnouncements();
  }
}
