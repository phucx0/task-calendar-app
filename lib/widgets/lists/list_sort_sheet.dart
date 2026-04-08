import 'package:flutter/material.dart';
import '../app_colors.dart';
import 'list_filter_bar.dart';

class ListSortSheet extends StatelessWidget {
  final ListSortType current;
  final ValueChanged<ListSortType> onSelect;

  const ListSortSheet({super.key, required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 36, height: 4,
            decoration: BoxDecoration(color: AppColors.greyBorder, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 14),
        const Align(
            alignment: Alignment.centerLeft,
            child: Text('Sắp xếp theo',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.black))),
        const SizedBox(height: 12),
        _SortOption(
            icon: Icons.access_time_rounded, label: 'Thời gian',
            active: current == ListSortType.byTime,
            onTap: () { onSelect(ListSortType.byTime); Navigator.pop(context); }),
        _SortOption(
            icon: Icons.flag_outlined, label: 'Mức ưu tiên',
            active: current == ListSortType.byPriority,
            onTap: () { onSelect(ListSortType.byPriority); Navigator.pop(context); }),
        _SortOption(
            icon: Icons.check_circle_outline_rounded,
            label: 'Trạng thái (chưa xong trước)',
            active: current == ListSortType.byStatus,
            onTap: () { onSelect(ListSortType.byStatus); Navigator.pop(context); }),
      ]),
    );
  }
}

class _SortOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _SortOption({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(children: [
          Icon(icon, size: 20, color: active ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active ? AppColors.primary : AppColors.textSecondary)),
          ),
          if (active) const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
        ]),
      ),
    );
  }
}
