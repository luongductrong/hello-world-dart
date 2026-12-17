// lib\lesson_5_4\task_codec.dart

part of 'task_model.dart';

class TaskCodec {
  static List<TaskItem> decodeList(String rawJson) {
    final Object? decoded = jsonDecode(rawJson);

    if (decoded case {
      'schemaVersion': _schemaVersion,
      'tasks': final List<Object?> rawItems,
    }) {
      return [
        for (final item in rawItems)
          if (item is Map<String, Object?>)
            TaskItem.fromJson(item)
          else
            throw FormatException('Định dạng json không hợp lệ'),
      ];
    }

    throw FormatException('Định dạng json không hợp lệ');
  }

  static String encodePretty(List<TaskItem> tasks) {
    final payload = {'schemaVersion': _schemaVersion, 'tasks': tasks};
    // Dùng dart:convert import ở task_model.dart
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}

Future<TaskItem> loadTaskAsync(TaskItem item) async {
  await Future.delayed(const Duration(milliseconds: 20));
  return item;
}

Stream<String> highPriorityTitles(List<TaskItem> tasks) async* {
  for (final task in tasks) {
    if (task.priority == .high) {
      yield task.title;
    }
  }
}
