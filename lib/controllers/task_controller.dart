import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

class TaskController extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();
  final NotificationService _notif = NotificationService();

  /// Cache in-memory — sync từ Hive khi khởi động, cập nhật per-record sau đó
  final List<Task> _tasks = [];
  bool isLoading = true;

  // ─── Getters ─────────────────────────────────────────────────────────────

  List<Task> get tasks => _tasks;
  List<Task> get visibleTasks => _tasks.where((t) => !t.isHidden).toList();
  List<Task> get hiddenTasks => _tasks.where((t) => t.isHidden).toList();
  List<Task> get doneTasks => _tasks.where((t) => t.isDone).toList();

  List<Task> tasksByList(String listId) =>
      _tasks.where((t) => t.listId == listId).toList();

  List<Task> visibleTasksByList(String listId) =>
      _tasks.where((t) => t.listId == listId && !t.isHidden).toList();

  List<Task> doneTasksByList(String listId) =>
      _tasks.where((t) => t.listId == listId && t.isDone).toList();

  int taskCountByList(String listId) =>
      _tasks.where((t) => t.listId == listId).length;

  int pendingCountByList(String listId) =>
      _tasks.where((t) => t.listId == listId && !t.isDone).length;

  List<Task> get pastTasks {
    final now = DateTime.now();
    return _tasks.where((t) =>
        t.date.year < now.year ||
        (t.date.year == now.year && t.date.month < now.month) ||
        (t.date.year == now.year &&
            t.date.month == now.month &&
            t.date.day < now.day)).toList();
  }

  List<Task> get futureTasks {
    final now = DateTime.now();
    return _tasks.where((t) =>
        t.date.year > now.year ||
        (t.date.year == now.year && t.date.month > now.month) ||
        (t.date.year == now.year &&
            t.date.month == now.month &&
            t.date.day > now.day)).toList();
  }

  List<Task> get todayTasks {
    final now = DateTime.now();
    return _tasks.where((t) =>
        t.date.year == now.year &&
        t.date.month == now.month &&
        t.date.day == now.day).toList();
  }

  // ─── Init ─────────────────────────────────────────────────────────────────

  TaskController() {
    _loadFromStorage();
  }

  Future<void> _loadFromStorage() async {
    // loadTasks() giờ là sync vì Hive Box đã mở sẵn trong main()
    final saved = _storage.loadTasks();
    _tasks.addAll(saved);
    isLoading = false;
    notifyListeners();
    await _notif.scheduleSmartNotifications(_tasks, forceReschedule: true);
  }

  Future<void> _refreshSmartNotifications() async {
    await _notif.scheduleSmartNotifications(_tasks);
  }

  // ─── CRUD — mỗi thao tác chỉ ghi 1 record thay vì toàn bộ list ──────────

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    notifyListeners();
    await Future.wait([
      _storage.saveTask(task),             // ✅ chỉ ghi 1 record
      _notif.scheduleTaskNotification(task),
    ]);
    await _refreshSmartNotifications();
  }

  Future<void> deleteTask(Task task) async {
    _tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
    await Future.wait([
      _storage.deleteTask(task.id),        // ✅ chỉ xóa 1 record
      _notif.cancelTaskNotification(task),
    ]);
    await _refreshSmartNotifications();
  }

  Future<void> deleteTasksByList(String listId) async {
    final toDelete = _tasks.where((t) => t.listId == listId).toList();
    _tasks.removeWhere((t) => t.listId == listId);
    notifyListeners();
    await _storage.deleteTasksByIds(toDelete.map((t) => t.id).toList()); // ✅ batch delete
    await Future.wait(toDelete.map((t) => _notif.cancelTaskNotification(t)));
    await _refreshSmartNotifications();
  }

  Future<void> updateTask(Task task, String newTitle, DateTime newDate,
      {String? note, String? listId}) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index].title = newTitle;
    _tasks[index].date = newDate;
    _tasks[index].note = note;
    if (listId != null) _tasks[index].listId = listId;
    notifyListeners();
    await _storage.saveTask(_tasks[index]);  // ✅ chỉ ghi 1 record
    await _notif.cancelTaskNotification(task);
    await _notif.scheduleTaskNotification(_tasks[index]);
    await _refreshSmartNotifications();
  }

  Future<void> toggleHidden(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index].isHidden = !_tasks[index].isHidden;
    notifyListeners();
    await _storage.saveTask(_tasks[index]);  // ✅ chỉ ghi 1 record
  }

  Future<void> toggleDone(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index].isDone = !_tasks[index].isDone;
    notifyListeners();
    await _storage.saveTask(_tasks[index]);  // ✅ chỉ ghi 1 record
    if (_tasks[index].isDone) {
      await _notif.cancelTaskNotification(task);
    } else {
      await _notif.scheduleTaskNotification(_tasks[index]);
    }
    await _refreshSmartNotifications();
  }

  Future<void> setPriority(Task task, int? priority) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index == -1) return;
    _tasks[index].priority = priority;
    notifyListeners();
    await _storage.saveTask(_tasks[index]);  // ✅ chỉ ghi 1 record
  }
}