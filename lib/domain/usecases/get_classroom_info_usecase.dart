import '../entities/classroom_info.dart';
import '../repositories/campus_repository.dart';

class GetClassroomInfoUseCase {
  final CampusRepository repository;

  GetClassroomInfoUseCase(this.repository);

  ClassroomInfo call(String rawRoom) {
    return repository.getClassroomInfo(rawRoom);
  }
}
