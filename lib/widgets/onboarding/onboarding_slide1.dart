import 'package:flutter/material.dart';

class OnboardingSlide1 extends StatelessWidget {
  final Animation<double> anim;

  const OnboardingSlide1({super.key, required this.anim});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 10,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        const Text(
                          'Tháng 3 · 2026',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF64B5F6).withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Hôm nay',
                            style: TextStyle(
                                color: Color(0xFF90CAF9),
                                fontSize: 10,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _taskRow(done: true, label: 'Gửi báo cáo tuần', time: '09:00'),
                          const SizedBox(height: 10),
                          _taskRow(done: true, label: 'Họp team design', time: '11:00'),
                          const SizedBox(height: 10),
                          _taskRow(
                              done: false,
                              label: 'Review pull request',
                              time: '14:00',
                              highlight: true),
                          const SizedBox(height: 10),
                          _taskRow(done: false, label: 'Cập nhật tài liệu', time: '16:30'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E88E5),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.bolt_rounded, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text('4 việc hôm nay',
                      style: TextStyle(
                          color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskRow(
      {required bool done,
      required String label,
      required String time,
      bool highlight = false}) {
    return Row(
      children: [
        Container(
          width: 18, height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? const Color(0xFF42A5F5) : Colors.transparent,
            border: done
                ? null
                : Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
          ),
          child: done
              ? const Icon(Icons.check_rounded, size: 11, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: done
                  ? Colors.white.withOpacity(0.4)
                  : (highlight ? Colors.white : Colors.white.withOpacity(0.85)),
              decoration: done ? TextDecoration.lineThrough : null,
              decorationColor: Colors.white.withOpacity(0.4),
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        Text(time,
            style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.35))),
      ],
    );
  }
}
