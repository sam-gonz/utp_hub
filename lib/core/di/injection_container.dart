import '../../data/datasources/academic_local_data_source.dart';
import '../../data/datasources/academic_remote_data_source.dart';
import '../../data/datasources/campus_local_data_source.dart';
import '../../data/datasources/task_local_data_source.dart';
import '../../data/repositories/academic_repository_impl.dart';
import '../../data/repositories/campus_repository_impl.dart';
import '../../domain/repositories/academic_repository.dart';
import '../../domain/repositories/campus_repository.dart';
import '../../domain/usecases/get_announcements_usecase.dart';
import '../../domain/usecases/get_assignments_usecase.dart';
import '../../domain/usecases/get_classroom_info_usecase.dart';
import '../../domain/usecases/get_gpa_history_usecase.dart';
import '../../domain/usecases/get_schedule_usecase.dart';
import '../../domain/usecases/get_student_profile_usecase.dart';

class ServiceLocator {
  ServiceLocator._();
  static final ServiceLocator instance = ServiceLocator._();

  bool _initialized = false;

  late final AcademicLocalDataSource _academicLocalDataSource;
  late final AcademicRemoteDataSource _academicRemoteDataSource;
  late final CampusLocalDataSource _campusLocalDataSource;
  late final TaskLocalDataSource _taskLocalDataSource;

  late final AcademicRepository _academicRepository;
  late final CampusRepository _campusRepository;

  late final GetStudentProfileUseCase _getStudentProfileUseCase;
  late final GetScheduleUseCase _getScheduleUseCase;
  late final GetAssignmentsUseCase _getAssignmentsUseCase;
  late final GetAnnouncementsUseCase _getAnnouncementsUseCase;
  late final GetGpaHistoryUseCase _getGpaHistoryUseCase;
  late final GetClassroomInfoUseCase _getClassroomInfoUseCase;

  void _ensureInit() {
    if (_initialized) return;
    _academicLocalDataSource = AcademicLocalDataSourceImpl();
    _academicRemoteDataSource = AcademicRemoteDataSourceImpl();
    _campusLocalDataSource = CampusLocalDataSourceImpl();
    _taskLocalDataSource = TaskLocalDataSourceImpl();

    _academicRepository = AcademicRepositoryImpl(
      localDataSource: _academicLocalDataSource,
      remoteDataSource: _academicRemoteDataSource,
    );
    _campusRepository = CampusRepositoryImpl(localDataSource: _campusLocalDataSource);

    _getStudentProfileUseCase = GetStudentProfileUseCase(_academicRepository);
    _getScheduleUseCase = GetScheduleUseCase(_academicRepository);
    _getAssignmentsUseCase = GetAssignmentsUseCase(_academicRepository);
    _getAnnouncementsUseCase = GetAnnouncementsUseCase(_academicRepository);
    _getGpaHistoryUseCase = GetGpaHistoryUseCase(_academicRepository);
    _getClassroomInfoUseCase = GetClassroomInfoUseCase(_campusRepository);

    _initialized = true;
  }

  void init() => _ensureInit();

  // Data Sources
  AcademicLocalDataSource get academicLocalDataSource { _ensureInit(); return _academicLocalDataSource; }
  AcademicRemoteDataSource get academicRemoteDataSource { _ensureInit(); return _academicRemoteDataSource; }
  CampusLocalDataSource get campusLocalDataSource { _ensureInit(); return _campusLocalDataSource; }
  TaskLocalDataSource get taskLocalDataSource { _ensureInit(); return _taskLocalDataSource; }

  // Repositories
  AcademicRepository get academicRepository { _ensureInit(); return _academicRepository; }
  CampusRepository get campusRepository { _ensureInit(); return _campusRepository; }

  // Use Cases
  GetStudentProfileUseCase get getStudentProfileUseCase { _ensureInit(); return _getStudentProfileUseCase; }
  GetScheduleUseCase get getScheduleUseCase { _ensureInit(); return _getScheduleUseCase; }
  GetAssignmentsUseCase get getAssignmentsUseCase { _ensureInit(); return _getAssignmentsUseCase; }
  GetAnnouncementsUseCase get getAnnouncementsUseCase { _ensureInit(); return _getAnnouncementsUseCase; }
  GetGpaHistoryUseCase get getGpaHistoryUseCase { _ensureInit(); return _getGpaHistoryUseCase; }
  GetClassroomInfoUseCase get getClassroomInfoUseCase { _ensureInit(); return _getClassroomInfoUseCase; }
}

final sl = ServiceLocator.instance;
