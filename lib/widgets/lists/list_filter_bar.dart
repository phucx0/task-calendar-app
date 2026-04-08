import 'package:flutter/material.dart';
import '../app_colors.dart';

enum ListTimeFilter { today, next7, prev7, custom }
enum ListSortType { byTime, byPriority, byStatus }

class ListFilterBar extends StatelessWidget {
  final ListTimeFilter timeFilter;
  final ListSortType sortType;
  final String filterLabel;
  final String sortLabel;
  final VoidCallback onCustomTap;
  final VoidCallback onSortTap;
  final ValueChanged<ListTimeFilter> onTimeFilterChanged;

  const ListFilterBar({
    super.key,
    required this.timeFilter,
    required this.sortType,
    required this.filterLabel,
    required this.sortLabel,
    required this.onCustomTap,
    required this.onSortTap,
    required this.onTimeFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                _TimeChip(
                  label: 'Hôm nay',
                  active: timeFilter == ListTimeFilter.today,
                  onTap: () => onTimeFilterChanged(ListTimeFilter.today),
                ),
                const SizedBox(width: 6),
                _TimeChip(
                  label: '7 ngày tới',
                  active: timeFilter == ListTimeFilter.next7,
                  onTap: () => onTimeFilterChanged(ListTimeFilter.next7),
                ),
                const SizedBox(width: 6),
                _TimeChip(
                  label: '7 ngày qua',
                  active: timeFilter == ListTimeFilter.prev7,
                  onTap: () => onTimeFilterChanged(ListTimeFilter.prev7),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onCustomTap,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: timeFilter == ListTimeFilter.custom ? AppColors.primary : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: timeFilter == ListTimeFilter.custom ? AppColors.primary : AppColors.greyBorder,
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.calendar_month_outlined, size: 12,
                            color: timeFilter == ListTimeFilter.custom ? Colors.white : AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          timeFilter == ListTimeFilter.custom ? filterLabel : 'Tùy chỉnh',
                          style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w500,
                            color: timeFilter == ListTimeFilter.custom ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSortTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.greyBorder, width: 0.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.swap_vert_rounded, size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(sortLabel,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _TimeChip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: active ? AppColors.primary : AppColors.greyBorder, width: 0.5),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w500,
                color: active ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}
