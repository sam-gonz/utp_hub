import 'package:shared_preferences/shared_preferences.dart';

abstract class TaskLocalDataSource {
  Future<List<String>> getCompletedTaskIds();
  Future<void> saveCompletedTaskIds(List<String> ids);
  Future<bool> hasKnownTasksKey();
  Future<void> saveKnownTaskIds(List<String> ids);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  static const String prefKeyDoneTasks = "moodle_locally_done_tasks";
  static const String prefKeyKnownTasks = "utp_known_task_ids";

  @override
  Future<List<String>> getCompletedTaskIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(prefKeyDoneTasks) ?? [];
  }

  @override
  Future<void> saveCompletedTaskIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(prefKeyDoneTasks, ids);
  }

  @override
  Future<bool> hasKnownTasksKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(prefKeyKnownTasks);
  }

  @override
  Future<void> saveKnownTaskIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(prefKeyKnownTasks, ids);
  }
}
