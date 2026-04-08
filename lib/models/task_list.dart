import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'task_list.g.dart';

@HiveType(typeId: 1)
class TaskList extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  DateTime date;

  @HiveField(3)
  int colorValue;

  // UI dùng cái này
  Color get color => Color(colorValue);
  set color(Color c) => colorValue = c.toARGB32();

  // ✅ Constructor duy nhất
  TaskList({
    String? id,
    required this.title,
    required this.date,
    required this.colorValue,
  }) : id = id ?? const Uuid().v4();

  // 👉 helper cho UI
  factory TaskList.create({
    String? id,
    required String title,
    required DateTime date,
    required Color color,
  }) {
    return TaskList(
      id: id,
      title: title,
      date: date,
      colorValue: color.toARGB32(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date.toIso8601String(),
    'color': colorValue,
  };

  factory TaskList.fromJson(Map<String, dynamic> json) => TaskList(
    id: json['id'] as String,
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    colorValue: json['color'] as int,
  );
}