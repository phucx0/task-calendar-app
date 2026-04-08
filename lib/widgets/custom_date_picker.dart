import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/app_colors.dart';

class CustomDatePicker extends StatefulWidget {
  final Function(DateTime) onSelectedDate; 
  final DateTime? initialDate; 
  final DateTime? selectedDate; 

  const CustomDatePicker({
    super.key,
    required this.onSelectedDate,
    this.initialDate,
    this.selectedDate
  });

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker>
    with SingleTickerProviderStateMixin {
  DateTime now = DateTime.now();
  final List<String> weekday = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
  final List<String> months = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December"
  ];
  List<DateTime?> dates = [];
  int? selectedDay = 0;
  @override
  void initState() {
    super.initState();
    now = widget.initialDate ?? DateTime.now();
    dates = getDatesInMonth(now.year, now.month);
    selectedDay = widget.selectedDate?.day;
  }

  List<DateTime?> getDatesInMonth(int year, int month) {
    List<DateTime?> dates = [];

    DateTime firstDay = DateTime(year, month, 1);
    DateTime lastDay = DateTime(year, month + 1, 0);

    int offset = firstDay.weekday - 1; // Monday = 1

    // thêm ô trống
    for (int i = 0; i < offset; i++) {
      dates.add(null);
    }

    // thêm ngày
    for (int i = 1; i <= lastDay.day; i++) {
      dates.add(DateTime(year, month, i));
    }

    return dates;
  }




  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cellSize = width / 7;

        // final dayFont = cellSize * 0.3;
        // final weekdayFont = cellSize * 0.30;
        // final titleFont = width * 0.05;

        return Container(
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.greyLight,
              )
            ]
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => setState(() {
                      now = DateTime(now.year, now.month - 1, 1);
                      dates = getDatesInMonth(now.year, now.month);
                      selectedDay = null;
                    }),
                    icon: Icon(Icons.arrow_back_ios_new, color: AppColors.black, size: 20,),
                  ),
                  Text("tháng ${now.month} ${now.year}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() {
                      now = DateTime(now.year, now.month + 1, 1);
                      dates = getDatesInMonth(now.year, now.month);
                      selectedDay = null;
                    }),
                    icon: Icon(Icons.arrow_forward_ios, color: AppColors.black, size: 20,),
                  )
                ],
              ),
              SizedBox(height: 12,),
              // weekday 
              GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7
                ), 
                itemCount: weekday.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: cellSize,
                    height: cellSize,
                    decoration: BoxDecoration(),
                    child: Center(
                      child: Text(
                        weekday[index], 
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.black,
                          fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  );
                },
              ),
              // days 
              GridView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7
                ), 
                itemCount: dates.length,
                itemBuilder: (context, index) {
                  final date = dates[index];

                  if (date == null) {
                    return SizedBox();
                  }

                  bool isToday =
                    DateTime.now().year == date.year &&
                    DateTime.now().month == date.month &&
                    DateTime.now().day == date.day;

                  bool isSelected = selectedDay == date.day;
                  return Center(
                    child: SizedBox(
                      width: cellSize * 0.8,
                      height: cellSize * 0.8,
                      child: GestureDetector(
                        onTap: () => {
                          setState(() {
                            selectedDay = date.day;
                          })
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isToday
                              ? AppColors.primary 
                              : isSelected
                                ? AppColors.primarySurface
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              width: 1,
                              color: isSelected
                                ? AppColors.primary
                                : Colors.transparent,
                            )
                          ),
                          child: Center(
                            child: Text(
                              date.day.toString(), 
                              style: TextStyle(
                                fontSize: 14,
                                color: isToday
                                ? AppColors.white 
                                : isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                                fontWeight: FontWeight.w600
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(color: AppColors.primary),
                        foregroundColor: AppColors.primary,
                      ),
                      onPressed: () => {
                        Navigator.pop(context)
                      }, 
                      child: Text("Hủy",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14
                        ),
                      )
                    )
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        backgroundColor: AppColors.primary,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: selectedDay == null ? null : () {
                        final selected = DateTime(now.year, now.month, selectedDay!);
                        widget.onSelectedDate(selected);
                        // Navigator.pop(context);
                      },
                      child: const Text("Chọn",
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 14
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        );
      }
    );
  }
}