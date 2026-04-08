# Task Calendar

A cross-platform mobile task management application built with Flutter. Task Calendar helps users organize their daily responsibilities through a clean interface, structured task lists, a monthly calendar view, and AI-powered voice input.

---

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Data Models](#data-models)
- [Services](#services)
- [State Management](#state-management)
- [Getting Started](#getting-started)
- [Dependencies](#dependencies)

---

## Overview

Task Calendar is a Flutter application targeting Android and iOS. It provides a structured approach to task management with support for multiple named lists, date-based filtering, calendar visualization, push notifications, and voice-to-task creation powered by an AI backend via Supabase Edge Functions.

The app uses Hive as its primary local database, with a one-time migration path from a legacy SharedPreferences-based storage system.

---

## Features

### Task Management

- Create, edit, and delete tasks with a title, due date, optional note, and priority level.
- Toggle task completion status.
- Hide or archive tasks without deleting them.
- Assign tasks to named, color-coded lists.
- Filter tasks by time range: Today, Future, Past, or All.

### Task Lists

- Create and manage multiple task lists, each with a custom name and color.
- View per-list task counts and completion statistics.
- Delete an entire list and all of its associated tasks in a single operation.
- Sort and filter lists by various criteria with a dedicated filter and sort interface.

### Calendar View

- Navigate a monthly calendar with day-by-day task visibility.
- Select any day to see tasks due on that date.
- Inline task editing and completion toggling from the calendar view.

### Voice Input with AI Processing

- Record a spoken description of a task using the device microphone.
- The spoken text is sent to a Supabase Edge Function (`quick-processor`) that uses an AI model to extract the task title, due date, optional note, and the most appropriate task list.
- A preview of the parsed result is shown before the task is saved, allowing the user to confirm or adjust the list assignment.

### Smart Notifications

- Per-task reminders scheduled at the task's due date and time.
- Daily morning summary notification listing tasks due today.
- Daily evening recap showing the number of completed tasks.
- Overdue task reminder for pending tasks from previous days.
- New-day motivation notification at the start of each day.
- Smart notifications use a 3-second debounce to batch reschedule operations and avoid redundant writes.
- Smart notifications can be enabled or disabled from the Settings screen.

### Profile and Statistics

- Overview screen showing total, completed, pending, and overdue task counts.
- Completion rate displayed as a visual progress indicator.
- Summary of lists with task counts per list.

### Onboarding

- A three-slide animated onboarding flow shown on first launch.
- The onboarding state is persisted via SharedPreferences so it is only shown once.

---

## Architecture

The application follows a Provider-based reactive architecture:

- **Models** define the data structures (`Task`, `TaskList`) and are annotated for Hive serialization.
- **Services** handle all side effects: local storage reads and writes, notification scheduling, AI API calls, and data migration.
- **Controllers** (`TaskController`, `TaskListController`) sit between the UI and the services. They maintain in-memory caches of Hive data and expose reactive state via `ChangeNotifier`. Each controller operation writes only the affected record to Hive rather than reserializing the entire collection.
- **Screens and Widgets** consume controllers through `Consumer` and `context.read`, and are otherwise stateless or minimally stateful.

---

## Project Structure

```
lib/
  main.dart                          Application entry point
  enums/
    task_filter_type.dart            Enum: today / future / past / all / list
  models/
    task.dart                        Task model with Hive annotations
    task.g.dart                      Generated Hive adapter for Task
    task_list.dart                   TaskList model with Hive annotations
    task_list.g.dart                 Generated Hive adapter for TaskList
  controllers/
    task_controller.dart             Manages task CRUD and in-memory cache
    task_list_controller.dart        Manages task list CRUD and in-memory cache
  services/
    local_storage_service.dart       Hive read/write abstraction
    notification_service.dart        Per-task and smart notification scheduling
    ai_service.dart                  Voice text parsing via Supabase Edge Function
    migration_service.dart           One-time migration from SharedPreferences to Hive
  screens/
    main_screen.dart                 Root scaffold with bottom navigation
    home_screen.dart                 Task list with filter chips and progress card
    calendar_screen.dart             Monthly calendar with day-level task view
    lists_screen.dart                Task list management screen
    profile_screen.dart              User statistics and settings navigation
    settings_screen.dart             Smart notification toggle
    onboarding_screen.dart           Animated first-launch onboarding flow
  widgets/
    app_colors.dart                  Centralized color constants
    bottom_nav_bar.dart              Animated bottom navigation bar
    custom_date_picker.dart          Custom date and time picker widget
    calendar/                        Calendar card, day label, empty day widgets
    common/                          Shared widgets: task card, app bar, delete dialog
    home/                            Home screen sub-widgets: app bar, filter chips, progress card
    lists/                           List screen sub-widgets: filter bar, sort sheet, tab bar
    notification/                    Notification bell, feed, panel, toast widgets
    onboarding/                      Onboarding background, pages, and slide content
    profile/                         Profile avatar, stats, lists summary widgets
    task/                            Task form dialog, voice sheet, date picker field, priority menu
```

---

## Data Models

### Task

| Field      | Type       | Description                                  |
| ---------- | ---------- | -------------------------------------------- |
| `id`       | `String`   | UUID v4, generated automatically on creation |
| `title`    | `String`   | Task title                                   |
| `date`     | `DateTime` | Due date                                     |
| `isDone`   | `bool`     | Completion status                            |
| `isHidden` | `bool`     | Hidden/archived status                       |
| `note`     | `String?`  | Optional additional notes                    |
| `priority` | `int?`     | Optional priority level                      |
| `listId`   | `String`   | ID of the parent TaskList                    |

### TaskList

| Field        | Type       | Description                                  |
| ------------ | ---------- | -------------------------------------------- |
| `id`         | `String`   | UUID v4, generated automatically on creation |
| `title`      | `String`   | List name                                    |
| `date`       | `DateTime` | Creation date                                |
| `colorValue` | `int`      | ARGB integer value of the list color         |

Both models include `toJson` / `fromJson` methods for the migration path and the AI service response parsing.

---

## Services

### LocalStorageService

Wraps the Hive boxes for `Task` and `TaskList`. All operations are per-record (`saveTask`, `deleteTask`) rather than full-collection rewrites, which makes writes significantly faster as the task count grows. Batch operations (`saveAllTasks`, `deleteTasksByIds`) are provided for use during migration and list deletion.

### NotificationService

A singleton that manages two categories of notifications:

- **Task notifications**: scheduled individually at each task's due date using `flutter_local_notifications` with timezone support via `flutter_timezone`.
- **Smart notifications**: four recurring daily notifications (morning summary, evening recap, overdue reminder, new-day motivation) that are rescheduled in response to task changes. A 3-second debounce prevents excessive rescheduling during bulk operations.

Smart notification preferences are persisted via SharedPreferences and can be toggled from the Settings screen.

### AiService

Sends the spoken text captured by the voice input widget to the Supabase Edge Function `quick-processor` along with the current date/time and the user's list definitions. The function returns a structured JSON object containing the parsed task title, date, optional note, and a suggested list ID. The service validates the returned list ID against the user's actual lists before returning the result. Requests time out after 15 seconds.

### MigrationService

Runs once on first launch after an upgrade from the legacy SharedPreferences storage format. It reads task and list data serialized as JSON strings under the keys `tasks_data` and `list_task_data`, deserializes them into model objects, writes them to Hive, removes the old keys, and sets a `hive_migrated_v1` flag. Migration failures are caught and logged without crashing the application.

---

## State Management

The app uses the `provider` package with two `ChangeNotifier`-based controllers:

- `TaskController` is created at the root of the widget tree. It loads all tasks from Hive into memory on construction and exposes computed views of the task list (today's tasks, future tasks, past tasks, tasks by list, hidden tasks, done tasks).
- `TaskListController` depends on `TaskController` and is wired through `ChangeNotifierProxyProvider` so it receives updated task counts whenever tasks change.

All UI interactions call methods on these controllers, which update the in-memory state, call `notifyListeners()`, and then asynchronously persist to Hive and reschedule notifications.

---

## Getting Started

### Prerequisites

- Flutter SDK 3.x or later
- Dart 3.x
- Android SDK or Xcode (for iOS builds)
- A Supabase project with the `quick-processor` Edge Function deployed

### Setup

1. Clone the repository.

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run code generation for Hive adapters:

   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Run the application with your Supabase credentials passed as compile-time environment variables:

   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=your_supabase_url \
     --dart-define=SUPABASE_KEY=your_supabase_anon_key
   ```

   For a release build:
   ```bash
   flutter build apk \
     --dart-define=SUPABASE_URL=your_supabase_url \
     --dart-define=SUPABASE_KEY=your_supabase_anon_key
   ```

   The values are read in `lib/main.dart` via:
   ```dart
   const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
   const supabaseKey = String.fromEnvironment('SUPABASE_KEY');
   ```

### Android Notification Permissions

The notification service requests exact alarm permissions on Android 12 and later. Ensure the following is present in `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

---

## Dependencies

| Package                       | Purpose                                               |
| ----------------------------- | ----------------------------------------------------- |
| `hive` / `hive_flutter`       | Local database for tasks and lists                    |
| `provider`                    | Reactive state management                             |
| `supabase_flutter`            | Backend client for AI Edge Function calls             |
| `flutter_local_notifications` | Scheduling push notifications                         |
| `flutter_timezone`            | Resolving the device timezone for notification times  |
| `timezone`                    | Timezone-aware date calculations                      |
| `shared_preferences`          | Persisting onboarding state and notification settings |
| `speech_to_text`              | Device microphone access for voice input              |
| `uuid`                        | Generating unique IDs for tasks and lists             |
| `flutter_svg`                 | Rendering SVG assets in the UI                        |
| `build_runner`                | Code generation (dev dependency)                      |
| `hive_generator`              | Generating Hive type adapters (dev dependency)        |
