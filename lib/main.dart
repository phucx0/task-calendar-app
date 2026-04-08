import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:task_calendar/controllers/task_controller.dart';
import 'package:task_calendar/controllers/task_list_controller.dart';
import 'package:task_calendar/models/task.dart';
import 'package:task_calendar/models/task_list.dart';
import 'package:task_calendar/screens/main_screen.dart';
import 'package:task_calendar/services/migration_service.dart';

import 'screens/onboarding_screen.dart';
import 'services/local_storage_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1. Hive: init + register adapters + mở boxes ──────────────────────
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter()); // generated: task.g.dart
  Hive.registerAdapter(TaskListAdapter()); // generated: task_list.g.dart

  await Future.wait([
    Hive.openBox<Task>(HiveBoxes.tasks),
    Hive.openBox<TaskList>(HiveBoxes.taskLists),
  ]);

  // ── 2. Migration: SharedPreferences → Hive (chạy 1 lần duy nhất) ─────
  await MigrationService().runIfNeeded();

  // ── 3. Notification init ──────────────────────────────────────────────
  await NotificationService().init();

  // ── 4. Onboarding flag ────────────────────────────────────────────────
  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
  if (!seenOnboarding) {
    await prefs.setBool('seen_onboarding', true);
  }

  // ── 5. Supabase ───────────────────────────────────────────────────────
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL'); 
  const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseKey);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskController()),
        ChangeNotifierProxyProvider<TaskController, TaskListController>(
          create: (context) =>
              TaskListController(context.read<TaskController>()),
          update: (context, taskController, previous) {
            previous!.taskController = taskController;
            return previous;
          },
        ),
      ],
      child: MyApp(showOnboarding: !seenOnboarding),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool showOnboarding;
  const MyApp({super.key, this.showOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quản lý công việc',
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: showOnboarding ? const OnboardingScreen() : const MainScreen(),
    );
  }
}
