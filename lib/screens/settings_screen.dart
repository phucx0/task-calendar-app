import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../widgets/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _smartNotifEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadSmartNotifSetting();
  }

  Future<void> _loadSmartNotifSetting() async {
    final enabled = await NotificationService().isSmartNotificationsEnabled();
    setState(() => _smartNotifEnabled = enabled);
  }


  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Cài đặt',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Smart notification toggle
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.notifications_active_outlined,
                          color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Thông báo thông minh',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black),
                      ),
                    ),
                    Switch(
                      value: _smartNotifEnabled,
                      activeColor: AppColors.primary,
                      onChanged: (val) async {
                        setState(() => _smartNotifEnabled = val);
                        await NotificationService().setSmartNotificationsEnabled(val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Nhắc nhở thông minh theo ngữ cảnh:',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                _NotifScheduleRow(
                  icon: '🌅',
                  time: '7:30 sáng',
                  desc: 'Tổng kết task hôm nay, nhắc việc tồn',
                ),
                const SizedBox(height: 8),
                _NotifScheduleRow(
                  icon: '☀️',
                  time: '12:00 trưa',
                  desc: 'Nhắc task quá hạn (chỉ khi có)',
                ),
                const SizedBox(height: 8),
                _NotifScheduleRow(
                  icon: '🌙',
                  time: '20:00 tối',
                  desc: 'Tổng kết ngày, xem trước ngày mai',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotifScheduleRow extends StatelessWidget {
  final String icon;
  final String time;
  final String desc;
  const _NotifScheduleRow({required this.icon, required this.time, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 14)),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(time,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black)),
        ),
        Expanded(
          child: Text(desc,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ),
      ],
    );
  }
}
