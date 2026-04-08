import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/task_controller.dart';
import '../../models/task_list.dart';

class ListTabBar extends StatelessWidget {
  final List<TaskList> lists;
  final String? selectedListId;
  final ValueChanged<String> onSelect;
  final void Function(BuildContext, TaskList) onLongPress;

  const ListTabBar({
    super.key,
    required this.lists,
    required this.selectedListId,
    required this.onSelect,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final taskCtrl = Provider.of<TaskController>(context);

    if (lists.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: 2),
        itemCount: lists.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final list = lists[i];
          final isSelected = selectedListId == list.id;
          final count = taskCtrl.tasks.where((t) => t.listId == list.id).length;

          return GestureDetector(
            onTap: () => onSelect(list.id),
            onLongPress: () => onLongPress(context, list),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isSelected ? list.color : list.color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? list.color : list.color.withValues(alpha: 0.3),
                  width: 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7, height: 7,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.85) : list.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(list.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : list.color.withOpacity(0.85),
                      )),
                  if (count > 0) ...[
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white.withOpacity(0.25) : list.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : list.color,
                          )),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
