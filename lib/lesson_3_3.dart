// lib\lesson_3_3.dart

// Tasks:
//
// Verify Mixin linearization, `on` constraints, and Static Dispatch of Extensions:
// 1. Standalone stateful Mixin & `on`-constrained Mixin (Verify Linearization):
//   - Create abstract class Document:
//     * Field: final String title; and constructor Document(this.title);.
//     * Concrete method: String render() => title;.
//   - Create mixin Timestamped (no `on`, can be attached to any class):
//     * Private field: DateTime? _updatedAt;.
//     * Method: void markUpdated() => _updatedAt = DateTime.now();.
//     * Getter: String get updatedInfo: if _updatedAt == null return 'Not edited yet',
//       otherwise return 'Edited at ${_updatedAt!.toIso8601String()}'
//       (pull _updatedAt into a local variable for promotion to avoid `!` if preferred).
//   - Create 2 decorator mixins constrained with `on Document`:
//     * mixin StarWrapper on Document: @override String render() => '*** ${super.render()} ***';
//     * mixin BracketWrapper on Document: @override String render() => '[ ${super.render()} ]';
//   - Create 2 subclasses reversing the order of the 2 decorator mixins to see the linearization difference:
//     * class Report extends Document with Timestamped, StarWrapper, BracketWrapper (takes super.title).
//     * class Memo extends Document with BracketWrapper, StarWrapper (takes super.title).
//
// 2. Extension Methods (on `num` and nullable `String?`):
//   - extension CurrencyFormatting on num:
//     * Add getter String get toVnd formatting the number as VND with dot thousand separators + ' đ'
//       (e.g. 1500000.toVnd -> '1.500.000 đ').
//     * Quick formatting snippet:
//       final formatted = toStringAsFixed(0).replaceAllMapped(
//         RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
//         (match) => '${match[1]}.',
//       );
//       return '$formatted đ';
//   - extension NullableStringX on String?:
//     * Getter bool get isNullOrBlank: returns true if `this` is null or contains only whitespace.
//     * Method String orDefault(String fallback): if not null/blank, returns trimmed string,
//       otherwise returns fallback.
//
// 3. Verification in run():
//   - Create final report = Report('Q4 Report'); and final memo = Memo('Quick Meeting Notes');.
//   - Print report.updatedInfo before and after calling report.markUpdated().
//   - Print report.render() and memo.render() side by side to observe which layer wraps which.
//   - Print type checks: report is Timestamped and memo is Timestamped.
//   - Test `toVnd` on both int (250000) and double (1250000.5), and test `isNullOrBlank` /
//     `orDefault('No name')` with 3 values: String? s1 = null;, String? s2 = '   ';, String? s3 = '  Dart 3.14  ';.
//   - Verify Static Dispatch with dynamic: Declare dynamic dynValue = '  Dart  ';,
//     try calling print(dynValue.isNullOrBlank); and run to see the runtime NoSuchMethodError,
//     then comment out that failing line with a note.

void run() {
  final report = Report('Báo cáo Quý 4');
  final memo = Memo('Ghi chú họp nhanh');

  print(report.updatedInfo);
  report.markUpdated();
  print(report.updatedInfo);

  print(report.render());
  print(memo.render());

  // ignore: unnecessary_type_check
  print(report is Timestamped);
  print(memo is Timestamped);

  print(250000.toVnd);
  print((1250000.5).toVnd);

  String? s1; // null
  String? s2 = '   ';
  String? s3 = '  Dart 3.14  ';

  print('s1: ${s1.isNullOrBlank} ${s1.orDefault('Không có tên')}');
  print('s2: ${s2.isNullOrBlank} ${s2.orDefault('Không có tên')}');
  print('s3: ${s3.isNullOrBlank} ${s3.orDefault('Không có tên')}');

  // Unhandled exception:
  // NoSuchMethodError: Class 'String' has no instance getter 'isNullOrBlank'.
  // Receiver: "  Dart  "
  // dynamic dynValue = '  Dart  ';
  // print(dynValue.isNullOrBlank);
}

abstract class Document {
  final String title;

  Document(this.title);

  String render() => title;
}

mixin Timestamped {
  DateTime? _updatedAt;

  void markUpdated() => _updatedAt = DateTime.now();

  String get updatedInfo {
    final updated = _updatedAt;

    if (updated == null) {
      return 'Chưa chỉnh sửa';
    } else {
      return 'Đã sửa lúc ${updated.toIso8601String()}';
    }
  }
}

mixin StarWrapper on Document {
  @override
  String render() => '*** ${super.render()} ***';
}

mixin BracketWrapper on Document {
  @override
  String render() => '[ ${super.render()} ]';
}

class Report extends Document with Timestamped, StarWrapper, BracketWrapper {
  Report(super.title);
}

class Memo extends Document with BracketWrapper, StarWrapper {
  Memo(super.title);
}

extension CurrencyFormatting on num {
  String get toVnd {
    final formatted = toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );
    return '$formatted đ';
  }
}

extension NullableStringX on String? {
  bool get isNullOrBlank {
    final str = this;
    if (str == null) return true;
    return str.trim().isEmpty;
  }

  String orDefault(String fallback) {
    final trimmed = this?.trim();
    if (trimmed == null || trimmed.isEmpty) return fallback;
    return trimmed;
  }
}
