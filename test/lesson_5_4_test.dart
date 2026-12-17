// test\lesson_5_4_test.dart

import 'package:hello_world/lesson_5_4/lesson_5_4.dart';
import 'package:test/test.dart';

void main() {
  group('TaskItem JSON & Equality', () {
    late TaskItem sampleTask;

    setUp(() {
      sampleTask = TaskItem(
        id: 1,
        title: 'Thở',
        priority: TaskPriority.high,
        isDone: false,
        createdAt: DateTime.utc(2026, 12, 12, 8, 30),
      );
    });

    test('fromJson(toJson) round-trip preserves TaskItem', () {
      expect(TaskItem.fromJson(sampleTask.toJson()), equals(sampleTask));
    });

    test('throws FormatException when id <= 0', () {
      expect(
        () => TaskItem.fromJson({
          'id': 0,
          'title': 'Thở',
          'priority': 'high',
          'isDone': false,
          'createdAt': '2026-12-12T20:30:00.000Z',
        }),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            'ID phải lớn hơn 0',
          ),
        ),
      );
    });

    test('throws FormatException when priority is invalid', () {
      expect(
        () => TaskItem.fromJson({
          'id': 1,
          'title': 'Thở',
          'priority': 'none',
          'isDone': false,
          'createdAt': '2026-12-12T20:30:00.000Z',
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('TaskCodec', () {
    test('encodePretty and decodeList round-trip preserves task list', () {
      final tasks = <TaskItem>[
        TaskItem(
          id: 1,
          title: 'Đi ngủ',
          priority: .high,
          isDone: true,
          createdAt: DateTime.utc(2026, 12, 12, 8, 30),
        ),
        TaskItem(
          id: 2,
          title: 'Thức dậy chuẩn bị đi ngủ tiếp',
          priority: .low,
          isDone: false,
          createdAt: DateTime.utc(2026, 12, 12, 20, 30),
        ),
      ];

      final tasksString = TaskCodec.encodePretty(tasks);
      final decodedTasks = TaskCodec.decodeList(tasksString);

      expect(decodedTasks, hasLength(2));
      expect(decodedTasks, equals(tasks));
    });

    test('decodeList throws FormatException for malformed JSON', () {
      expect(
        () => TaskCodec.decodeList('{bad json'),
        throwsA(isA<FormatException>()),
      );
    });

    test('decodeList throws FormatException for unsupported schemaVersion', () {
      expect(
        () => TaskCodec.decodeList('{"schemaVersion": 99, "tasks": []}'),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Async & Stream Matchers', () {
    final tasks = <TaskItem>[
      TaskItem(
        id: 1,
        title: 'Đi ngủ',
        priority: .high,
        isDone: true,
        createdAt: DateTime.utc(2026, 12, 12, 8, 30),
      ),
      TaskItem(
        id: 2,
        title: 'Thức dậy chuẩn bị đi ngủ tiếp',
        priority: .low,
        isDone: false,
        createdAt: DateTime.utc(2026, 12, 12, 20, 30),
      ),
    ];

    test('loadTaskAsync completes with the given task', () async {
      await expectLater(
        loadTaskAsync(tasks.first),
        completion(equals(tasks.first)),
      );
    });

    test(
      'highPriorityTitles emits only high priority task titles and closes',
      () async {
        await expectLater(
          highPriorityTitles(tasks),
          emitsInOrder(['Đi ngủ', emitsDone]),
        );
      },
    );
  });
}
