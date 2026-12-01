// lib\lesson_1_3.dart

void run() {
  //
  print(
    createBanner(
      title: 'Chiều nay đi họp',
      isUrgent: true,
      subtitle: 'Không đi cũng chả sao',
      maxWidth: 50,
    ),
  );

  print(
    createBanner(
      maxWidth: 15,
      title: 'Sáng mai đi chợ',
      subtitle: 'Chợ gần nhà',
    ),
  );

  print(createBanner(maxWidth: 100, title: 'Tối nay ngủ sớm', isUrgent: true));

  //
  print('');
  print(calculateFinalPrice(100).toStringAsFixed(2));
  print(calculateFinalPrice(100, 0.2).toStringAsFixed(2));
  print(calculateFinalPrice(100, 0.2, 0.08).toStringAsFixed(2));

  //
  print('');
  final buffer = StringBuffer()
    ..writeln('[THÔNG BÁO]')
    ..writeln('Về việc không đọc thông báo')
    ..writeln('Dành cho người không muốn đọc thông báo');
  print(buffer); // print tự gọi .toString()

  List<int>? numbers; // null
  numbers
    // ignore: dead_code
    ?..add(10)
    ..add(20)
    ..sort();

  print(numbers);
}

String createBanner({
  required String title,
  String subtitle = '',
  bool isUrgent = false,
  int maxWidth = 40,
}) {
  var str =
      '${isUrgent ? '[KHẨN] ' : ''}$title${subtitle.isNotEmpty ? ' - $subtitle' : ''}';

  if (str.length > maxWidth) {
    // Đếm code units cho đơn giản
    str = str.substring(0, maxWidth);
  }

  return str;
}

double calculateFinalPrice(
  double basePrice, [
  double discountRate = 0.0,
  double taxRate = 0.1,
]) => basePrice * (1 - discountRate) * (1 + taxRate);
