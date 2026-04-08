import 'package:flutter/material.dart';
import 'package:task_calendar/controllers/task_controller.dart';
import 'package:task_calendar/models/task.dart';
import 'package:task_calendar/models/task_list.dart';
import 'package:task_calendar/services/local_storage_service.dart';

class TaskListController extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  TaskController taskController;

  TaskListController(this.taskController) {
    initTaskLists();
  }

  List<TaskList> taskLists = [];

  /// Load dữ liệu từ Hive (sync vì box đã mở sẵn)
  Future<void> initTaskLists() async {
    taskLists = _storage.loadTaskLists();

    if (taskLists.isEmpty) {
      taskLists.addAll([
        TaskList(id: 'personal', title: 'Cá nhân', date: DateTime.now(), colorValue: Colors.blue.toARGB32()),
        TaskList(id: 'work', title: 'Công việc', date: DateTime.now(), colorValue: Colors.orange.toARGB32()),
        TaskList(id: 'study', title: 'Học tập', date: DateTime.now(), colorValue: Colors.green.toARGB32()),
      ]);
      await _storage.saveAllTaskLists(taskLists);
    }
    notifyListeners();
  }

  /// Thêm list — chỉ ghi 1 record
  Future<void> addTaskList(TaskList list) async {
    taskLists.add(list);
    await _storage.saveTaskList(list);   // ✅ chỉ ghi 1 record
    notifyListeners();
  }

  /// Xóa list — chỉ xóa 1 record
  Future<void> deleteTaskList(String id) async {
    taskLists.removeWhere((l) => l.id == id);
    await _storage.deleteTaskList(id);   // ✅ chỉ xóa 1 record
    notifyListeners();
  }

  /// Sửa list — chỉ ghi 1 record
  Future<void> updateTaskList(TaskList updated) async {
    final index = taskLists.indexWhere((l) => l.id == updated.id);
    if (index != -1) {
      taskLists[index] = updated;
      await _storage.saveTaskList(updated);  // ✅ chỉ ghi 1 record
      notifyListeners();
    }
  }

  /// Lấy list theo id
  TaskList? getById(String id) {
    try {
      return taskLists.firstWhere((l) => l.id == id);
    } catch (_) {
      return null;
    }
  }

  int taskCountByList(String listId) =>
      taskController.tasks.where((t) => t.listId == listId).length;

  List<Task> tasksByList(String listId) =>
      taskController.tasks.where((t) => t.listId == listId).toList();

  int pendingCountByList(String listId) =>
      taskController.tasks.where((t) => t.listId == listId && !t.isDone).length;
}