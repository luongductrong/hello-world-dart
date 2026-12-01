// lib\lesson_2_1.dart

// Tasks:
// 1. Empty {} trap & Map operations:
//   - Declare:
//     final implicitBraces = {};
//     final explicitSet = <String>{};
//     final scores = <String, int>{'Alice': 90};
//   - Print .runtimeType of all 3 variables to see how Dart distinguishes Map from Set.
//   - Use scores.putIfAbsent('Bob', () => 85) and update 'Alice' via
//     scores.update('Alice', (old) => old + 5), then print scores.
//
// 2. Inspect Lazy evaluation & Short-circuiting of Iterable:
//   - Create a list from 1 to 10:
//     final numbers = List.generate(10, (index) => index + 1);
//   - Create a pipeline (without calling .toList()):
//     final pipeline = numbers
//         .where((n) {
//           print('  [where] checking $n');
//           return n.isEven;
//         })
//         .map((n) {
//           print('  [map] doubling $n');
//           return n * 2;
//         });
//   - Print '--- Pipeline initialized ---', then call:
//     final topTwo = pipeline.take(2).toList();
//     and print topTwo. Observe how many numbers actually get checked in the terminal.
//
// 3. Real-world data transformation with .where(), .map(), .fold():
//   - Given the raw product list:
//     final rawProducts = [
//       {'name': 'Mechanical Keyboard', 'category': 'Gear', 'price': 120.0, 'inStock': true},
//       {'name': 'Wireless Mouse', 'category': 'Gear', 'price': 45.0, 'inStock': true},
//       {'name': '4K Monitor', 'category': 'Display', 'price': 350.0, 'inStock': false},
//       {'name': 'USB-C Hub', 'category': 'Gear', 'price': 60.0, 'inStock': true},
//       {'name': 'Mechanical Keyboard', 'category': 'Gear', 'price': 120.0, 'inStock': true},
//     ];
//   - Use Iterable chaining to:
//     * Extract a Set<String> of unique names for in-stock products (inStock == true) with price > 50.0.
//     * Calculate the total price of all in-stock products (inStock == true) using .fold<double>(0.0, ...).

void run() {
  // Kiểm chứng bẫy {} rỗng
  final implicitBraces = {};
  final explicitSet = <String>{};
  final scores = <String, int>{'Alice': 90};

  print(implicitBraces.runtimeType); // _Map<dynamic, dynamic>
  print(explicitSet.runtimeType); // _Set<String>
  print(scores.runtimeType); // _Map<String, int>

  scores.putIfAbsent('Bob', () => 85);
  scores.update('Alice', (old) => old + 5);
  print(scores);

  // Cơ chế Lazy & Short-circuiting
  final numbers = List.generate(10, (index) => index + 1);
  final pipeline = numbers
      .where((n) {
        print('  [where] kiểm tra $n');
        return n.isEven;
      })
      .map((n) {
        print('  [map] nhân đôi $n');
        return n * 2;
      });

  print('--- Pipeline đã khởi tạo ---');
  final topTwo = pipeline.take(2).toList(); // take(2)
  print(topTwo);
  //
  final rawProducts = [
    {
      'name': 'Mechanical Keyboard',
      'category': 'Gear',
      'price': 120.0,
      'inStock': true,
    },
    {
      'name': 'Wireless Mouse',
      'category': 'Gear',
      'price': 45.0,
      'inStock': true,
    },
    {
      'name': '4K Monitor',
      'category': 'Display',
      'price': 350.0,
      'inStock': false,
    },
    {'name': 'USB-C Hub', 'category': 'Gear', 'price': 60.0, 'inStock': true},
    {
      'name': 'Mechanical Keyboard',
      'category': 'Gear',
      'price': 120.0,
      'inStock': true,
    },
  ];
  final Set<String> inStockSet = rawProducts
      .where(
        (prod) => prod['inStock'] == true && (prod['price'] as double) > 50.0,
      )
      .map((prod) => prod['name'] as String) // hoặc dùng .whereType<String>()
      .toSet();
  final totalInStockPrice = rawProducts
      .where((prod) => prod['inStock'] == true)
      .fold<double>(0.0, (total, prod) => total + (prod['price'] as double));

  print(inStockSet);
  print(totalInStockPrice);
}
