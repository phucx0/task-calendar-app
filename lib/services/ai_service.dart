import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task_list.dart';

class AiTaskResult {
  final String title;
  final DateTime date;
  final String? note;
  final String listId;

  AiTaskResult({
    required this.title,
    required this.date,
    required this.listId,
    this.note,
  });
}

class AiService {
  Future<AiTaskResult> parseTaskFromVoice(
    String voiceText, {
    required List<TaskList> taskLists,
    String? defaultListId,
  }) async {
    final now = DateTime.now();
    final nowStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    // Using Gemini AI to convert text to task as Json type
    // {
    //   "title": "string",
    //   "date": "ISO 8601 datetime",
    //   "note": "string | null",
    //   "listId": "string"
    // }
    final response = await Supabase.instance.client.functions
        .invoke(
          'quick-processor',
          body: {
            'voiceText': voiceText,
            'nowStr': nowStr,
            'defaultListId': defaultListId,
            'taskLists': taskLists
                .map((l) => {'id': l.id, 'title': l.title})
                .toList(),
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.status != 200) {
      throw Exception('Lỗi server: ${response.status}');
    }

    final parsed = response.data as Map<String, dynamic>;

    if (parsed.containsKey('error')) {
      throw Exception(parsed['error']);
    }

    final fallbackId =
        defaultListId ??
        (taskLists.isNotEmpty ? taskLists.first.id : 'personal');

    final returnedId = parsed['listId'] as String? ?? fallbackId;
    final validId = taskLists.any((l) => l.id == returnedId)
        ? returnedId
        : fallbackId;

    return AiTaskResult(
      title: parsed['title'] as String,
      date: DateTime.parse(parsed['date'] as String),
      note: parsed['note'] as String?,
      listId: validId,
    );
  }
}
