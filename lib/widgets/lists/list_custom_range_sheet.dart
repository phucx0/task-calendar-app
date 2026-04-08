import 'package:flutter/material.dart';
import '../app_colors.dart';

class ListCustomRangeSheet extends StatefulWidget {
  final DateTime? initialStart;
  final DateTime? initialEnd;
  final Function(DateTime, DateTime) onConfirm;

  const ListCustomRangeSheet({
    super.key,
    this.initialStart,
    this.initialEnd,
    required this.onConfirm,
  });

  @override
  State<ListCustomRangeSheet> createState() => _ListCustomRangeSheetState();
}

class _ListCustomRangeSheetState extends State<ListCustomRangeSheet> {
  DateTime? _start;
  DateTime? _end;
  bool _pickingEnd = false;
  late DateTime _focusedMonth;

  static const _weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
  static const _monthNames = [
    'Tháng 1', 'Tháng 2', 'Tháng 3', 'Tháng 4', 'Tháng 5', 'Tháng 6',
    'Tháng 7', 'Tháng 8', 'Tháng 9', 'Tháng 10', 'Tháng 11', 'Tháng 12'
  ];

  @override
  void initState() {
    super.initState();
    _start = widget.initialStart;
    _end = widget.initialEnd;
    _focusedMonth = DateTime.now();
  }

  List<DateTime?> _buildDays() {
    final first = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final offset = (first.weekday - 1) % 7;
    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final cells = <DateTime?>[];
    for (int i = 0; i < offset; i++) cells.add(null);
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_focusedMonth.year, _focusedMonth.month, d));
    }
    return cells;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _inRange(DateTime d) {
    if (_start == null || _end == null) return false;
    final day = DateTime(d.year, d.month, d.day);
    final s = DateTime(_start!.year, _start!.month, _start!.day);
    final e = DateTime(_end!.year, _end!.month, _end!.day);
    return day.isAfter(s) && day.isBefore(e);
  }

  void _onTap(DateTime day) {
    setState(() {
      if (!_pickingEnd) {
        _start = day; _end = null; _pickingEnd = true;
      } else {
        if (day.isBefore(_start!)) {
          _end = _start; _start = day;
        } else {
          _end = day;
        }
        _pickingEnd = false;
      }
    });
  }

  String _fmt(DateTime? d) => d == null ? '---' : '${d.day}/${d.month}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final days = _buildDays();
    final now = DateTime.now();

    return Container(
      decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 36, height: 4,
            decoration: BoxDecoration(color: AppColors.greyBorder, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 14),
        const Align(
            alignment: Alignment.centerLeft,
            child: Text('Chọn khoảng thời gian',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.black))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _DateBox(
              label: 'Từ ngày', value: _fmt(_start),
              active: !_pickingEnd,
              onTap: () => setState(() => _pickingEnd = false))),
          Container(width: 24, height: 1, color: AppColors.greyBorder, margin: const EdgeInsets.symmetric(horizontal: 8)),
          Expanded(child: _DateBox(
              label: 'Đến ngày', value: _fmt(_end),
              active: _pickingEnd,
              onTap: () => setState(() => _pickingEnd = true))),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          IconButton(
            onPressed: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month - 1)),
            icon: const Icon(Icons.chevron_left_rounded, size: 22, color: AppColors.textSecondary),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          Expanded(child: Center(child: Text(
              '${_monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)))),
          IconButton(
            onPressed: () => setState(() => _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + 1)),
            icon: const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.textSecondary),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ]),
        Row(children: _weekdays.map((d) => Expanded(child: Center(
            child: Text(d, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.grey))))).toList()),
        const SizedBox(height: 4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7, mainAxisSpacing: 2, crossAxisSpacing: 0, childAspectRatio: 1),
          itemCount: days.length,
          itemBuilder: (_, i) {
            final day = days[i];
            if (day == null) return const SizedBox.shrink();
            final isStart = _start != null && _sameDay(day, _start!);
            final isEnd = _end != null && _sameDay(day, _end!);
            final inRange = _inRange(day);
            final isToday = _sameDay(day, now);

            Color bg = Colors.transparent;
            Color fg = AppColors.black;
            FontWeight fw = FontWeight.w400;

            if (isStart || isEnd) { bg = AppColors.primary; fg = Colors.white; fw = FontWeight.w700; }
            else if (inRange) { bg = AppColors.primarySurface; fg = AppColors.primary; fw = FontWeight.w500; }
            else if (isToday) { bg = AppColors.primarySurface; fg = AppColors.primary; fw = FontWeight.w600; }

            return GestureDetector(
              onTap: () => _onTap(day),
              child: Container(
                margin: const EdgeInsets.all(1),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                child: Center(child: Text('${day.day}',
                    style: TextStyle(fontSize: 13, fontWeight: fw, color: fg))),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        Text(
          _pickingEnd && _start != null ? 'Chọn ngày kết thúc' : 'Chọn ngày bắt đầu',
          style: const TextStyle(fontSize: 12, color: AppColors.grey),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.greyBorder, width: 0.5),
                foregroundColor: AppColors.textSecondary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size.fromHeight(44)),
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          )),
          const SizedBox(width: 12),
          Expanded(child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size.fromHeight(44)),
            onPressed: (_start != null && _end != null) ? () {
              Navigator.pop(context);
              widget.onConfirm(_start!, _end!);
            } : null,
            child: const Text('Áp dụng'),
          )),
        ]),
      ]),
    );
  }
}

class _DateBox extends StatelessWidget {
  final String label;
  final String value;
  final bool active;
  final VoidCallback onTap;

  const _DateBox({required this.label, required this.value, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primarySurface : AppColors.greyLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.greyBorder,
              width: active ? 1 : 0.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.grey)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: active ? AppColors.primary : AppColors.black)),
        ]),
      ),
    );
  }
}
