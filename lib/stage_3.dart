// lib\stage_3.dart

// Stage 3 Capstone: E-Commerce Cart & Pricing System
// Tasks:
//
// 1. Product Model (Product):
//   - Immutable (final) fields: id (String), name (String), price (int, in VND), category (String).
//   - const constructor with required named parameters + Initializer list assert:
//     ensure price >= 0 and id.isNotEmpty.
//   - factory Product.fromJson(Map<String, Object?> json): parse data from Map
//     (safe type checks, no loose dynamic to pass strict-casts; throw FormatException
//     if any field is missing or has the wrong type).
//
// 2. Cart Item (CartItem) & Item Hierarchy (Template Method Pattern):
//   - abstract class CartItem:
//     * Holds final Product product; and int _quantity; (library-private, validated > 0 on init).
//     * Getter int get quantity => _quantity; and method void updateQuantity(int value)
//       (only updates if value > 0).
//     * Abstract getter int get baseSubtotal; (subclasses compute the pre-discount subtotal).
//     * Concrete getter int get subtotal => baseSubtotal; (allows mixins to call super.subtotal).
//   - 2 subclasses extending CartItem:
//     * PhysicalItem extends CartItem: adds final int shippingFee;
//       @override int get baseSubtotal => product.price * quantity + shippingFee;
//     * DigitalItem extends CartItem: adds final String downloadUrl;
//       @override int get baseSubtotal => product.price * quantity; (no shipping fee).
//
// 3. Interface & Behavior-Sharing Mixin:
//   - abstract interface class Taxable: declares int calculateTax();
//     * Only PhysicalItem implements Taxable (e.g., 10% VAT on product.price * quantity,
//       rounded to int). DigitalItem does NOT implement Taxable.
//   - mixin Discountable on CartItem:
//     * Stores private state double _discountPercent = 0; (0 to 50).
//     * Method void applyDiscount(double percent) (validate 0 <= percent <= 50).
//     * @override int get subtotal => (super.subtotal * (1 - _discountPercent / 100)).round();
//     * Attach `with Discountable` to both PhysicalItem and DigitalItem.
//
// 4. Utility Extensions:
//   - extension CurrencyX on num: reuse `toVnd` from lesson 3.3.
//   - extension CartSummaryX on List<CartItem>:
//     * int get totalBeforeTax: sum of `subtotal` across the cart (using .fold).
//     * int get totalTax: iterate items, use `if (item case Taxable taxable)` to sum taxable.calculateTax().
//     * int get grandTotal => totalBeforeTax + totalTax;
//
// 5. Verification Scenario in run():
//   - Create 1 product using const Product(...) (test 2 identical const variables and print identical(p1, p2)).
//   - Parse 2 products from Map<String, Object?> using Product.fromJson(...)
//     (and test 1 invalid JSON case wrapped in try / on FormatException catch (e) to verify validation).
//   - Create a List<CartItem> cart with at least 1 PhysicalItem and 1 DigitalItem,
//     apply different discounts via applyDiscount(...), and update quantities via updateQuantity(...).
//   - Print a clean receipt showing each line item (name, quantity, subtotal, tax if applicable)
//     and totals (totalBeforeTax, totalTax, grandTotal) formatted with .toVnd.

