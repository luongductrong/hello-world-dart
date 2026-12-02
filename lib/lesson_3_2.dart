// lib\lesson_3_2.dart

// Tasks:
//
// Simulate a mini payment system showing the difference between extends and implements:
// 1. Create abstract class PaymentMethod:
//   - Field: final String ownerName; and const PaymentMethod({required this.ownerName});.
//   - Abstract getter: String get providerName; (no body).
//   - Abstract method: bool pay(double amount);.
//   - Concrete method:
//     void printReceipt(double amount) {
//       print('Receipt: Paid ${amount.toStringAsFixed(2)} via $providerName (Owner: $ownerName)');
//     }
//
// 2. Create class CreditCardPayment extends PaymentMethod:
//   - Add 2 fields: final String cardNumber; and final double creditLimit;.
//   - Use Super Parameters in const constructor:
//     const CreditCardPayment({required super.ownerName, required this.cardNumber, required this.creditLimit});
//   - Getter String get maskedNumber returning the last 4 digits as '**** ${cardNumber.substring(cardNumber.length - 4)}'.
//   - @override String get providerName => 'Credit Card ($maskedNumber)';
//   - @override bool pay(double amount): if amount <= creditLimit, print 'Card payment successful!'
//     and return true; otherwise print 'Credit limit exceeded!' and return false.
//
// 3. Verify Implicit Interface with implements:
//   - Create a regular class (no abstract needed):
//     class AuditLoggable {
//       void recordAudit(String action) {
//         print('[AUDIT DEFAULT] $action');
//       }
//     }
//   - Create class EWalletPayment extends PaymentMethod implements AuditLoggable:
//     * Add final String walletName; and const EWalletPayment({required super.ownerName, required this.walletName});.
//     * Because it extends PaymentMethod, it inherits printReceipt() without rewriting it.
//     * Because it implements AuditLoggable, Dart will error if you don't @override void recordAudit(String action)
//       (implement it to print '[WALLET AUDIT - $walletName] $action').
//     * Implement @override String get providerName => 'E-Wallet $walletName'; and
//       @override bool pay(double amount) (print success message and return true).
//
// 4. Polymorphism in run():
//   - Create final methods = <PaymentMethod>[ ... ]; containing 1 CreditCardPayment and 1 EWalletPayment.
//   - Loop through methods, call pay(150.0), and if successful, call printReceipt(150.0).
//   - Separately call recordAudit('Transaction completed') on the EWalletPayment object.

void run() {
  final methods = <PaymentMethod>[
    CreditCardPayment(
      ownerName: 'Chị hàng xóm',
      cardNumber: '4111 1111 1111 1111',
      creditLimit: 100_000_000,
    ),
    EWalletPayment(ownerName: 'Chị nhà bên', walletName: 'iamgroot'),
  ];

  for (final method in methods) {
    if (method.pay(150.0)) method.printReceipt(150.0);
    if (method is AuditLoggable) {
      (method as AuditLoggable).recordAudit('Giao dịch hoàn tất');
    }
  }
}

abstract class PaymentMethod {
  final String ownerName;

  const PaymentMethod({required this.ownerName});

  String get providerName;

  bool pay(double amount);

  void printReceipt(double amount) {
    print(
      'Hóa đơn: Thanh toán ${amount.toStringAsFixed(2)} qua $providerName (Chủ TK: $ownerName)',
    );
  }
}

class CreditCardPayment extends PaymentMethod {
  final String cardNumber;
  final double creditLimit;

  const CreditCardPayment({
    required super.ownerName,
    required this.cardNumber,
    required this.creditLimit,
  });

  String get maskedNumber =>
      '**** ${cardNumber.substring(cardNumber.length - 4)}';

  @override
  String get providerName => 'Credit Card ($maskedNumber)';

  @override
  bool pay(double amount) {
    if (amount <= creditLimit) {
      print('Thanh toán thẻ thành công!');
      return true;
    } else {
      print('Vượt hạn mức tín dụng!');
      return false;
    }
  }
}

class AuditLoggable {
  void recordAudit(String action) {
    print('[AUDIT DEFAULT] $action');
  }
}

class EWalletPayment extends PaymentMethod implements AuditLoggable {
  final String walletName;

  const EWalletPayment({required super.ownerName, required this.walletName});

  @override
  bool pay(double amount) {
    print('Thanh toán ví điện tử thành công, số tiền $amount!');
    return true;
  }

  @override
  String get providerName => 'Ví điện tử $walletName';

  @override
  void recordAudit(String action) {
    print('[WALLET AUDIT - $walletName] $action');
  }
}
