import '../entities/classroom_info.dart';

abstract class CampusRepository {
  ClassroomInfo getClassroomInfo(String rawRoom);
  Map<String, ClassroomInfo> getAllClassrooms();
}
