import 'package:flutter/material.dart';
import 'package:task_calendar/widgets/app_colors.dart';
import 'notification_item.dart';
import 'notification_panel.dart';

class NotificationBell extends StatefulWidget {
  /// Truyền vào list notification từ ngoài, hoặc để null để dùng mock data
  final List<NotificationItem>? notifications;

  const NotificationBell({super.key, this.notifications});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with SingleTickerProviderStateMixin {
  late List<NotificationItem> _notifications;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _notifications = widget.notifications ?? _mockData();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticOut),
    );

    // Shake nếu có unread khi mới mount
    if (_unreadCount > 0) {
      Future.delayed(const Duration(milliseconds: 600), _shake);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  int get _unreadCount => _notifications.where((n) => !n.isRead).length;

  void _shake() {
    _shakeController.forward(from: 0);
  }

  void _markAllRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  void _markRead(String id) {
    setState(() {
      final n = _notifications.firstWhere((n) => n.id == id);
      n.isRead = true;
    });
  }

  void _openPanel() {
    _shake();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NotificationPanel(
        notifications: _notifications,
        onMarkRead: _markRead,
        onMarkAllRead: _markAllRead,
      ),
    ).then((_) => setState(() {})); // refresh badge sau khi đóng
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _openPanel,
      child: AnimatedBuilder(
        animation: _shakeAnim,
        builder: (context, child) {
          final angle = (_shakeAnim.value * 2 - 1) *
              0.3 *
              (1 - _shakeAnim.value); // damping shake
          return Transform.rotate(
            angle: angle,
            child: child,
          );
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.greyLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.black,
                size: 22,
              ),
            ),
            if (_unreadCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    _unreadCount > 99 ? '99+' : '$_unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Mock data ──────────────────────────────────────────────────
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
    ];
  }
}
