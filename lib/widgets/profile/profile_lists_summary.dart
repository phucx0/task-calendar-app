import 'package:flutter/material.dart';
import '../../models/task_list.dart';
import '../../models/task.dart';
import '../app_colors.dart';

class ProfileListsSummary extends StatelessWidget {
  final List<TaskList> taskLists;
  final List<Task> allTasks;

  const ProfileListsSummary({
    super.key,
    required this.taskLists,
    required this.allTasks,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.folder_outlined, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              const Text('Danh sách của tôi',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
              const Spacer(),
              Text('${taskLists.length} danh sách',
                  style: const TextStyle(fontSize: 12, color: AppColors.grey)),
            ],
          ),
          if (taskLists.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...taskLists.map((list) {
              final count = allTasks.where((t) => t.listId == list.id).length;
              final doneCount =
                  allTasks.where((t) => t.listId == list.id && t.isDone).length;
              final prog = count == 0 ? 0.0 : doneCount / count;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(color: list.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(list.title,
                          style: const TextStyle(fontSize: 13, color: AppColors.black)),
                    ),
                    SizedBox(
                      width: 80,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: prog,
                          minHeight: 4,
                          backgroundColor: AppColors.greyLight,
                          valueColor: AlwaysStoppedAnimation<Color>(list.color),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('$doneCount/$count',
                        style: const TextStyle(fontSize: 11, color: AppColors.grey)),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
