// lib\lesson_4_3.dart

// Tasks:
//
// 1. Reified Generics & Non-nullable Bounds (<K extends Object, V extends Object>):
//   - Build class InMemoryCache<K extends Object, V extends Object>:
//     * Private field: `final Map<K, V> _store = {};`.
//     * Methods: `void put(K key, V value)`, `V? get(K key)`, `bool containsKey(K key)`.
//     * Method: `String describeType() => 'InMemoryCache<$K, $V> (size: ${_store.length})';`
//       to prove Dart preserves K and V types at runtime.
//   - In run():
//     * Create `final userAges = InMemoryCache<String, int>();`, add 2 entries,
//       then print `userAges.describeType()` and a value retrieved via `get(...)`.
//     * Try writing `final invalidCache = InMemoryCache<String, int?>();` to see `dart analyze`
//       block the non-nullable bound violation, then comment it out with the error message.
//
// 2. Compare `rethrow;` vs `throw e;` on Stack Trace:
//   - Write private function `int _parsePort(String raw)`:
//     * Use `int.tryParse(raw)`; if null or outside 1..65535,
//       throw `FormatException('Invalid port: "$raw"')`.
//   - Write middle-layer function `int loadServerPort(String raw, {required bool useRethrow})`:
//     * Wrap `return _parsePort(raw);` in `try { ... } on FormatException catch (e) { ... }`.
//     * Inside catch, print `'  [Middle layer] Logged error: $e'`, then if `useRethrow` is true
//       call `rethrow;`, otherwise call `throw e;`.
//   - In run(), call `loadServerPort('abc', useRethrow: true)` and
//     `loadServerPort('abc', useRethrow: false)` (each wrapped in
//     `try / on FormatException catch (e, stackTrace)`), and print the first 3 lines of stackTrace:
//     `print(stackTrace.toString().split('\n').take(3).join('\n'));`
//     Observe which case preserves `_parsePort` at line `#0` and which loses it.
//
// 3. Build & use Rust-style Result<T, E> with switch and Dot Shorthands:
//   - Implement `sealed class Result<T, E>` with `Ok<T, E>`, `Err<T, E>`, and `getOrElse` / `map` methods.
//   - Define `enum CalcError { invalidNumber, divideByZero }`.
//   - Write `Result<double, CalcError> safeDivide(String rawA, String rawB)`:
//     * Parse `rawA` and `rawB` with `double.tryParse`; if either is null, return `const Err(.invalidNumber)`.
//     * If `b == 0`, return `const Err(.divideByZero)`.
//     * Otherwise, return `Ok(a / b)`.
//   - In run():
//     * Test with 3 input pairs: `('10', '4')`, `('10', '0')`, `('xyz', '2')`.
//     * For each result, use a switch expression (no `_` fallback, using Dot Shorthands
//       `.invalidNumber` / `.divideByZero` directly in `Err(error: .divideByZero)`) to print a message.
//     * Also, on `safeDivide('10', '4')`, chain `.map((v) => v * 100).getOrElse((_) => 0.0)`
//       and print the result (`250.0`); do the same for `safeDivide('10', '0')` to verify `getOrElse` returns `0.0`.

void run() {
  final userAges = InMemoryCache<String, int>();
  userAges.put('me', 22);
  userAges.put('you', 21);

  print(userAges.describeType());
  print(userAges.get('me'));
  print(userAges.get('you'));
  print(userAges.get('him')); // poor him

  //
  // Error: 'int?' doesn't conform to the bound 'Object' of the type parameter 'V'.
  // Try using a type that is or is a subclass of 'Object'.
  // final invalidCache = InMemoryCache<String, int?>();
  //
  print('');
  try {
    // giữ nguyên _parsePort
    loadServerPort('abc', useRethrow: true);
  } on FormatException catch (_, stackTrace) {
    print(stackTrace.toString().split('\n').take(3).join('\n'));
  }
  try {
    // mất dấu _parsePort
    loadServerPort('abc', useRethrow: false);
  } on FormatException catch (_, stackTrace) {
    print(stackTrace.toString().split('\n').take(3).join('\n'));
  }
  //
  print('');
  safeDivideHelper('10', '4');
  safeDivideHelper('10', '0');
  safeDivideHelper('xyz', '2');

  print('');
  print(safeDivide('10', '4').map((v) => v * 100).getOrElse((_) => 0.0));
  print(safeDivide('10', '0').map((v) => v * 100).getOrElse((_) => 0.0));
}

class InMemoryCache<K extends Object, V extends Object> {
  final Map<K, V> _store = {};

  void put(K key, V value) {
    _store[key] = value;
  }

  V? get(K key) => _store[key];

  bool containsKey(K key) => _store.containsKey(key);

  String describeType() => 'InMemoryCache<$K, $V> (size: ${_store.length})';
}

enum CalcError { invalidNumber, divideByZero }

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

int _parsePort(String raw) {
  final value = int.tryParse(raw);

  if (value == null || value < 1 || value > 65535) {
    throw FormatException('Cổng không hợp lệ: "$raw"');
  }

  return value;
}

int loadServerPort(String raw, {required bool useRethrow}) {
  try {
    return _parsePort(raw);
  } on FormatException catch (e) {
    print('  [Middle layer] Đã ghi log lỗi: $e');
    if (useRethrow) {
      rethrow;
    } else {
      // ignore: use_rethrow_when_possible
      throw e;
    }
  }
}

Result<double, CalcError> safeDivide(String rawA, String rawB) {
  final a = double.tryParse(rawA);
  final b = double.tryParse(rawB);

  if (a == null || b == null) {
    return const Err(.invalidNumber);
  }

  if (b == 0) {
    return const Err(.divideByZero);
  }

  return Ok(a / b);
}

void safeDivideHelper(String rawA, String rawB) {
  // NOTE: Dart xem switch nhưng không trả về giá trị là Switch statement, phải dùng 'case'
  // Chúng ta cần Switch expression trong trường hợp này
  print(switch (safeDivide(rawA, rawB)) {
    Ok(:final value) => '$rawA / $rawB = $value',
    Err(error: .divideByZero) => 'Không thể chia cho 0 (a = $rawA, b = $rawB)',
    Err(error: .invalidNumber) => 'Số không hợp lệ (a = $rawA, b = $rawB)',
  });
}
