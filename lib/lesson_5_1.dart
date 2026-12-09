// lib\lesson_5_1.dart

// Tasks:
//
// 1. Inspect Event Loop Priority (Sync vs Microtask vs Event Queue):
//   - Write `Future<void> demoEventLoop() async` to print the execution order of these 5 statements
//     placed in this exact order in code:
//     1) print('1. Sync - start');
//     2) Future(() => print('2. Event Queue - regular Future'));
//     3) Future.microtask(() => print('3. Microtask Queue - high priority'));
//     4) Future.delayed(Duration.zero, () => print('4. Event Queue - Delayed 0ms'));
//     5) print('5. Sync - end');
//   - Add `await Future.delayed(const Duration(milliseconds: 50));` at the end of the function
//     to ensure all tasks finish printing before moving to part 2. Observe the printed number order.
//
// 2. Measure Real Execution Time: Sequential vs Parallel using Record `.wait`:
//   - Write 3 mock API functions with different delays (using `Future.delayed`):
//     * `Future<String> fetchUserName()` (delay 300ms, returns 'Minh Anh').
//     * `Future<int> fetchCartCount()` (delay 400ms, returns 4).
//     * `Future<double> fetchWalletBalance()` (delay 200ms, returns 1250000.0).
//   - Use Dart's built-in `Stopwatch()..start()` (`sw.elapsedMilliseconds`):
//     * Run 1 (Sequential): await each function one by one, then print results + elapsed time (~900ms).
//     * Run 2 (Parallel): use
//       `final (name, count, balance) = await (fetchUserName(), fetchCartCount(), fetchWalletBalance()).wait;`
//       then print results + elapsed time (~400ms).
//
// 3. Combine Record `.wait` + `Result<T, E>` & `.timeout()`:
//   - Reuse a compact `sealed class Result<T, E>` (`Ok`, `Err`) in this file.
//   - Write `Future<Result<String, String>> fetchWithTimeout(String taskName, {required int delayMs, required int timeoutMs})`:
//     * Wrap `Future.delayed(Duration(milliseconds: delayMs), () => 'Data for $taskName').timeout(Duration(milliseconds: timeoutMs))`
//       in `try / on TimeoutException`.
//     * On success return `Ok(...)`; on timeout return `Err('Task "$taskName" timed out (${timeoutMs}ms)')`.
//   - In run(), run 2 tasks in parallel using `.wait`:
//     * `fetchWithTimeout('Profile', delayMs: 150, timeoutMs: 300)` (succeeds),
//     * `fetchWithTimeout('Promotions', delayMs: 400, timeoutMs: 200)` (times out),
//     * then destructure `(profileRes, promoRes)` and print each status using `switch`.

import 'dart:async';

Future<void> run() async {
  await demoEventLoop();
  //
  print('');
  final sw = Stopwatch();
  {
    sw.start();
    final name = await fetchUserName();
    final count = await fetchCartCount();
    final balance = await fetchWalletBalance();

    sw.stop();
    print('Username: $name - Cart count: $count - Balance: $balance');
    print('Sequential: ${sw.elapsedMilliseconds} ms');
  }
  {
    sw
      ..reset()
      ..start();
    final (name, count, balance) = await (
      fetchUserName(),
      fetchCartCount(),
      fetchWalletBalance(),
    ).wait;

    sw.stop();
    print('Username: $name - Cart count: $count - Balance: $balance');
    print('Parallel: ${sw.elapsedMilliseconds} ms');
  }
  //
  print('');
  final (profileRes, promoRes) = await (
    fetchWithTimeout('Hồ sơ', delayMs: 150, timeoutMs: 300),
    fetchWithTimeout('Khuyến mãi', delayMs: 400, timeoutMs: 200),
  ).wait;
  print(switch (profileRes) {
    Ok(:final value) => value,
    Err(:final error) => error,
  });
  print(switch (promoRes) {
    Ok(:final value) => value,
    Err(:final error) => error,
  });
}

sealed class Result<T, E> {
  const Result();

  T getOrElse(T Function(E error) onError) => switch (this) {
    Ok(:final value) => value,
    Err(:final error) => onError(error),
  };

  Result<R, E> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final error) => Err(error),
  };
}

final class Ok<T, E> extends Result<T, E> {
  final T value;

  const Ok(this.value);
}

final class Err<T, E> extends Result<T, E> {
  final E error;

  const Err(this.error);
}

Future<void> demoEventLoop() async {
  // 1, 5, 3, 2, 4
  print('1. Đồng bộ (Sync) - bắt đầu');
  Future(() => print('2. Event Queue - Future thường'));
  Future.microtask(() => print('3. Microtask Queue - Ưu tiên cao'));
  Future.delayed(Duration.zero, () => print('4. Event Queue - Delayed 0ms'));
  print('5. Đồng bộ (Sync) - kết thúc');

  await Future.delayed(const Duration(milliseconds: 50));
}

Future<String> fetchUserName() async {
  await Future.delayed(const Duration(milliseconds: 300));
  return 'Minh Anh';
}

Future<int> fetchCartCount() async {
  await Future.delayed(const Duration(milliseconds: 400));
  return 4;
}

Future<double> fetchWalletBalance() async {
  await Future.delayed(const Duration(milliseconds: 200));
  return 1250000.0;
}

Future<Result<String, String>> fetchWithTimeout(
  String taskName, {
  required int delayMs,
  required int timeoutMs,
}) async {
  try {
    final result = await Future.delayed(
      Duration(milliseconds: delayMs),
      () => 'Dữ liệu $taskName',
    ).timeout(Duration(milliseconds: timeoutMs));

    return Ok(result);
  } on TimeoutException {
    return Err('Tác vụ "$taskName" quá thời gian (${timeoutMs}ms)');
  }
}
