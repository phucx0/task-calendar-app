import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/app_colors.dart';

class HomeAppbar extends StatelessWidget {
  const HomeAppbar({super.key});
  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Chào buổi sáng 👋';
    if (hour < 18) return 'Chào buổi chiều 👋';
    return 'Chào buổi tối 👋';
  }

  String getFormattedDate() {
    const weekdays = [
      'Chủ nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư',
      'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy'
    ];
    final now = DateTime.now();
    return '${weekdays[now.weekday % 7]}, ${now.day}/${now.month}/${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Avatar/menu button
        Builder(
          builder: (ctx) => GestureDetector(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text(
                  'T',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Greeting & date
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              getFormattedDate(),
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.grey,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              getGreeting(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.black,
              ),
            ),
          ],
        ),
      ]
    );
  }
}