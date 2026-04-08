import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../models/task_list.dart';
import 'local_storage_service.dart';

/// Chạy migration một lần duy nhất từ SharedPreferences → Hive
/// Gọi trong main() TRƯỚC khi khởi tạo controllers
class MigrationService {
  static const String _migratedFlag = 'hive_migrated_v1';

  /// Key cũ của SharedPreferences (phải khớp với LocalStorageService cũ)
  static const String _oldTasksKey = 'tasks_data';
  static const String _oldListsKey = 'list_task_data';

  final LocalStorageService _storage = LocalStorageService();

  /// Trả về true nếu migration được thực thi, false nếu đã migrate rồi
  Future<bool> runIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();

    // Đã migrate rồi → bỏ qua
    if (prefs.getBool(_migratedFlag) == true) return false;

    await _migrate(prefs);

    // Đánh dấu đã migrate để không chạy lại
    await prefs.setBool(_migratedFlag, true);
    return true;
  }

  Future<void> _migrate(SharedPreferences prefs) async {
    await _migrateTasks(prefs);
    await _migrateTaskLists(prefs);
  }

  Future<void> _migrateTasks(SharedPreferences prefs) async {
    final raw = prefs.getString(_oldTasksKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final List<dynamic> decoded = jsonDecode(raw);
      final tasks = decoded
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();

      if (tasks.isNotEmpty) {
        await _storage.saveAllTasks(tasks);
        // Xóa data cũ để tiết kiệm bộ nhớ
        await prefs.remove(_oldTasksKey);
      }
    } catch (e) {
      // Không throw — migration lỗi không được crash app
      // Data cũ vẫn còn trong SharedPreferences, sẽ bắt đầu với list trống
      print('[MigrationService] Lỗi migrate tasks: $e');
    }
  }

  Future<void> _migrateTaskLists(SharedPreferences prefs) async {
    final raw = prefs.getString(_oldListsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final List<dynamic> decoded = jsonDecode(raw);
      final lists = decoded
          .map((e) => TaskList.fromJson(e as Map<String, dynamic>))
          .toList();

      if (lists.isNotEmpty) {
        await _storage.saveAllTaskLists(lists);
        await prefs.remove(_oldListsKey);
      }
    } catch (e) {
      print('[MigrationService] Lỗi migrate task lists: $e');
    }
  }
}