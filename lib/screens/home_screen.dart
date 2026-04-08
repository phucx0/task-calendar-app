import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:task_calendar/controllers/task_list_controller.dart';
import 'package:task_calendar/enums/task_filter_type.dart';
import 'package:task_calendar/widgets/common/confirm_delete_dialog.dart';
import 'package:task_calendar/widgets/common/custom_appbar.dart';
import 'package:task_calendar/widgets/home/home_appbar.dart';
import 'package:task_calendar/widgets/home/home_filter_chips.dart';
import 'package:task_calendar/widgets/home/home_progress_card.dart';
import '../controllers/task_controller.dart';
import '../models/task.dart';
import '../widgets/app_colors.dart';
import '../widgets/common/task_card.dart';
import '../widgets/task/task_form_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  TaskFilterType currentFilter = TaskFilterType.all;
  String? selectedListId;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _openEditDialog(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (_) => TaskFormDialog(
        taskListController: context.read<TaskListController>(),
        task: task,
        onSubmit: (title, date, listId, {note}) {
          context
              .read<TaskController>()
              .updateTask(task, title, date, note: note, listId: listId);
        },
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: const HomeAppbar()
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Consumer<TaskController>(
          builder: (_, controller, __) {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            List<Task> selectedTasks = [];
            switch (currentFilter) {
              case TaskFilterType.today:
                selectedTasks = controller.todayTasks;
                break;
              case TaskFilterType.future:
                selectedTasks = controller.futureTasks;
                break;
              case TaskFilterType.past:
                selectedTasks = controller.pastTasks;
                break;
              case TaskFilterType.all:
                selectedTasks = controller.tasks;
                break;
              case TaskFilterType.list:
                selectedTasks = controller.tasks
                    .where((t) => t.listId == selectedListId)
                    .toList();
                break;
            }

            final now = DateTime.now();
            final todayTasks = controller.todayTasks;
            final doneTodayCount = todayTasks.where((t) => t.isDone).length;
            final totalTodayCount = todayTasks.length;
            final overdueCount = selectedTasks
                .where((t) => !t.isDone && t.date.isBefore(now))
                .length;
            final remainingCount =
                selectedTasks.where((t) => !t.isDone).length;

            return Column(
              children: [
                HomeProgressCard(
                  done: doneTodayCount, 
                  total: totalTodayCount, 
                  overdue: overdueCount
                ),
                HomeFilterChips(
                  currentFilter: currentFilter, 
                  onChanged: (filter) => {
                    setState(() {
                      currentFilter = filter;
                    })
                  }, 
                  taskController: controller
                ),
                // _buildFilterChips(controller),
                if (selectedTasks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Row(
                      children: [
                        Text(
                          '$remainingCount công việc còn lại',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: selectedTasks.isEmpty
                      ? _buildEmptyState()
                      : _buildTaskList(context, controller, selectedTasks),
                ),
              ],
            );
          },
        ),
      ),
    );
  }


  // ── Task list ─────────────────────────────────────────────────────────────
  Widget _buildTaskList(
      BuildContext context, TaskController controller, List<Task> tasks) {
    final now = DateTime.now();
    final sortTasks = [...tasks]..sort((a, b) => a.date.compareTo(b.date));

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
      itemCount: sortTasks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final task = sortTasks[i];
        final isOverdue = !task.isDone && task.date.isBefore(now);
        return TaskCard(
          task: task,
          isOverdue: isOverdue,
          onEdit: () => _openEditDialog(context, task),
          onDelete: () => ConfirmDeleteDialog.show(
            context,
            title: task.title, 
            message: 'Bạn có chắc muốn xóa "${task.title}" không?', 
            onConfirm: () => controller.deleteTask(task)
          ),
          onToggleDone: () => controller.toggleDone(task),
        );
      },
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/svg/empty_tasks.svg',
            width: MediaQuery.of(context).size.width * 2 / 3,
          ),
          const SizedBox(height: 20),
          const Text(
            'Chưa có công việc nào',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bắt đầu bằng cách tạo công việc đầu tiên của bạn',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
