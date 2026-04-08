import 'package:flutter/material.dart';
import '../app_colors.dart';

class CalendarCard extends StatelessWidget {
  final DateTime focusedMonth;
  final DateTime selectedDay;
  final Set<int> taskDays;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onDaySelected;

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const _months = [
    'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
    'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
  ];

  const CalendarCard({
    super.key,
    required this.focusedMonth,
    required this.selectedDay,
    required this.taskDays,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onDaySelected,
  });

  List<DateTime?> _buildCalendarDays() {
    final first = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final startOffset = (first.weekday - 1) % 7;
    final daysInMonth = DateUtils.getDaysInMonth(focusedMonth.year, focusedMonth.month);
    final cells = <DateTime?>[];
    for (int i = 0; i < startOffset; i++) cells.add(null);
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(focusedMonth.year, focusedMonth.month, d));
    }
    return cells;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isToday(DateTime d) => _isSameDay(d, DateTime.now());

  @override
  Widget build(BuildContext context) {
    final calDays = _buildCalendarDays();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.greyBorder, width: 0.5),
        ),
        child: Column(
          children: [
            // Month nav
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
              child: Row(
                children: [
                  Text(
                    '${_months[focusedMonth.month - 1]} ${focusedMonth.year}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.black),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onPrevMonth,
                    icon: const Icon(Icons.chevron_left_rounded, size: 22, color: AppColors.textSecondary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                  IconButton(
                    onPressed: onNextMonth,
                    icon: const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.textSecondary),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  ),
                ],
              ),
            ),

            // Weekday headers
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: _weekdays.map((d) => Expanded(
                  child: Center(
                    child: Text(d,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.grey)),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 6),

            // Calendar grid
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 0,
                  childAspectRatio: 1,
                ),
                itemCount: calDays.length,
                itemBuilder: (_, i) {
                  final day = calDays[i];
                  if (day == null) return const SizedBox.shrink();

                  final isSelected = _isSameDay(day, selectedDay);
                  final isToday = _isToday(day);
                  final hasTasks = taskDays.contains(day.day);

                  return GestureDetector(
                    onTap: () => onDaySelected(day),
                    child: Container(
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : isToday
                                ? AppColors.primarySurface
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w400,
                              color: isSelected
                                  ? Colors.white
                                  : isToday
                                      ? AppColors.primary
                                      : AppColors.black,
                            ),
                          ),
                          if (hasTasks && !isSelected)
                            Positioned(
                              bottom: 3,
                              child: Container(
                                width: 4, height: 4,
                                decoration: BoxDecoration(
                                  color: isToday ? AppColors.primary : AppColors.grey,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
