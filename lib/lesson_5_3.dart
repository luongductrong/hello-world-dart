// lib\lesson_5_3.dart

// Tasks:
//
// Verify Event Loop blocking, multi-core parallelism, and 2-way Isolate communication:
// 1. Compare Main Isolate Freeze (UI Jank) vs Smooth Execution with Isolate.run():
//   - Write a top-level CPU-bound function `int countPrimes(int limit)`:
//     count primes from 2 to `limit` using a simple trial division loop (`for (var d = 2; d * d <= n; d++)`).
//     Use `const limit = 2_500_000;` (if your machine finishes under 150ms, bump it to `4_000_000`
//     to clearly observe the delay).
//   - Create a simulated UI heartbeat running every 80ms:
//     final heartbeat = Stream.periodic(const Duration(milliseconds: 80), (i) => i + 1)
//         .listen((tick) => print('  [UI Heartbeat] frame #$tick'));
//   - Test A (Block Main Isolate): Print `'--- Phase A: Heavy work directly on Main Isolate ---'`,
//     wait 100ms, then call `final countA = countPrimes(limit);` directly (synchronously).
//     Wait another 100ms, then print the result. Observe if any `[UI Heartbeat]` prints during calculation.
//   - Test B (Use Isolate.run): Print `'--- Phase B: Offload to Worker Isolate via Isolate.run ---'`,
//     call `final countB = await Isolate.run(() => countPrimes(limit));`, print the result,
//     then call `await heartbeat.cancel();`. Observe `[UI Heartbeat]` ticking steadily while the Worker runs!
//
// 2. True Multi-Core Parallelism with Isolate.run + Record `.wait`:
//   - Use `Stopwatch` to measure running 3 Worker Isolates concurrently:
//     final (r1, r2, r3) = await (
//       Isolate.run(() => countPrimes(limit)),
//       Isolate.run(() => countPrimes(limit)),
//       Isolate.run(() => countPrimes(limit)),
//     ).wait;
//   - Compare total parallel execution time against 3x the single-task time from Phase B
//     to see Dart utilizing multiple CPU cores simultaneously.
//
// 3. Build a Long-lived Worker Isolate with 2-way Communication (Isolate.spawn, ReceivePort, SendPort & StreamIterator):
//   - Write top-level entry function `void _mathWorker(SendPort mainSendPort)`:
//     * Create `final workerReceivePort = ReceivePort();`.
//     * Immediately send its address to Main: `mainSendPort.send(workerReceivePort.sendPort);`.
//     * Use `await for (final message in workerReceivePort)`:
//       - Use `switch (message)` with Record Pattern Matching!
//       - If it matches `(final int id, final int limit)` -> compute `final total = countPrimes(limit);`
//         and send back `mainSendPort.send((id, total));`.
//       - If it matches `'STOP'` -> call `workerReceivePort.close();` and `break;`.
//   - In `run()`:
//     * Create `final mainReceivePort = ReceivePort();` and wrap it with
//       `final events = StreamIterator<Object?>(mainReceivePort);` (from `dart:async`).
//     * Spawn: `await Isolate.spawn(_mathWorker, mainReceivePort.sendPort);`.
//     * Handshake: call `await events.moveNext();` and grab `final workerSendPort = events.current as SendPort;`.
//     * Sequentially send 3 requests `(1, 100_000)`, `(2, 500_000)`, `(3, 1_000_000)` to `workerSendPort.send(...)`;
//       after each send, `await events.moveNext();` and destructure
//       `final (int id, int count) = events.current as (int, int);` to print.
//     * Finally send `workerSendPort.send('STOP');`, call `await events.cancel();` and
//       `mainReceivePort.close();` so the program exits cleanly without hanging the terminal!

import 'dart:async';
import 'dart:isolate';

const limit = 10_000_000;

Future<void> run() async {
  final sw = Stopwatch();

  final heartbeat = Stream.periodic(
    const Duration(milliseconds: 80),
    (i) => i + 1,
  ).listen((tick) => print('  [UI Heartbeat] khung hình #$tick'));

  print('--- Pha A: Chạy nặng trực tiếp trên Main Isolate ---');
  await Future.delayed(const Duration(milliseconds: 100));
  final countA = countPrimes(limit);
  await Future.delayed(const Duration(milliseconds: 100));
  print('Count A: $countA');
  //
  print('');
  print('--- Pha B: Đẩy sang Worker Isolate bằng Isolate.run ---');
  await Future.delayed(const Duration(milliseconds: 100));

  sw.start();
  final countB = await Isolate.run(() => countPrimes(limit));
  sw.stop();

  await Future.delayed(const Duration(milliseconds: 100));
  print('Count B: $countB - ${sw.elapsedMilliseconds}ms');

  await heartbeat.cancel();
  //
  print('');
  sw
    ..reset()
    ..start();
  final (r1, r2, r3) = await (
    Isolate.run(() => countPrimes(limit)),
    Isolate.run(() => countPrimes(limit)),
    Isolate.run(() => countPrimes(limit)),
  ).wait;
  sw.stop();
  print('R1: $r1, R2: $r2, R3: $r3 - ${sw.elapsedMilliseconds}ms');
  //
  print('');
  final mainReceivePort = ReceivePort();

  await Isolate.spawn(_mathWorker, mainReceivePort.sendPort);
  final events = StreamIterator<Object?>(mainReceivePort);

  await events.moveNext();
  final workerSendPort = events.current as SendPort;

  for (final task in const [(1, 100_000), (2, 500_000), (3, 1_000_000)]) {
    workerSendPort.send(task);
    await events.moveNext();
    final (int id, int count) = events.current as (int, int);
    print('ID: $id - Count: $count');
  }
  //
  workerSendPort.send('STOP');
  await events.cancel();
  mainReceivePort.close();
}

int countPrimes(int limit) {
  var count = 0;
  for (var n = 2; n <= limit; n++) {
    var isPrime = true;
    for (var d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) {
      count++;
    }
  }
  return count;
}

Future<void> _mathWorker(SendPort mainSendPort) async {
  final workerReceivePort = ReceivePort();

  mainSendPort.send(workerReceivePort.sendPort);

  await for (final message in workerReceivePort) {
    switch (message) {
      case (final int id, final int limit):
        final total = countPrimes(limit);
        mainSendPort.send((id, total));

      case 'STOP':
        workerReceivePort.close();
        break;
    }
  }
}
