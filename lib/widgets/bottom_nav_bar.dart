import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_calendar/controllers/task_controller.dart';
import 'package:task_calendar/controllers/task_list_controller.dart';
import 'package:task_calendar/models/task.dart';
import 'package:task_calendar/widgets/app_colors.dart';
import 'package:task_calendar/widgets/task/task_form_dialog.dart';
import 'package:task_calendar/widgets/task/voice_task_sheet.dart';
import 'package:permission_handler/permission_handler.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final String? selectedListId;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.selectedListId,
  });

  void _onCenterTap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddTaskSheet(selectedListId: selectedListId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.greyBorder, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Nav items row (excluding center)
              Row(
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Trang chủ',
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                  _NavItem(
                    icon: Icons.list_rounded,
                    label: 'Danh sách',
                    isActive: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                  // Center placeholder
                  const Expanded(child: SizedBox()),
                  _NavItem(
                    icon: Icons.calendar_month_rounded,
                    label: 'Lịch',
                    isActive: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                  _NavItem(
                    icon: Icons.person_rounded,
                    label: 'Cá nhân',
                    isActive: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ],
              ),
              // Center FAB — floats above nav bar
              Center(
                child: GestureDetector(
                  onTap: () => _onCenterTap(context),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: AppColors.white,
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Nav item ─────────────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isActive ? AppColors.primary : AppColors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? AppColors.primary : AppColors.grey,
              ),
            ),
            const SizedBox(height: 2),
            // AnimatedContainer(
            //   duration: const Duration(milliseconds: 200),
            //   width: isActive ? 4 : 0,
            //   height: isActive ? 4 : 0,
            //   decoration: BoxDecoration(
            //     color: AppColors.primary,
            //     shape: BoxShape.circle,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

// ─── Add task bottom sheet ────────────────────────────────────────────────────

class _AddTaskSheet extends StatelessWidget {
  final String? selectedListId;
  const _AddTaskSheet({this.selectedListId});

  void _openManualAdd(BuildContext context) {
    // Lưu navigator root trước khi đóng bottom sheet
    final rootNav = Navigator.of(context, rootNavigator: true);
    final taskController = context.read<TaskController>();
    final taskListController = context.read<TaskListController>();
    Navigator.pop(context);
    rootNav.push(
      DialogRoute(
        context: rootNav.context,
        builder: (_) => TaskFormDialog(
          taskListController: taskListController,
          initialListId: selectedListId,
          onSubmit: (title, date, listId, {note}) {
            taskController.addTask(
              Task(title: title, date: date, note: note, listId: listId),
            );
          },
        ),
      ),
    );
  }

  void _openVoiceAdd(BuildContext context) async {
    // Lưu lại các tham chiếu cần thiết TRƯỚC khi đóng bottom sheet
    final rootNav = Navigator.of(context, rootNavigator: true);
    final taskController = context.read<TaskController>();
    final taskListController = context.read<TaskListController>();
    // final scaffoldMessenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);

    final micStatus = await Permission.microphone.request();

    if (micStatus.isDenied || micStatus.isPermanentlyDenied) {
      rootNav.push(
        DialogRoute(
          context: rootNav.context,
          builder: (_) => AlertDialog(
            backgroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            title: const Text('Cần quyền micro',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.black)),
            content: const Text(
              'Ứng dụng cần quyền truy cập micro để nhận dạng giọng nói. Vui lòng cấp quyền trong Cài đặt hệ thống.',
              style: TextStyle(
                  fontSize: 14, color: AppColors.textSecondary, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => rootNav.pop(),
                child: const Text('Hủy',
                    style: TextStyle(
                        color: AppColors.grey, fontWeight: FontWeight.w500)),
              ),
              TextButton(
                onPressed: () {
                  rootNav.pop();
                  openAppSettings();
                },
                child: const Text('Mở Cài đặt',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      );
      return;
    }

    rootNav.push(
      ModalBottomSheetRoute(
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => VoiceTaskSheet(
          taskLists: taskListController.taskLists,
          initialListId: selectedListId,
          onTaskCreated: (task) {
            taskController.addTask(task);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 40,
          // left: 20,
          // right: 20r
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          // crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Thêm công việc mới',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black,
                ),
              ),
            ),
            // const SizedBox(height: 20),
            _SheetOption(
              icon: Icons.mic_rounded,
              label: 'Nhập bằng giọng nói',
              subtitle: 'Sử dụng AI để nhận dạng',
              onTap: () => _openVoiceAdd(context),
            ),
            const Divider(height: 1),
            _SheetOption(
              icon: Icons.edit_outlined,
              label: 'Nhập thủ công',
              subtitle: 'Tạo công việc bằng form',
              onTap: () => _openManualAdd(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SheetOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}