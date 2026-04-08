import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/app_colors.dart';
import 'notification_item.dart';

// ─────────────────────────────────────────────────────────────────
// Dùng như một màn hình:
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => NotificationFeedScreen()));
//
// Hoặc nhúng vào widget tree:
//   NotificationFeed(notifications: myList)
// ─────────────────────────────────────────────────────────────────

class NotificationFeedScreen extends StatefulWidget {
  final List<NotificationItem>? notifications;
  const NotificationFeedScreen({super.key, this.notifications});

  @override
  State<NotificationFeedScreen> createState() => _NotificationFeedScreenState();
}

class _NotificationFeedScreenState extends State<NotificationFeedScreen> {
  late List<NotificationItem> _all;
  NotificationType? _filter; // null = show all

  @override
  void initState() {
    super.initState();
    _all = widget.notifications ?? _mockData();
  }

  List<NotificationItem> get _filtered =>
      _filter == null ? _all : _all.where((n) => n.type == _filter).toList();

  int get _unreadCount => _all.where((n) => !n.isRead).length;

  void _markRead(String id) => setState(() {
        _all.firstWhere((n) => n.id == id).isRead = true;
      });

  void _markAllRead() => setState(() {
        for (final n in _all) n.isRead = true;
      });

  void _delete(String id) => setState(() {
        _all.removeWhere((n) => n.id == id);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Row(
          children: [
            const Text(
              'Thông báo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.black,
              ),
            ),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_unreadCount mới',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          if (_unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: const Text(
                'Đọc tất cả',
                style: TextStyle(fontSize: 13, color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter chips ────────────────────────────────────────
          _FilterBar(
            selected: _filter,
            onSelect: (t) => setState(() => _filter = t),
          ),
          const Divider(height: 1, color: AppColors.greyBorder),

          // ── List ────────────────────────────────────────────────
          Expanded(
            child: _filtered.isEmpty
                ? _EmptyState(hasFilter: _filter != null)
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 1,
                      indent: 56,
                      color: AppColors.greyBorder,
                    ),
                    itemBuilder: (context, i) {
                      final item = _filtered[i];
                      return _FeedTile(
                        key: ValueKey(item.id),
                        item: item,
                        onTap: () => _markRead(item.id),
                        onDelete: () => _delete(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  List<NotificationItem> _mockData() {
    final now = DateTime.now();
    return [
      NotificationItem(
        id: '1',
        title: 'Nhắc nhở: Họp nhóm dự án',
        body: 'Cuộc họp bắt đầu sau 30 phút. Đừng quên chuẩn bị báo cáo!',
        createdAt: now.subtract(const Duration(minutes: 25)),
        type: NotificationType.reminder,
      ),
      NotificationItem(
        id: '2',
        title: 'Deadline sắp đến',
        body: 'Task "Thiết kế UI màn hình chính" đến hạn vào ngày mai.',
        createdAt: now.subtract(const Duration(hours: 2)),
        type: NotificationType.deadline,
      ),
      NotificationItem(
        id: '3',
        title: 'Task được cập nhật',
        body: 'An đã cập nhật trạng thái task "Review code" thành Hoàn thành.',
        createdAt: now.subtract(const Duration(hours: 5)),
        type: NotificationType.update,
        isRead: true,
      ),
      NotificationItem(
        id: '4',
        title: 'Chào mừng bạn!',
        body: 'Tài khoản của bạn đã được kích hoạt thành công.',
        createdAt: now.subtract(const Duration(days: 1)),
        type: NotificationType.system,
        isRead: true,
      ),
      NotificationItem(
        id: '5',
        title: 'Nhắc nhở: Stand-up meeting',
        body: 'Daily stand-up lúc 9:00 sáng. Chuẩn bị update tiến độ.',
        createdAt: now.subtract(const Duration(days: 2)),
        type: NotificationType.reminder,
        isRead: true,
      ),
      NotificationItem(
        id: '6',
        title: 'Deadline: Nộp báo cáo tháng',
        body: 'Báo cáo tháng 3 cần nộp trước 17:00 hôm nay.',
        createdAt: now.subtract(const Duration(days: 3)),
        type: NotificationType.deadline,
        isRead: true,
      ),
    ];
  }
}

// ── Filter bar ────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final NotificationType? selected;
  final void Function(NotificationType?) onSelect;

  const _FilterBar({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const types = [
      (null, 'Tất cả', Icons.all_inbox_rounded),
      (NotificationType.reminder, 'Nhắc nhở', Icons.alarm_rounded),
      (NotificationType.deadline, 'Deadline', Icons.flag_rounded),
      (NotificationType.update, 'Cập nhật', Icons.sync_rounded),
      (NotificationType.system, 'Hệ thống', Icons.info_outline_rounded),
    ];

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: types.map((entry) {
          final (type, label, icon) = entry;
          final isActive = selected == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primary
                      : AppColors.greyLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 14,
                      color: isActive ? Colors.white : AppColors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isActive ? Colors.white : AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Feed tile with swipe-to-delete ───────────────────────────────

class _FeedTile extends StatelessWidget {
  final NotificationItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _FeedTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _typeStyle(item.type);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.red.withOpacity(0.1),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => onDelete(),
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: item.isRead
              ? Colors.white
              : AppColors.primary.withOpacity(0.04),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type icon
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _timeAgo(item.createdAt),
                      style: TextStyle(fontSize: 11, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays == 1) return 'Hôm qua';
    return '${diff.inDays} ngày trước';
  }

  (IconData, Color) _typeStyle(NotificationType type) => switch (type) {
        NotificationType.reminder => (Icons.alarm_rounded, AppColors.primary),
        NotificationType.deadline => (Icons.flag_rounded, Colors.red),
        NotificationType.update => (Icons.sync_rounded, Colors.green),
        NotificationType.system => (Icons.info_outline_rounded, Colors.orange),
      };
}

// ── Empty state ───────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasFilter
                ? Icons.filter_list_off_rounded
                : Icons.notifications_off_outlined,
            size: 52,
            color: AppColors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            hasFilter
                ? 'Không có thông báo loại này'
                : 'Không có thông báo nào',
            style: TextStyle(color: AppColors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
