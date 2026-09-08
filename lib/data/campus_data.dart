import 'package:utp_hub/core/di/injection_container.dart';
import '../domain/entities/classroom_info.dart';

export '../domain/entities/classroom_info.dart';

class CampusRepository {
  static Map<String, ClassroomInfo> get classrooms => sl.campusRepository.getAllClassrooms();
  static ClassroomInfo getInfo(String rawRoom) => sl.getClassroomInfoUseCase(rawRoom);
}
