import 'package:flutter/material.dart';
import '../app_colors.dart';

class CalendarEmptyDay extends StatelessWidget {
  const CalendarEmptyDay({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.event_available_rounded, size: 40, color: AppColors.greyBorder),
          SizedBox(height: 10),
          Text('Không có công việc ngày này',
              style: TextStyle(fontSize: 13, color: AppColors.grey)),
        ],
      ),
    );
  }
}
