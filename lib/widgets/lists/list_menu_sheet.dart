import 'package:flutter/material.dart';
import '../../controllers/task_list_controller.dart';
import '../../models/task_list.dart';
import '../app_colors.dart';
import '../common/confirm_delete_dialog.dart';

class ListMenuSheet extends StatelessWidget {
  final TaskList list;
  final TaskListController listCtrl;

  const ListMenuSheet({super.key, required this.list, required this.listCtrl});

  static void show(BuildContext context, TaskList list, TaskListController ctrl) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => ListMenuSheet(list: list, listCtrl: ctrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.greyBorder, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          Row(children: [
            Container(
                width: 10, height: 10,
                decoration: BoxDecoration(color: list.color, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Text(list.title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black)),
          ]),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Navigator.pop(context);
              ConfirmDeleteDialog.show(
                context,
                title: 'Xóa danh sách',
                message: 'Bạn chắc chắn xóa danh sách "${list.title}" không?',
                onConfirm: () => listCtrl.deleteTaskList(list.id),
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: Row(children: const [
                Icon(Icons.delete_outline_rounded, size: 20, color: AppColors.danger),
                SizedBox(width: 12),
                Text('Xóa danh sách',
                    style: TextStyle(
                        fontSize: 14, color: AppColors.danger, fontWeight: FontWeight.w500)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
