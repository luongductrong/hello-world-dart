// lib\lesson_5_4_demo.dart

import 'lesson_5_4/lesson_5_4.dart' as task_lib;

void run() {
  // The name 'internalDebugTag' is being referenced through the prefix 'task_lib', but it isn't defined in any of the libraries imported using that prefix.
  // Try correcting the prefix or importing the library that defines 'internalDebugTag'. (dart undefined_prefixed_name)
  // task_lib.internalDebugTag;

  final tasks = <task_lib.TaskItem>[
    task_lib.TaskItem(
      id: 1,
      title: 'Đi ngủ',
      priority: .high,
      isDone: true,
      createdAt: DateTime.utc(2026, 12, 12, 8, 30),
    ),
    task_lib.TaskItem(
      id: 2,
      title: 'Thức dậy chuẩn bị đi ngủ tiếp',
      priority: .low,
      isDone: false,
      createdAt: DateTime.utc(2026, 12, 12, 20, 30),
    ),
  ];

  final tasksString = task_lib.TaskCodec.encodePretty(tasks);
  print(tasksString);
  print('');
  final decodedTasks = task_lib.TaskCodec.decodeList(tasksString);

  for (final task in decodedTasks) {
    print(task_lib.formatTaskLine(task));
  }
}
