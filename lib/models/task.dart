import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  bool isHidden;

  @HiveField(4)
  bool isDone;

  @HiveField(5)
  String? note;

  @HiveField(6)
  int? priority;

  @HiveField(7)
  String listId;

  Task({
    String? id,
    required this.title,
    required this.date,
    this.isDone = false,
    this.isHidden = false,
    this.note,
    this.priority,
    required this.listId,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'isDone': isDone,
    'isHidden': isHidden,
    'note': note,
    'priority': priority,
    'listId': listId,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    isDone: json['isDone'] as bool? ?? false,
    isHidden: json['isHidden'] as bool? ?? false,
    note: json['note'] as String?,
    priority: json['priority'] as int?,
    listId: json['listId'] as String,
  );
}