import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/task_controller.dart';
import '../controllers/task_list_controller.dart';
import '../models/task.dart';
import '../widgets/app_colors.dart';
import '../widgets/common/confirm_delete_dialog.dart';
import '../widgets/common/custom_appbar.dart';
import '../widgets/common/task_card.dart';
import '../widgets/lists/list_custom_range_sheet.dart';
import '../widgets/lists/list_filter_bar.dart';
import '../widgets/lists/list_menu_sheet.dart';
import '../widgets/lists/list_section_header.dart';
import '../widgets/lists/list_sort_sheet.dart';
import '../widgets/lists/list_tab_bar.dart';
import '../widgets/task/add_task_list_sheet.dart';
import '../widgets/task/task_form_dialog.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});
  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  String? _selectedListId;
  ListTimeFilter _timeFilter = ListTimeFilter.today;
  ListSortType _sortType = ListSortType.byTime;
  DateTime? _customStart;
  DateTime? _customEnd;

  bool _taskMatchesFilter(Task task) {
    final d = task.date;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_timeFilter) {
      case ListTimeFilter.today:
        return d.year == today.year && d.month == today.month && d.day == today.day;
      case ListTimeFilter.next7:
        final end = today.add(const Duration(days: 7));
        return !d.isBefore(today) && !d.isAfter(end);
      case ListTimeFilter.prev7:
        final start = today.subtract(const Duration(days: 7));
        return !d.isBefore(start) && d.isBefore(today);
      case ListTimeFilter.custom:
        if (_customStart == null || _customEnd == null) return true;
        final s = DateTime(_customStart!.year, _customStart!.month, _customStart!.day);
        final e = DateTime(_customEnd!.year, _customEnd!.month, _customEnd!.day, 23, 59, 59);
        return !d.isBefore(s) && !d.isAfter(e);
    }
  }

  List<Task> _sortTasks(List<Task> tasks) {
    final list = [...tasks];
    switch (_sortType) {
      case ListSortType.byTime:
        list.sort((a, b) => a.date.compareTo(b.date));
      case ListSortType.byPriority:
        list.sort((a, b) => (a.priority ?? 99).compareTo(b.priority ?? 99));
      case ListSortType.byStatus:
        list.sort((a, b) {
          if (a.isDone == b.isDone) return a.date.compareTo(b.date);
          return a.isDone ? 1 : -1;
        });
    }
    return list;
  }

  String _filterLabel() {
    switch (_timeFilter) {
      case ListTimeFilter.today: return 'Hôm nay';
      case ListTimeFilter.next7: return '7 ngày tới';
      case ListTimeFilter.prev7: return '7 ngày qua';
      case ListTimeFilter.custom:
        if (_customStart != null && _customEnd != null) {
          return '${_customStart!.day}/${_customStart!.month} – ${_customEnd!.day}/${_customEnd!.month}';
        }
        return 'Tùy chỉnh';
    }
  }

  String _sortLabel() {
    switch (_sortType) {
      case ListSortType.byTime: return 'Thời gian';
      case ListSortType.byPriority: return 'Ưu tiên';
      case ListSortType.byStatus: return 'Trạng thái';
    }
  }

  void _openEditDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (_) => TaskFormDialog(
        taskListController: context.read<TaskListController>(),
        task: task,
        onSubmit: (title, date, listId, {note}) =>
            context.read<TaskController>().updateTask(task, title, date, note: note, listId: listId),
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ListSortSheet(
        current: _sortType,
        onSelect: (s) => setState(() => _sortType = s),
      ),
    );
  }

  void _showCustomDateSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ListCustomRangeSheet(
        initialStart: _customStart,
        initialEnd: _customEnd,
        onConfirm: (start, end) => setState(() {
          _customStart = start;
          _customEnd = end;
          _timeFilter = ListTimeFilter.custom;
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listCtrl = Provider.of<TaskListController>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: const Text(
          'Danh sách',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          GestureDetector(
            onTap: () => AddTaskListSheet.show(context, listCtrl),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.add, color: Colors.white, size: 15),
            ),
          ),
        ],
      ),
      body: Consumer2<TaskListController, TaskController>(
        builder: (_, listCtrl, taskCtrl, __) {
          final lists = listCtrl.taskLists;

          if (_selectedListId == null && lists.isNotEmpty) {
            _selectedListId = lists.first.id;
          }

          final selectedList = lists.isEmpty
              ? null
              : lists.firstWhere((l) => l.id == _selectedListId,
                  orElse: () => lists.first);

          final allInList = selectedList == null
              ? <Task>[]
              : taskCtrl.tasks.where((t) => t.listId == selectedList.id).toList();

          final filtered = allInList.where(_taskMatchesFilter).toList();
          final sorted = _sortTasks(filtered);

          final now = DateTime.now();
          final overdue = sorted.where((t) => !t.isDone && t.date.isBefore(now)).toList();
          final normal = sorted.where((t) => t.isDone || !t.date.isBefore(now)).toList();

          return Column(
            children: [
              // List tab header
              Container(
                color: AppColors.white,
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTabBar(
                      lists: lists,
                      selectedListId: _selectedListId,
                      onSelect: (id) => setState(() => _selectedListId = id),
                      onLongPress: (ctx, list) =>
                          ListMenuSheet.show(ctx, list, listCtrl),
                    ),
                    const SizedBox(height: 10),
                    Container(height: 0.5, color: AppColors.greyBorder),
                  ],
                ),
              ),

              // Filter bar
              ListFilterBar(
                timeFilter: _timeFilter,
                sortType: _sortType,
                filterLabel: _filterLabel(),
                sortLabel: _sortLabel(),
                onCustomTap: _showCustomDateSheet,
                onSortTap: _showSortSheet,
                onTimeFilterChanged: (f) => setState(() => _timeFilter = f),
              ),

              Expanded(
                child: lists.isEmpty
                    ? _buildEmptyLists()
                    : filtered.isEmpty
                        ? _buildEmptyTasks()
                        : _buildTaskList(context, taskCtrl, overdue, normal),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, TaskController controller,
      List<Task> overdue, List<Task> normal) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
      children: [
        if (overdue.isNotEmpty) ...[
          ListSectionHeader(
              label: 'Quá hạn', count: overdue.length, color: AppColors.danger),
          const SizedBox(height: 6),
          ...overdue.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TaskCard(
                  task: task, isOverdue: true,
                  onEdit: () => _openEditDialog(context, task),
                  onDelete: () => ConfirmDeleteDialog.show(context,
                      title: 'Xác nhận xóa',
                      message: 'Bạn có chắc muốn xóa "${task.title}" không?',
                      onConfirm: () => controller.deleteTask(task)),
                  onToggleDone: () => controller.toggleDone(task),
                ),
              )),
          if (normal.isNotEmpty) const SizedBox(height: 10),
        ],
        if (normal.isNotEmpty) ...[
          ListSectionHeader(
              label: _filterLabel(), count: normal.length, color: AppColors.primary),
          const SizedBox(height: 6),
          ...normal.map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: TaskCard(
                  task: task,
                  isOverdue: !task.isDone && task.date.isBefore(DateTime.now()),
                  onEdit: () => _openEditDialog(context, task),
                  onDelete: () => ConfirmDeleteDialog.show(context,
                      title: 'Xác nhận xóa',
                      message: 'Bạn có chắc muốn xóa "${task.title}" không?',
                      onConfirm: () => controller.deleteTask(task)),
                  onToggleDone: () => controller.toggleDone(task),
                ),
              )),
        ],
      ],
    );
  }

  Widget _buildEmptyLists() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(
                color: AppColors.primarySurface, shape: BoxShape.circle),
            child: const Icon(Icons.list_alt_rounded,
                color: AppColors.primary, size: 36),
          ),
          const SizedBox(height: 16),
          const Text('Chưa có danh sách nào',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 6),
          const Text('Nhấn "+ Thêm" để tạo danh sách đầu tiên',
              style: TextStyle(fontSize: 13, color: AppColors.grey)),
        ]),
      );

  Widget _buildEmptyTasks() => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.event_available_rounded,
              size: 44, color: AppColors.greyBorder),
          const SizedBox(height: 12),
          const Text('Không có công việc',
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.black)),
          const SizedBox(height: 6),
          Text('Không có task trong khoảng "${_filterLabel()}"',
              style: const TextStyle(fontSize: 13, color: AppColors.grey),
              textAlign: TextAlign.center),
        ]),
      );
}
