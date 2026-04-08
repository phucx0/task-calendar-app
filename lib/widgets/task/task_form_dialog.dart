import 'package:flutter/material.dart';
import '../../models/task.dart';
import '../../models/task_list.dart';
import '../../controllers/task_list_controller.dart';
import 'date_picker_field.dart';
import '../app_colors.dart';
import 'add_task_list_sheet.dart';

class TaskFormDialog extends StatefulWidget {
  final Task? task;
  final TaskListController taskListController;
  final Function(String title, DateTime date, String listId) onSubmit;
  final String? initialListId;

  const TaskFormDialog({
    super.key,
    this.task,
    required this.taskListController,
    required this.onSubmit,
    this.initialListId
  });

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  late final TextEditingController _titleController;
  late DateTime _selectedDate;
  TaskList? _selectedList;

  bool get _isEditing => widget.task != null;
  List<TaskList> get _lists => widget.taskListController.taskLists;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    DateTime now = DateTime.now();
    _selectedDate = widget.task != null ? widget.task!.date : DateTime(now.year, now.month, now.day, 8, 0);

    final listId = widget.task?.listId ?? widget.initialListId ?? "personal";
    _selectedList = widget.taskListController.getById(listId);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty ||
        _selectedList == null) {
      return;
    }
    widget.onSubmit(
      _titleController.text.trim(),
      _selectedDate,
      _selectedList!.id,
    );
    Navigator.pop(context);
  }

  Future<void> _openCreateList() async {
    await AddTaskListSheet.show(context, widget.taskListController);
    // Sau khi tạo xong, tự chọn list vừa tạo (list cuối cùng)
    if (mounted && _lists.isNotEmpty) {
      setState(() => _selectedList = _lists.last);
    }
  }

  void _showListPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ListPickerSheet(
        lists: _lists,
        selected: _selectedList,
        onSelect: (list) {
          setState(() => _selectedList = list);
          Navigator.pop(context);
        },
        onCreateNew: () {
          Navigator.pop(context);
          _openCreateList();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.task_alt,
                        color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _isEditing ? "Chỉnh sửa công việc" : "Thêm công việc",
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black,
                    ),
                  ),
                ],
              ),
        
              const SizedBox(height: 24),
        
              // Tên công việc
              const Text("Tên công việc",
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              TextField(
                // inputFormatters: [
                //   LengthLimitingTextInputFormatter(60), // Cấm nhập quá 60
                // ],
                maxLength: 60,
                controller: _titleController,
                autofocus: false,
                style: const TextStyle(fontSize: 14, color: AppColors.black),
                decoration: InputDecoration(
                  hintText: "Nhập tên công việc",
                  hintStyle:
                      const TextStyle(color: AppColors.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.edit_outlined,
                      color: AppColors.primary, size: 18),
                  filled: true,
                  fillColor: AppColors.greyLight,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                  counterText: "",
                  errorText: _titleController.text.length >= 60 ? "Đã đạt giới hạn ký tự" : null,
                ),
              ),
        
              const SizedBox(height: 16),
        
              // Ngày giờ
              const Text("Ngày và giờ",
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              DatePickerField(
                onSelected: (date) => setState(() => _selectedDate = date),
                initialDate: _selectedDate,
              ),
        
              const SizedBox(height: 16),
        
              // Danh sách
              const Text("Danh sách",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary)),
              const SizedBox(height: 8),
        
              // Nếu chưa có list nào → button tạo mới luôn
              _lists.isEmpty
                  ? _CreateListButton(onTap: _openCreateList)
                  : _ListSelector(
                      selected: _selectedList,
                      onTap: _showListPicker,
                    ),
        
              const SizedBox(height: 28),
        
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: AppColors.greyBorder),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text("Hủy",
                          style: TextStyle(
                              color: AppColors.black,
                              fontWeight: FontWeight.w500)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(
                        _isEditing ? "Lưu" : "Thêm",
                        style: const TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── List Selector (đã có list) ───────────────────────────────────────────────

class _ListSelector extends StatelessWidget {
  final TaskList? selected;
  final VoidCallback onTap;

  const _ListSelector({required this.selected, required this.onTap});
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.greyLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected != null
                ? AppColors.primary.withValues(alpha: 0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            if (selected != null) ...[
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: selected!.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  selected!.title,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.black),
                ),
              ),
            ] else ...[
              const Icon(Icons.list_alt_rounded,
                  size: 18, color: AppColors.grey),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Chọn danh sách',
                  style: TextStyle(fontSize: 14, color: AppColors.grey),
                ),
              ),
            ],
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: AppColors.grey),
          ],
        ),
      ),
    );
  }
}

// ─── Create List Button (chưa có list nào) ───────────────────────────────────

class _CreateListButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CreateListButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primarySurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
            SizedBox(width: 10),
            Text(
              'Tạo danh sách đầu tiên',
              style: TextStyle(
                  fontSize: 14,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── List Picker Bottom Sheet ─────────────────────────────────────────────────

class _ListPickerSheet extends StatelessWidget {
  final List<TaskList> lists;
  final TaskList? selected;
  final Function(TaskList) onSelect;
  final VoidCallback onCreateNew;

  const _ListPickerSheet({
    required this.lists,
    required this.selected,
    required this.onSelect,
    required this.onCreateNew,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            'Chọn danh sách',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black),
          ),
          const SizedBox(height: 12),

          // List items
          ...lists.map((list) {
            final isSelected = list.id == selected?.id;
            return InkWell(
              onTap: () => onSelect(list),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 11),
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primarySurface
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                          color: list.color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(list.title,
                          style: TextStyle(
                              fontSize: 14,
                              color: AppColors.black,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal)),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_rounded,
                          size: 18, color: AppColors.primary),
                  ],
                ),
              ),
            );
          }),

          const Divider(height: 20),

          // Tạo mới
          InkWell(
            onTap: onCreateNew,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: const Row(
                children: [
                  Icon(Icons.add_rounded,
                      size: 18, color: AppColors.primary),
                  SizedBox(width: 12),
                  Text(
                    'Tạo danh sách mới',
                    style: TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}