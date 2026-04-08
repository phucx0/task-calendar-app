import 'package:flutter/material.dart';
import 'package:task_calendar/controllers/task_controller.dart';
import 'package:task_calendar/enums/task_filter_type.dart';
import 'package:task_calendar/widgets/app_colors.dart';

class HomeFilterChips extends StatefulWidget {
  final TaskFilterType currentFilter;
  final TaskController taskController;
  final Function(TaskFilterType) onChanged;
  const HomeFilterChips({
    super.key,
    required this.currentFilter,
    required this.onChanged,
    required this.taskController
  });

  @override
  State<HomeFilterChips> createState() => _HomeFilterChipsState();
}

class _HomeFilterChipsState extends State<HomeFilterChips>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final filters = [
      _FilterItem('Tất cả', TaskFilterType.all,
          badge: widget.taskController.tasks.length),
      _FilterItem('Hôm nay', TaskFilterType.today,
          badge: widget.taskController.todayTasks.length),
      _FilterItem('Tương lai', TaskFilterType.future,
          badge: widget.taskController.futureTasks.length),
      _FilterItem('Quá khứ', TaskFilterType.past,
          badge: widget.taskController.pastTasks.length),
    ];
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) {
          final f = filters[i];
          final isActive = widget.currentFilter == f.filter;
          return GestureDetector(
            onTap: () => widget.onChanged(f.filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isActive ? AppColors.primary : AppColors.greyBorder,
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      f.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color:
                            isActive ? AppColors.white : AppColors.textSecondary,
                      ),
                    ),
                    if (f.badge > 0) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: isActive
                              ? Colors.white.withOpacity(0.25)
                              : AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${f.badge}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? AppColors.white
                                : AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Filter item model ────────────────────────────────────────────────────────
class _FilterItem {
  final String label;
  final TaskFilterType filter;
  final int badge;
  _FilterItem(this.label, this.filter, {this.badge = 0});
}