void run() {
  const p0 = Product(id: '0', name: 'SP0', price: 100, category: 'License');
  const p1 = Product(id: '1', name: 'SP1', price: 10, category: 'PC');
  const p2 = Product(id: '1', name: 'SP1', price: 10, category: 'PC');

  print('p1 identical p2: ${identical(p1, p2)}');

  //

  Map<String, Object?> json3 = {'id': '3', 'name': 'SP3', 'price': -10};
  Map<String, Object?> json4 = {
    'id': '4',
    'name': 'SP4',
    'price': 1_000,
    'category': 'Phone',
  };

  Product? p3;
  Product? p4;

  try {
    p3 = Product.fromJson(json3);
  } on FormatException catch (e) {
    print(e);
  } catch (e, stackTrace) {
    print(e);
    print(stackTrace);
  }
  try {
    p4 = Product.fromJson(json4);
  } on FormatException catch (e) {
    print(e);
  } catch (e, stackTrace) {
    print(e);
    print(stackTrace);
  }

  print(p3);
  print(p4);

  //
  List<CartItem> items = [
    DigitalItem(product: p0, quantity: 2, downloadUrl: 'iamgroot'),
    PhysicalItem(product: p1, quantity: 1, shippingFee: 100),
  ];

  items[0].updateQuantity(20);
  items[1].updateQuantity(10);
  if (items[0] case Discountable discountable) {
    discountable.applyDiscount(20);
  }
  if (items[1] case Discountable discountable) {
    discountable.applyDiscount(10);
  }

  //
  print('\n==========HOÁ ĐƠN===========');
  for (final item in items) {
    print(
      'Tên: ${item.product.name} Số lượng: ${item.quantity} Thành tiền: ${item.subtotal.toVnd}${(item is Taxable) ? ' Thuế: ${(item as Taxable).calculateTax()}' : ''}',
    );
  }
  print('Tổng tiền trước thuế: ${items.totalBeforeTax.toVnd}');
  print('                Thuế: ${items.totalTax.toVnd}');
  print('           Tổng tiền: ${items.grandTotal.toVnd}');
}

class Product {
  final String id;
  final String name;
  final int price;
  final String category;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
  }) : assert(id != '', 'ID không được để trống!'),
       // Không gọi id.isNotEmpty được vì Dart hiện không hỗ trợ kiểm tra String.isNotEmpty trong constant expression
       assert(price >= 0, 'Giá sản phẩm không được âm!');

  factory Product.fromJson(Map<String, Object?> json) {
    final String? id = json['id']?.toString().trim();
    final String? name = json['name']?.toString().trim();
    final int? price = int.tryParse(json['price']?.toString().trim() ?? '');
    final String? category = json['category']?.toString().trim();

    if (id == null || id.isEmpty) {
      throw FormatException('Thuộc tính ID không tồn tại');
    }
    if (name == null || name.isEmpty) {
      throw FormatException('Thuộc tính Tên không tồn tại');
    }
    if (category == null || category.isEmpty) {
      throw FormatException('Thuộc tính Phân loại không tồn tại');
    }
    if (price == null || price < 0) {
      throw FormatException('Thuộc tính giá không tồn tại hoặc không hợp lệ');
    }

    return Product(id: id, name: name, price: price, category: category);
  }

  @override
  String toString() {
    return 'ID: $id - Tên: $name - Giá: ${price.toVnd} - Phân loại: $category';
  }
}

abstract interface class Taxable {
  int calculateTax();
}

abstract class CartItem {
  final Product product;
  int _quantity;

  CartItem({required this.product, required quantity})
    : _quantity = quantity,
      assert(quantity > 0, 'Thuộc tính số lượng phải lớn hơn 0');

  int get quantity => _quantity;

  void updateQuantity(int value) {
    if (value > 0) _quantity = value;
  }

  int get baseSubtotal;

  int get subtotal => baseSubtotal;
}

mixin Discountable on CartItem {
  double _discountPercent = 0;

  void applyDiscount(double percent) {
    if (percent >= 0 && percent <= 50) _discountPercent = percent;
  }

  @override
  int get subtotal {
    final total = super.subtotal;
    return total - (total * _discountPercent / 100).floor(); // hehe
  }
}

class PhysicalItem extends CartItem with Discountable implements Taxable {
  final int shippingFee;

  PhysicalItem({
    required super.product,
    required super.quantity,
    required this.shippingFee,
  });

  @override
  int get baseSubtotal => product.price * quantity + shippingFee;

  @override
  int calculateTax() {
    return ((product.price * quantity) * 0.1).round();
  }
}

class DigitalItem extends CartItem with Discountable {
  final String downloadUrl;

  DigitalItem({
    required super.product,
    required super.quantity,
    required this.downloadUrl,
  });

  @override
  int get baseSubtotal => product.price * quantity;
}

extension CurrencyX on num {
  String get toVnd {
    final formatted = toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return '$formatted đ';
  }
}

extension CartSummaryX on List<CartItem> {
  int get totalBeforeTax => fold(0, (total, item) => total + item.subtotal);

  int get totalTax {
    var total = 0;
    forEach((item) {
      if (item case Taxable taxable) total += taxable.calculateTax();
    });
    return total;
  }

  int get grandTotal => totalBeforeTax + totalTax;
}
