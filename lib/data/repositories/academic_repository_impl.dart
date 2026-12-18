import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/task_date_helper.dart';
import '../../domain/entities/academic_entities.dart';
import '../../domain/repositories/academic_repository.dart';
import '../datasources/academic_local_data_source.dart';
import '../datasources/academic_remote_data_source.dart';

class AcademicRepositoryImpl implements AcademicRepository {
  @override
  final Map<String, String> syncErrors = {};
  @override
  final Map<String, DateTime> platformLastSync = {};
  @override
  bool syncRetryNeeded = false;
  final AcademicLocalDataSource localDataSource;
  final AcademicRemoteDataSource remoteDataSource;

  AcademicRepositoryImpl({
    required this.localDataSource,
    AcademicRemoteDataSource? remoteDataSource,
  }) : remoteDataSource = remoteDataSource ?? AcademicRemoteDataSourceImpl();

  @override
  StudentProfile getStudentProfile() {
    return localDataSource.getStudentProfile();
  }

  @override
  List<ClassSession> getSchedule({String? day}) {
    return localDataSource.getSchedule(day: day);
  }

  @override
  ClassSession getLiveClassToday() {
    return localDataSource.getLiveClassToday();
  }

  @override
  List<AssignmentTask> getAssignments() {
    return localDataSource.getAssignments();
  }

  @override
  List<CampusAnnouncement> getAnnouncements() {
    return localDataSource.getAnnouncements();
  }

  @override
  List<GpaPoint> getGpaHistory() {
    return localDataSource.getGpaHistory();
  }

  @override
  Future<List<AssignmentTask>> syncAssignments({String? moodleToken}) async {
    syncErrors.clear();
    syncRetryNeeded = false;
    platformLastSync.clear();
    await localDataSource.loadCachedData();
    final remote = remoteDataSource;
    if (remote is AcademicRemoteDataSourceImpl) {
      final result = await remote.syncPlatforms(moodleToken: moodleToken);
      syncErrors.addAll(result.errors);
      syncRetryNeeded = result.retryablePlatforms.isNotEmpty;
      final merged = <AssignmentTask>[
        ...localDataSource.getAssignments().where(
          (task) => !result.tasks.containsKey(task.platform),
        ),
      ];
      for (final entry in result.tasks.entries) {
        merged.addAll(entry.value);
        platformLastSync[entry.key] = DateTime.now();
      }
      merged.sort(TaskDateHelper.compareTasks);
      if (result.tasks.isNotEmpty) {
        await localDataSource.saveAssignments(merged);
        final prefs = await SharedPreferences.getInstance();
        for (final entry in platformLastSync.entries) {
          await prefs.setString(
            'utp_last_sync_${entry.key}',
            entry.value.toIso8601String(),
          );
        }
      }
      return merged;
    }
    final tasks = await remote.getAssignments(moodleToken: moodleToken);
    await localDataSource.saveAssignments(tasks);
    return tasks;
  }

  @override
  Future<List<CampusAnnouncement>> syncAnnouncements({
    String? teamsToken,
  }) async {
    try {
      final announcements = await remoteDataSource.getAnnouncements(
        teamsToken: teamsToken,
      );
      await localDataSource.saveAnnouncements(announcements);
      syncErrors.remove('Avisos');
      return announcements;
    } catch (e) {
      syncErrors['Avisos'] = e.toString();
      return localDataSource.getAnnouncements();
    }
  }
}
