// lib\lesson_3_1.dart

// Tasks:
//
// 1. Class Product (const constructor + Initializer List + Named Constructor + Redirecting Constructor):
//   - Declare 4 final fields: id (String), name (String), price (double), inStock (bool).
//   - Main constructor (const): takes named parameters
//     (required this.id, required this.name, required this.price, this.inStock = true),
//     with Initializer List: assert(price >= 0, 'Product price cannot be negative').
//   - Redirecting constructor:
//     const Product.free({required String id, required String name})
//         : this(id: id, name: name, price: 0.0);
//   - Named constructor Product.fromJson(Map<String, Object?> json): use an Initializer List
//     to assign fields from json. Note the safe numeric cast trick for JSON:
//     (json['price'] as num).toDouble() (accepts both int 120 and double 120.5),
//     and default inStock to true if missing ((json['inStock'] as bool?) ?? true).
//   - Override @override String toString() to format as:
//     Product(id: ..., name: ..., price: ..., inStock: ...).
//
// 2. Class AppLogger (factory constructor + private field _ & cache):
//   - Private field final String _tag; and static final Map<String, AppLogger> _cache = {};.
//   - Private named constructor AppLogger._internal(this._tag); (prevents direct external calls).
//   - Factory constructor AppLogger(String tag) using
//     _cache.putIfAbsent(tag, () => AppLogger._internal(tag)) to always return
//     the exact same single instance per tag.
//   - Add method void log(String message) printing '[$_tag] $message'.
//
// 3. Verification in run():
//   - Create 2 const objects p1 = Product(...) and p2 = Product(...) with identical args,
//     print identical(p1, p2) (must be true).
//   - Create 1 Product.free(...) and 1 Product.fromJson({'id': 'p03', 'name': 'Laptop Stand', 'price': 35}),
//     then print both.
//   - Create apiLogger1 = AppLogger('API'), apiLogger2 = AppLogger('API'), authLogger = AppLogger('AUTH').
//     Print identical(apiLogger1, apiLogger2) (true), identical(apiLogger1, authLogger) (false),
//     and call .log(...) on them.
//   - Assert test: temporarily create a Product (without const) with price: -10 and run
//     `dart run --enable-asserts` (in pure Dart CLI, assert is off by default on plain `dart run`
//     and only enabled with `--enable-asserts`; in Flutter debug mode, it is on by default).
//     Observe the AssertionError message, then comment out the failing line.

void run() {
  //
  const p1 = Product(id: 'px', name: 'SP1', price: 155.5678);
  const p2 = Product(id: 'px', name: 'SP1', price: 155.5678);

  print(identical(p1, p2)); // true

  const p3 = Product.free(id: 'py', name: 'SP2');
  final p4 = Product.fromJson({
    'id': 'p03',
    'name': 'Laptop Stand',
    'price': 35,
  });

  print(p3);
  print(p4);

  //
  print('');
  final apiLogger1 = AppLogger('API');
  final apiLogger2 = AppLogger('API');
  final authLogger = AppLogger('AUTH');

  print(identical(apiLogger1, apiLogger2)); // true
  print(identical(apiLogger1, authLogger)); // false

  apiLogger1.log('Không có gì');
  apiLogger2.log('Cũng không có gì');
  authLogger.log('Đã bảo là không có gì');

  //
  // final p5 = Product(id: 'pz', name: 'SP3', price: -10);
  // => dart run --enable-asserts
  // => Unhandled exception:
  // 'package:hello_world/lesson_3_1.dart': Failed assertion: line 42 pos 15: 'price >= 0': Giá sản phẩm không được âm
}

class Product {
  final String id;
  final String name;
  final double price;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.inStock = true,
  }) : assert(price >= 0, 'Giá sản phẩm không được âm'); // Initializer List

  const Product.free({required String id, required String name})
    : this(id: id, name: name, price: 0.0); // Redirecting

  // Why can't Product.fromJson be marked as const?
  // Because the input parameter Map<String, Object?> json is runtime data,
  // meaning reading keys like json['id'], casting with 'as String', or calling
  // .toDouble() all happen at runtime. A const constructor only accepts
  // expressions that can be evaluated at compile-time.
  Product.fromJson(Map<String, Object?> json) // non-const ?
    : id = json['id'] as String,
      name = json['name'] as String,
      price = (json['price'] as num).toDouble(),
      inStock = (json['inStock'] as bool?) ?? true;

  @override
  String toString() =>
      'Product(id: $id, name: $name, price: ${price.toStringAsFixed(2)}, inStock: $inStock)';
}

class AppLogger {
  final String _tag;
  static final Map<String, AppLogger> _cache = {};

  AppLogger._internal(this._tag);

  factory AppLogger(String tag) {
    return _cache.putIfAbsent(tag, () => AppLogger._internal(tag));
  }

  void log(String message) {
    print('[$_tag] $message');
  }
}
