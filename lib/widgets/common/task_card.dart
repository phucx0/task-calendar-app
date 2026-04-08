import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:task_calendar/controllers/task_controller.dart';
import 'package:task_calendar/controllers/task_list_controller.dart';
import 'package:task_calendar/widgets/task/PriorityPopupMenu.dart';
import '../../models/task.dart';
import '../app_colors.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleDone;
  final bool isOverdue;

  const TaskCard({
    super.key,
    required this.task,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleDone,
    this.isOverdue = false,
  });

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = task.isDone;
    TaskListController _taskListController = context.watch<TaskListController>();
    final taskList = _taskListController.getById(task.listId);
    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          CustomSlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: AppColors.primary,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.edit, color: Colors.white),
                SizedBox(height: 4),
                Text('Chỉnh sửa',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          CustomSlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: Colors.red,
            borderRadius:
                const BorderRadius.horizontal(right: Radius.circular(12)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.delete, color: Colors.white),
                SizedBox(height: 4),
                Text('Xóa',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.greyBorder, width: 0.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11.5),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Viền trái đỏ khi quá hạn
                if (isOverdue)
                  Container(width: 3, color: AppColors.danger),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Toggle done
              GestureDetector(
                onTap: onToggleDone,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isDone ? AppColors.primary : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? AppColors.primary : Colors.black26,
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? const Icon(Icons.done_rounded,
                          size: 14, color: Colors.white)
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDone ? AppColors.grey : AppColors.black,
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            size: 12, color: AppColors.grey),
                        const SizedBox(width: 3),
                        Text(
                          _formatTime(task.date),
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.grey),
                        ),
                        if (isOverdue) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Quá hạn',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.danger),
                            ),
                          ),
                        ],
                        if (!isOverdue && taskList != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: taskList.color.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: AppColors.greyBorder, width: 0.5),
                            ),
                            child: Text(
                              taskList.title,
                              style: TextStyle(
                                fontSize: 10,
                                color: taskList.color
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              // Priority
              PriorityPopupMenu(
                currentPriority: task.priority,
                onSelected: (p) =>
                    context.read<TaskController>().setPriority(task, p),
              ),
            ],
          ),
        ),
      ),
            ],
          ),
        ),
      ),
      )
    );
  }
}