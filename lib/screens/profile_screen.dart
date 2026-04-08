import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/task_controller.dart';
import '../controllers/task_list_controller.dart';
import '../widgets/app_colors.dart';
import '../widgets/common/custom_appbar.dart';
import '../widgets/profile/profile_avatar_card.dart';
import '../widgets/profile/profile_lists_summary.dart';
import '../widgets/profile/profile_menu_item.dart';
import '../widgets/profile/profile_stat_card.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: Text(
          'Cá nhân',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer2<TaskController, TaskListController>(
        builder: (_, taskCtrl, listCtrl, __) {
          final total = taskCtrl.tasks.length;
          final done = taskCtrl.tasks.where((t) => t.isDone).length;
          final pending = total - done;
          final overdue = taskCtrl.tasks
              .where((t) => !t.isDone && t.date.isBefore(DateTime.now()))
              .length;
          final completionRate = total == 0 ? 0.0 : done / total;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
            children: [
              ProfileAvatarCard(completionRate: completionRate),

              const SizedBox(height: 14),

              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.8,
                children: [
                  ProfileStatCard(
                      label: 'Tổng công việc', value: '$total',
                      icon: Icons.task_alt_rounded,
                      color: AppColors.primary, bg: AppColors.primarySurface),
                  ProfileStatCard(
                      label: 'Hoàn thành', value: '$done',
                      icon: Icons.check_circle_outline_rounded,
                      color: const Color(0xFF1B7A48), bg: const Color(0xFFEDFAF3)),
                  ProfileStatCard(
                      label: 'Còn lại', value: '$pending',
                      icon: Icons.radio_button_unchecked_rounded,
                      color: const Color(0xFF9C6E00), bg: const Color(0xFFFFF8E1)),
                  ProfileStatCard(
                      label: 'Quá hạn', value: '$overdue',
                      icon: Icons.warning_amber_rounded,
                      color: AppColors.danger, bg: const Color(0xFFFEF2F2)),
                ],
              ),

              const SizedBox(height: 14),

              ProfileListsSummary(
                taskLists: listCtrl.taskLists,
                allTasks: taskCtrl.tasks,
              ),

              const SizedBox(height: 14),

              // Settings menu
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.greyBorder, width: 0.5),
                ),
                child: Column(
                  children: [
                    ProfileMenuItem(
                      icon: Icons.settings_outlined,
                      label: 'Cài đặt',
                      subtitle: 'API Key, thông báo',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 56),
                    ProfileMenuItem(
                      icon: Icons.notifications_outlined,
                      label: 'Thông báo',
                      subtitle: 'Nhắc nhở, nhắc hẹn',
                      onTap: () {},
                    ),
                    const Divider(height: 1, indent: 56),
                    ProfileMenuItem(
                      icon: Icons.info_outline_rounded,
                      label: 'Về ứng dụng',
                      subtitle: 'Phiên bản 1.0.0',
                      onTap: () {},
                      showArrow: false,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
