import 'package:flutter/material.dart';
import '../app_colors.dart';

class ProfileAvatarCard extends StatelessWidget {
  final double completionRate;

  const ProfileAvatarCard({super.key, required this.completionRate});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.greyBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: const BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text('T',
                  style: TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Người dùng',
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.black)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(completionRate * 100).toStringAsFixed(0)}% hoàn thành',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
