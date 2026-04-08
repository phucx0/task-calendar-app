import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_calendar/widgets/app_colors.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/task.dart';

// ─── Notification ID constants ────────────────────────────────────────────────
// Task reminder:        task.id.hashCode  (per-task, dynamic)
// Daily morning:        9001
// Daily evening:        9002
// Overdue reminder:     9003
// New day motivation:   9004

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ── Smart notification debounce ───────────────────────────────────────────
  // Tránh reschedule toàn bộ smart notifications mỗi lần thay đổi 1 task.
  // Smart notifications chỉ thực sự cần update khi:
  //   - App khởi động
  //   - Số lượng task thay đổi (thêm/xóa)
  //   - isDone thay đổi (ảnh hưởng đến thống kê buổi tối)
  // Dùng debounce 3 giây để gộp nhiều thay đổi liên tiếp thành 1 lần reschedule.
  DateTime? _lastSmartSchedule;
  static const _smartDebounceSeconds = 3;

  // ── Channels ─────────────────────────────────────────────────────────────

  static const _taskChannel = AndroidNotificationChannel(
    'task_channel',
    'Nhắc nhở công việc',
    description: 'Thông báo khi đến lịch công việc',
    importance: Importance.high,
  );

  static const _smartChannel = AndroidNotificationChannel(
    'smart_channel',
    'Thông báo thông minh',
    description: 'Nhắc nhở hàng ngày và tổng kết',
    importance: Importance.defaultImportance,
  );

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> init() async {
    tz.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    const androidSettings =
        AndroidInitializationSettings('ic_launcher_foreground');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_taskChannel);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_smartChannel);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  // ── Task reminder (exact time) ────────────────────────────────────────────

  Future<void> scheduleTaskNotification(Task task) async {
    final scheduledTime = tz.TZDateTime.from(task.date, tz.local);
    if (scheduledTime.isBefore(tz.TZDateTime.now(tz.local))) return;

    await _plugin.zonedSchedule(
      id: task.id.hashCode,
      title: '⏰ Đến giờ rồi bạn ơi!',
      body: '"${task.title}" đang chờ bạn xử lý nè 👀',
      scheduledDate: scheduledTime,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _taskChannel.id,
          _taskChannel.name,
          channelDescription: _taskChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(
            task.note?.isNotEmpty == true
                ? '📝 ${task.note}'
                : '"${task.title}" đang chờ bạn xử lý nè 👀',
            summaryText: 'Nhắc việc',
          ),
          playSound: true,
          color: AppColors.primary,
          icon: 'ic_launcher_foreground',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelTaskNotification(Task task) async {
    await _plugin.cancel(id: task.id.hashCode);
  }

  // ── Schedule smart notifications với debounce ─────────────────────────────
  //
  // [forceReschedule] = true khi app khởi động (bỏ qua debounce).
  // Mặc định false — các thay đổi task trong phiên sẽ được debounce 3 giây.

  Future<void> scheduleSmartNotifications(
    List<Task> tasks, {
    bool forceReschedule = false,
  }) async {
    final now = DateTime.now();

    // Kiểm tra debounce: nếu vừa reschedule trong vòng N giây thì bỏ qua
    if (!forceReschedule && _lastSmartSchedule != null) {
      final diff = now.difference(_lastSmartSchedule!).inSeconds;
      if (diff < _smartDebounceSeconds) return;
    }

    _lastSmartSchedule = now;

    // Cancel 4 smart IDs trước khi reschedule
    await Future.wait([
      _plugin.cancel(id: 9001),
      _plugin.cancel(id: 9002),
      _plugin.cancel(id: 9003),
      _plugin.cancel(id: 9004),
    ]);

    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('smart_notifications_enabled') ?? true;
    if (!enabled) return;

    final tzNow = tz.TZDateTime.now(tz.local);

    final todayTasks = tasks.where((t) {
      final d = t.date;
      return d.year == tzNow.year &&
          d.month == tzNow.month &&
          d.day == tzNow.day;
    }).toList();

    final overdueTasks = tasks.where((t) {
      return !t.isDone &&
          t.date.isBefore(tzNow.toLocal()) &&
          !(t.date.year == tzNow.year &&
              t.date.month == tzNow.month &&
              t.date.day == tzNow.day);
    }).toList();

    final tomorrowTasks = tasks.where((t) {
      final tomorrow = tzNow.add(const Duration(days: 1));
      return t.date.year == tomorrow.year &&
          t.date.month == tomorrow.month &&
          t.date.day == tomorrow.day;
    }).toList();

    // Chạy song song 3 schedule
    await Future.wait([
      _scheduleMorningNotification(tzNow, todayTasks, overdueTasks),
      if (overdueTasks.isNotEmpty)
        _scheduleOverdueNotification(tzNow, overdueTasks),
      _scheduleEveningNotification(tzNow, todayTasks, tomorrowTasks),
    ]);
  }

  // ── Morning 7:30 ──────────────────────────────────────────────────────────

  Future<void> _scheduleMorningNotification(
    tz.TZDateTime now,
    List<Task> todayTasks,
    List<Task> overdueTasks,
  ) async {
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 7, 30);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final total = todayTasks.length;
    final overdueCount = overdueTasks.length;

    String title;
    String body;

    if (total == 0 && overdueCount == 0) {
      title = '🌅 Ngày mới bắt đầu rồi!';
      body =
          'Hôm nay chưa có việc gì. Add task vào đi, đừng để ngày trôi qua phí bạn ơi~';
    } else if (total == 0 && overdueCount > 0) {
      title = '👀 Ơ kìa, còn $overdueCount việc từ hôm trước kìa!';
      body =
          'Hôm nay chưa có task mới, nhưng đống việc cũ vẫn đang chờ đó nha. Clear nó đi cho nhẹ đầu!';
    } else if (overdueCount > 0) {
      title = '🔥 Alo $total việc hôm nay + $overdueCount việc cũ đang chờ!';
      body =
          'Busy day đây! Ưu tiên dọn hàng tồn trước nha, đừng để nó cộng thêm nữa 😅';
    } else if (total == 1) {
      title = '☀️ Good morning! Chỉ có 1 việc thôi~';
      body = '"${todayTasks.first.title}" — Easy day, xử đẹp rồi chill thôi!';
    } else if (total <= 3) {
      title = '✨ $total việc cần làm hôm nay!';
      body =
          'Không nhiều lắm đâu, tập trung một chút là xong ngay thôi. You got this! 💪';
    } else {
      title = '💼 Hôm nay có $total việc đang chờ bạn!';
      body =
          'Full schedule hôm nay rồi đó! Làm từng việc một, đừng stress nha~';
    }

    await _plugin.zonedSchedule(
      id: 9001,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: _smartDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Overdue 12:00 ─────────────────────────────────────────────────────────

  Future<void> _scheduleOverdueNotification(
    tz.TZDateTime now,
    List<Task> overdueTasks,
  ) async {
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 12, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final count = overdueTasks.length;

    final titles = [
      '👻 $count việc từ hôm trước vẫn đang... tồn tại đó!',
      '🫠 Ơ $count việc quá hạn kìa, không xử à?',
      '💀 $count việc đang chờ bạn từ dạo nào rồi!',
    ];
    final bodies = [
      'Không giải quyết thì nó cũng không tự biến mất đâu nha bạn ơi 😅',
      'Tranh thủ buổi trưa clear bớt đi, đừng để tồn đống~',
      'Reminder thân thiện: việc cũ vẫn đang ngồi đó nhìn bạn đó 👀',
    ];

    final idx = now.millisecond % 3;

    await _plugin.zonedSchedule(
      id: 9003,
      title: titles[idx],
      body: bodies[idx],
      scheduledDate: scheduled,
      notificationDetails: _smartDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Evening 20:00 ─────────────────────────────────────────────────────────

  Future<void> _scheduleEveningNotification(
    tz.TZDateTime now,
    List<Task> todayTasks,
    List<Task> tomorrowTasks,
  ) async {
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 20, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final done = todayTasks.where((t) => t.isDone).length;
    final total = todayTasks.length;
    final remaining = total - done;
    final tomorrowCount = tomorrowTasks.length;

    String title;
    String body;

    if (total == 0) {
      title = '🌙 Ngày hôm nay thế nào?';
      body = tomorrowCount > 0
          ? 'Không có task hôm nay, nhưng ngày mai có $tomorrowCount việc đang chờ. Chuẩn bị tinh thần nha!'
          : 'Ngày rảnh rang. Nếu có việc cần làm ngày mai, add vào để sáng không bị quên nha~';
    } else if (remaining == 0) {
      title = '🎉 Done hết rồi! Bạn quá xịn luôn!';
      body = tomorrowCount > 0
          ? 'Đã xử lý xong $done/$total việc hôm nay! Ngày mai còn $tomorrowCount việc, nhưng lo gì — bạn đỉnh lắm rồi 😎'
          : 'Đã xử lý xong $done/$done việc hôm nay! Xứng đáng được nghỉ ngơi rồi đó. Chill thôi! 🛋️';
    } else if (remaining == 1) {
      title = '⚡ Còn 1 việc nữa thôi, xử luôn đi!';
      body =
          'Đã làm được $done/$total việc rồi đó! Cố thêm chút xíu cho trọn vẹn ngày nha~';
    } else {
      title = '🌙 Tổng kết ngày: $done/$total việc done';
      body = remaining > 0
          ? 'Còn $remaining việc chưa xong. Nếu không kịp hôm nay thì đừng quên xử lý sớm ngày mai nha!'
          : 'Ổn áp đó! Nghỉ ngơi xứng đáng nha bạn ơi~';
    }

    await _plugin.zonedSchedule(
      id: 9002,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: _smartDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Toggle smart notifications on/off ─────────────────────────────────────

  Future<void> setSmartNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('smart_notifications_enabled', enabled);
    if (!enabled) {
      await Future.wait([
        _plugin.cancel(id: 9001),
        _plugin.cancel(id: 9002),
        _plugin.cancel(id: 9003),
        _plugin.cancel(id: 9004),
      ]);
    }
  }

  Future<bool> isSmartNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('smart_notifications_enabled') ?? true;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  NotificationDetails _smartDetails() {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _smartChannel.id,
        _smartChannel.name,
        channelDescription: _smartChannel.description,
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        color: AppColors.primary,
        icon: 'ic_launcher_foreground',
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
    );
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
