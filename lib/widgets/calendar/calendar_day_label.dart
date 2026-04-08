import 'package:flutter/material.dart';
import '../app_colors.dart';

class CalendarDayLabel extends StatelessWidget {
  final DateTime selectedDay;
  final int taskCount;

  const CalendarDayLabel({
    super.key,
    required this.selectedDay,
    required this.taskCount,
  });

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _buildDayLabel() {
    final now = DateTime.now();
    if (_isSameDay(selectedDay, now)) return 'Hôm nay';
    if (_isSameDay(selectedDay, now.subtract(const Duration(days: 1)))) return 'Hôm qua';
    if (_isSameDay(selectedDay, now.add(const Duration(days: 1)))) return 'Ngày mai';
    const wds = ['', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật'];
    return '${wds[selectedDay.weekday]}, ${selectedDay.day}/${selectedDay.month}/${selectedDay.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Text(
            _buildDayLabel(),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$taskCount',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}
