// lib\lesson_1_1.dart

void run() {
  final finalTags = ['dart', 'flutter'];
  // const constTags = ['dart', 'flutter'];

  finalTags.add('mobile');

  // lệnh này lỗi
  // dart analyze không báo lỗi
  // dart run: Unsupported operation: Cannot add to an unmodifiable list

  // constTags.add('mobile');

  const a = [1, 2];
  const b = [1, 2];

  final c = [1, 2];
  final d = [1, 2];

  print(identical(a, b)); // true
  print(identical(c, d)); // false

  const totalSeconds = 3_725;
  final hours = totalSeconds ~/ 3_600;
  final minutes = (totalSeconds % 3_600) ~/ 60;
  final seconds = totalSeconds % 60;

  print('${hours}h ${minutes}m ${seconds}s');

  // A value of type 'double' can't be assigned to a variable of type 'int'
  // int ratio = 10 / 2;
  double ratio = 10 / 2; // hoặc final ratio = 10 / 2;
  print(ratio);

  Object? safeVal = 'Hello Dart';
  dynamic looseVal = 'Hello Dart';

  if (safeVal is String) {
    safeVal = safeVal.toUpperCase();
  }

  // dart analyze không báo lỗi, runtime cũng không, IDE từ chối gợi ý, cũng từ chối đổi màu cho method luôn
  looseVal = looseVal.toUpperCase();

  print(safeVal);
  print(looseVal);
}
