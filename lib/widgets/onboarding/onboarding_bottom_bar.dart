import 'package:flutter/material.dart';

class OnboardingBottomBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const OnboardingBottomBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentPage == totalPages - 1;

    return Container(
      padding: EdgeInsets.fromLTRB(
          28, 20, 28, MediaQuery.of(context).padding.bottom + 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF0D47A1).withOpacity(0),
            const Color(0xFF0A3D8F).withOpacity(0.98),
          ],
        ),
      ),
      child: Row(
        children: [
          // Dot indicators
          Row(
            children: List.generate(totalPages, (i) {
              final isActive = i == currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.only(right: 6),
                width: isActive ? 24 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isActive ? Colors.white : Colors.white.withOpacity(0.25),
                ),
              );
            }),
          ),
          const Spacer(),
          // Skip
          if (!isLast)
            GestureDetector(
              onTap: onSkip,
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'Bỏ qua',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.45),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          // Next / Start
          GestureDetector(
            onTap: onNext,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(horizontal: isLast ? 28 : 0),
              width: isLast ? null : 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(isLast ? 16 : 26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: isLast
                    ? const Text(
                        'Bắt đầu ngay',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0D47A1),
                        ),
                      )
                    : const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF0D47A1),
                        size: 22,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
