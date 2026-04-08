import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/custom_date_picker.dart';
import '../app_colors.dart';

class DatePickerField extends StatefulWidget {
  final Function(DateTime) onSelected;
  final DateTime? initialDate;

  const DatePickerField({
    super.key,
    required this.onSelected,
    this.initialDate,
  });

  @override
  State<DatePickerField> createState() => _DatePickerFieldState();
}

class _DatePickerFieldState extends State<DatePickerField> {
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    if(widget.initialDate != null) {
      selectedDate = widget.initialDate!;
    } else {
      final DateTime now = DateTime.now();
      selectedDate = DateTime(now.year, now.month, now.day, 0, 0, 0 ,0 ,0);
    }
  }


  String _formatDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year;
    return "$day/$month/$year";
  }

  Future<void> _pickDate(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomDatePicker(
            onSelectedDate: (date) {
              setState(() => selectedDate = date);
              Navigator.pop(context);
              // Gọi onSelected chỉ nếu đã có time
              final result = DateTime(
                date.year, date.month, date.day,
                selectedDate.hour, selectedDate.minute,
              );
              widget.onSelected(result);
            },
            selectedDate: selectedDate,
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(BuildContext context) async {
    bool confirmed = false; // track user intent
    TimeOfDay tempTime = const TimeOfDay(hour: 0, minute: 0);
    await showModalBottomSheet(
      backgroundColor: AppColors.white,
      context: context,
      isScrollControlled: true,
      builder: (context) {
        // Thêm nút xác nhận:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // drag handle...
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.33,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                initialDateTime: selectedDate,
                use24hFormat: true,
                onDateTimeChanged: (dt) {
                  // selectedDate = DateTime(
                  //   selectedDate.year, selectedDate.month, selectedDate.day,
                  //   dt.hour, dt.minute,
                  // );
                  tempTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  confirmed = true; // đánh dấu user xác nhận
                  Navigator.pop(context);
                },
                child: const Text("Xác nhận",
                  style: TextStyle(color: AppColors.white)),
              ),
            ),
          ],
        );
      },
    );

    // Chỉ update khi user bấm "Xác nhận", không phải khi dismiss
    if (confirmed) {
      final newDate = selectedDate = selectedDate.copyWith(
        hour: tempTime.hour, 
        minute: tempTime.minute
      );

      setState(() {
        selectedDate = newDate;
      });

      widget.onSelected(selectedDate);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(
                  _formatDate(selectedDate),
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12,),
        GestureDetector(
          onTap: () => _pickTime(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.greyLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, size: 18, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(
                  "${selectedDate.hour.toString().padLeft(2, '0')}:${selectedDate.minute.toString().padLeft(2, '0')}",
                  style: TextStyle(
                    color: AppColors.black,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
