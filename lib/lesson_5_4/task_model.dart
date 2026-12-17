// lib\lesson_5_4\task_model.dart

import 'dart:async';
import 'dart:convert';

part 'task_codec.dart';

const int _schemaVersion = 1;

class TaskItem {
  final int id;
  final String title;
  final TaskPriority priority;
  final bool isDone;
  final DateTime createdAt;

  const TaskItem({
    required this.id,
    required this.title,
    required this.priority,
    required this.isDone,
    required this.createdAt,
  });

  factory TaskItem.fromJson(Map<String, Object?> json) {
    if (json case {
      'id': final int id,
      'title': final String title,
      'priority': final String rawPriority,
      'isDone': final bool isDone,
      'createdAt': final String rawCreatedAt,
    }) {
      final priority = TaskPriority.values.asNameMap()[rawPriority];
      final createdAt = DateTime.tryParse(rawCreatedAt);

      if (priority == null || createdAt == null) {
        throw FormatException('Định dạng json không hợp lệ');
      } else if (id <= 0) {
        throw FormatException('ID phải lớn hơn 0');
      } else if (title.trim().isEmpty) {
        throw FormatException('Title không được phép để trống');
      }

      return TaskItem(
        id: id,
        title: title,
        priority: priority,
        isDone: isDone,
        createdAt: createdAt,
      );
    }
    throw FormatException('Định dạng json không hợp lệ');
  }

  @override
  int get hashCode => Object.hash(id, title, priority, isDone, createdAt);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is TaskItem &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            priority == other.priority &&
            isDone == other.isDone &&
            createdAt == other.createdAt);
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'priority': priority.name,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

enum TaskPriority { low, medium, high }
