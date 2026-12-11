// lib\lesson_5_2.dart

// Tasks:
//
// 1. async* / yield Generator, Pipeline Operators & await for:
//   - Write `Stream<int> countdownStream(int from) async*`:
//     * Loop from `from` down to `1`, waiting 100ms (`Future.delayed`) each step, then `yield i;`.
//     * Wrap the loop in `try { ... } finally { print('  [countdownStream] Stream cleaned up!'); }`
//       to observe automatic cleanup when the stream finishes or is stopped early.
//   - In `run()`:
//     * Build a pipeline from `countdownStream(6)`, filter even numbers (`.where`),
//       map to `'Remaining $n seconds...'` (`.map`), and take only the first 2 values (`.take(2)`).
//     * Use `await for` to print these values and observe whether `[countdownStream] Stream cleaned up!`
//       runs immediately after receiving 2 values (without counting down to 1).
//
// 2. Single-Subscription vs Broadcast StreamController & StreamSubscription:
//   - Test Single-Subscription: create `final singleController = StreamController<int>();`,
//     call `singleController.stream.listen((_) {});` once, then attempt a second `.listen((_) {})`
//     wrapped in `try / on StateError catch (e)` to print the StateError, then `await singleController.close();`.
//   - Test Broadcast + `cancel()`:
//     * Create `final newsController = StreamController<String>.broadcast();`.
//     * Register 2 listeners `subA` and `subB` (each prints prefix `[Sub A]` / `[Sub B]`,
//       plus an `onDone` callback printing a closed message).
//     * Push 2 messages: `newsController.add('Breaking News #1')` and `newsController.add('Breaking News #2')`.
//     * Wait 1 Event Loop tick (`await Future<void>.delayed(Duration.zero);`) so both A and B receive
//       the first 2 messages, then call `await subA.cancel();`.
//     * Push `newsController.add('Breaking News #3 (B only)')`, wait 1 tick, then call
//       `await newsController.close();` (observe `subB` receives #3 and triggers `onDone`, while `subA` stays silent).
//
// 3. Build a Flutter Cubit-style Mini Reactive Store (CounterStore with StreamController.broadcast() + .distinct()):
//   - Build `class CounterStore`:
//     * Hold `int _value = 0;` and `final _controller = StreamController<int>.broadcast();`.
//     * Getter `int get value => _value;`.
//     * Getter `Stream<int> get stream => _controller.stream.distinct();`
//       (only emits when the value actually changes compared to the previous emitted value).
//     * Method `void setValue(int next)`: if `_controller.isClosed` return; if `next < 0` call
//       `_controller.addError(ArgumentError('Value cannot be negative: $next'));`;
//       otherwise assign `_value = next` and call `_controller.add(_value)`.
//     * Method `Future<void> dispose() => _controller.close();`.
//   - In `run()`:
//     * Instantiate `final store = CounterStore();`, register `.listen(...)` with data, `onError`, and `onDone` handlers.
//     * Call `setValue` sequentially with: `1`, `1` (duplicate — blocked by `.distinct()`),
//       `2`, `-5` (hits `onError` without killing the listener),
//       `2` (duplicate of previous valid value — verifies `.distinct()` still remembers `2`!), `3`.
//     * Wait 1 Event Loop tick, then call `await store.dispose();` to close the store cleanly.

import 'dart:async';

Future<void> run() async {
  final pipeline = countdownStream(6)
      .where((x) => x.isEven)
      .map((x) => 'Còn $x giây...')
      .take(2);

  await for (final x in pipeline) {
    print(x);
  }
  //
  print('');
  final singleController = StreamController<int>();

  singleController.stream.listen((_) {});

  try {
    singleController.stream.listen((_) {});
  } on StateError catch (e) {
    print(e);
  } finally {
    await singleController.close();
  }
  //
  print('');
  final newsController = StreamController<String>.broadcast();

  final subA = newsController.stream.listen(
    (data) => print('[Sub A] $data'),
    onDone: () => print('[Sub A] Stream đã đóng!'),
  );
  final _ = newsController.stream.listen(
    (data) => print('[Sub B] $data'),
    onDone: () => print('[Sub B] Stream đã đóng!'),
  );

  newsController.add('Tin nóng #1');
  newsController.add('Tin nóng #2');

  await Future<void>.delayed(Duration.zero);

  await subA.cancel();

  newsController.add('Tin nóng #3 (chỉ B nhận)');

  await Future<void>.delayed(Duration.zero);

  await newsController.close();

  //
  print('');
  final store = CounterStore();
  final _ = store.stream.listen(
    (data) => print('Dữ liệu: $data'),
    onError: (Object error, StackTrace st) => print('Lỗi: $error'),
    onDone: () => print('Stream đã đóng!'),
    cancelOnError: false,
  );

  store.setValue(1);
  store.setValue(1);
  store.setValue(2);
  store.setValue(-5);
  store.setValue(2);
  store.setValue(3);

  await Future<void>.delayed(Duration.zero);
  await store.dispose();
}

Stream<int> countdownStream(int from) async* {
  try {
    for (var i = from; i >= 1; i--) {
      await Future.delayed(const Duration(milliseconds: 100));
      yield i;
    }
  } finally {
    print('  [countdownStream] Đã dọn dẹp luồng!');
  }
}

class CounterStore {
  int _value = 0;
  final _controller = StreamController<int>.broadcast();

  Stream<int> get stream => _controller.stream.distinct();

  int get value => _value;

  Future<void> dispose() => _controller.close();

  void setValue(int next) {
    if (_controller.isClosed) {
      return;
    }
    if (next < 0) {
      _controller.addError(ArgumentError('Giá trị không được âm: $next'));
    } else {
      _value = next;
      _controller.add(_value);
    }
  }
}
