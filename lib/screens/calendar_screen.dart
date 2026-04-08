import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/task_controller.dart';
import '../controllers/task_list_controller.dart';
import '../models/task.dart';
import '../widgets/app_colors.dart';
import '../widgets/calendar/calendar_card.dart';
import '../widgets/calendar/calendar_day_label.dart';
import '../widgets/calendar/calendar_empty_day.dart';
import '../widgets/common/custom_appbar.dart';
import '../widgets/common/task_card.dart';
import '../widgets/task/task_form_dialog.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedMonth = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _openEditDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (_) => TaskFormDialog(
        taskListController: context.read<TaskListController>(),
        task: task,
        onSubmit: (title, date, listId, {note}) {
          context.read<TaskController>().updateTask(task, title, date, note: note, listId: listId);
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.black)),
        content: Text('Bạn có chắc muốn xóa "${task.title}" không?',
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy', style: TextStyle(color: AppColors.grey))),
          TextButton(
            onPressed: () {
              context.read<TaskController>().deleteTask(task);
              Navigator.pop(ctx);
            },
            child: const Text('Xóa',
                style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: const Text(
          'Lịch',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          GestureDetector(
            onTap: () => setState(() {
              _focusedMonth = DateTime.now();
              _selectedDay = DateTime.now();
            }),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Hôm nay',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
            ),
          ),
        ],
      ),
      body: Consumer<TaskController>(
        builder: (_, ctrl, __) {
          final selectedTasks = ctrl.tasks
              .where((t) => _isSameDay(t.date, _selectedDay))
              .toList()
            ..sort((a, b) => a.date.compareTo(b.date));

          final taskDays = <int>{};
          for (final t in ctrl.tasks) {
            if (t.date.year == _focusedMonth.year &&
                t.date.month == _focusedMonth.month) {
              taskDays.add(t.date.day);
            }
          }

          return Column(
            children: [
              const SizedBox(height: 16),

              CalendarCard(
                focusedMonth: _focusedMonth,
                selectedDay: _selectedDay,
                taskDays: taskDays,
                onPrevMonth: () => setState(() {
                  _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                }),
                onNextMonth: () => setState(() {
                  _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                }),
                onDaySelected: (day) => setState(() => _selectedDay = day),
              ),

              const SizedBox(height: 16),

              CalendarDayLabel(
                selectedDay: _selectedDay,
                taskCount: selectedTasks.length,
              ),

              const SizedBox(height: 10),

              Expanded(
                child: selectedTasks.isEmpty
                    ? const CalendarEmptyDay()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: selectedTasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, i) {
                          final task = selectedTasks[i];
                          final isOverdue =
                              !task.isDone && task.date.isBefore(DateTime.now());
                          return TaskCard(
                            task: task,
                            isOverdue: isOverdue,
                            onEdit: () => _openEditDialog(context, task),
                            onDelete: () => _confirmDelete(context, task),
                            onToggleDone: () => ctrl.toggleDone(task),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
