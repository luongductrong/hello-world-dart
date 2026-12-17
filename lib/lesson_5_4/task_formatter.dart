// lib\lesson_5_4\task_formatter.dart

import 'task_model.dart';

String formatTaskLine(TaskItem task) =>
    '[${task.isDone ? 'x' : ' '}] #${task.id} (${task.priority.name.toUpperCase()}) ${task.title}';

String internalDebugTag(TaskItem task) => 'DEBUG:${task.id}';
