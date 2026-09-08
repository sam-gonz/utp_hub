import '../../domain/entities/classroom_info.dart';
import '../../domain/repositories/campus_repository.dart';
import '../datasources/campus_local_data_source.dart';

class CampusRepositoryImpl implements CampusRepository {
  final CampusLocalDataSource localDataSource;

  CampusRepositoryImpl({required this.localDataSource});

  @override
  ClassroomInfo getClassroomInfo(String rawRoom) {
    return localDataSource.getClassroomInfo(rawRoom);
  }

  @override
  Map<String, ClassroomInfo> getAllClassrooms() {
    return localDataSource.getAllClassrooms();
  }
}
