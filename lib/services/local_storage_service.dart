import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/task_list.dart';

/// Tên các Hive Box — dùng constant để tránh typo
class HiveBoxes {
  static const String tasks = 'tasks';
  static const String taskLists = 'task_lists';
}

class LocalStorageService {
  // ─── Internal box accessors ──────────────────────────────────────────────

  Box<Task> get _taskBox => Hive.box<Task>(HiveBoxes.tasks);
  Box<TaskList> get _listBox => Hive.box<TaskList>(HiveBoxes.taskLists);

  // ─── Tasks ───────────────────────────────────────────────────────────────

  /// Load tất cả tasks (dùng khi khởi động controller)
  List<Task> loadTasks() {
    return _taskBox.values.toList();
  }

  /// Lưu một task duy nhất theo id (hiệu quả hơn saveTasks toàn bộ)
  Future<void> saveTask(Task task) async {
    await _taskBox.put(task.id, task);
  }

  /// Lưu nhiều tasks cùng lúc (dùng khi migrate data cũ)
  Future<void> saveAllTasks(List<Task> tasks) async {
    final map = {for (final t in tasks) t.id: t};
    await _taskBox.putAll(map);
  }

  /// Xóa một task theo id
  Future<void> deleteTask(String taskId) async {
    await _taskBox.delete(taskId);
  }

  /// Xóa nhiều tasks cùng lúc (vd: xóa cả list)
  Future<void> deleteTasksByIds(List<String> ids) async {
    await _taskBox.deleteAll(ids);
  }

  // ─── TaskLists ───────────────────────────────────────────────────────────

  /// Load tất cả task lists
  List<TaskList> loadTaskLists() {
    return _listBox.values.toList();
  }

  /// Lưu một task list theo id
  Future<void> saveTaskList(TaskList list) async {
    await _listBox.put(list.id, list);
  }

  /// Lưu nhiều task lists cùng lúc (dùng khi migrate data cũ)
  Future<void> saveAllTaskLists(List<TaskList> lists) async {
    final map = {for (final l in lists) l.id: l};
    await _listBox.putAll(map);
  }

  /// Xóa một task list theo id
  Future<void> deleteTaskList(String listId) async {
    await _listBox.delete(listId);
  }

  // ─── Legacy compatibility (dùng trong quá trình refactor) ────────────────

  /// Deprecated: dùng saveAllTasks() thay thế
  /// Giữ lại để TaskController cũ không bị lỗi ngay khi chưa refactor hết
  @Deprecated('Use saveTask() or saveAllTasks() instead')
  Future<void> saveTasks(List<Task> tasks) async {
    await saveAllTasks(tasks);
  }

  /// Deprecated: dùng saveAllTaskLists() thay thế
  @Deprecated('Use saveTaskList() or saveAllTaskLists() instead')
  Future<void> saveTaskLists(List<TaskList> taskLists) async {
    await saveAllTaskLists(taskLists);
  }
}