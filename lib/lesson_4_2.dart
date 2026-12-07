// lib\lesson_4_2.dart

// Tasks:
//
// 1. Enhanced enum OrderStatus & Dot Shorthands (.member):
//   - Define enum OrderStatus with 4 values: pending, shipping, delivered, cancelled.
//   - Each value carries 2 properties: `final String label;` and `final bool isFinal;`
//     via a const constructor (`delivered` and `cancelled` have `isFinal: true`, the other 2 false).
//   - Write `String statusActionHint(OrderStatus status)` using a switch expression
//     with Dot Shorthands (`.pending => ...`, `.shipping => ...`, `.delivered => ...`, `.cancelled => ...`)
//     to return the corresponding action hint for each status.
//   - In run(), declare a variable using Dot Shorthand: `OrderStatus current = .shipping;`,
//     print `current.label`, `current.isFinal`, and call `statusActionHint(.delivered)`
//     (pass `.delivered` directly without `OrderStatus.`).
//
// 2. sealed class UiEvent + Nested Pattern switch Expression (No default `_` branch):
//   - Define `sealed class UiEvent` (`const UiEvent();`) with 4 `final class` subclasses in the same file:
//     * `RefreshRequested()`: no fields.
//     * `SearchChanged(this.query)`: `final String query;`.
//     * `ItemDeleted({required this.id, this.isPermanent = false})`: `final int id; final bool isPermanent;`.
//     * `BulkUpdated(this.ids)`: `final List<int> ids;`.
//   - Write `String handleEvent(UiEvent event)` using a switch expression
//     (strictly NO `_ => ...` fallback branch to verify exhaustiveness checking):
//     * `RefreshRequested()` -> 'Refreshing entire list'
//     * `SearchChanged(:final query) when query.trim().isEmpty` -> 'Clearing search filter'
//     * `SearchChanged(:final query)` -> 'Searching for: "${query.trim()}"'
//     * `ItemDeleted(:final id, isPermanent: true)` -> 'Permanently deleting item #$id'
//     * `ItemDeleted(:final id, isPermanent: false)` -> 'Moving item #$id to trash'
//     * `BulkUpdated(ids: [])` -> 'No items selected to update'
//     * `BulkUpdated(ids: [final singleId])` -> 'Updating single item #$singleId'
//     * `BulkUpdated(ids: [final first, ...final rest])` -> 'Bulk updating ${rest.length + 1} items (starting from #$first)'
//   - (Quick test: after writing, temporarily comment out 1 branch like `RefreshRequested()`
//     to see `dart analyze` report the missing exhaustiveness error, then uncomment it.)
//   - In run(), create a `List<UiEvent>` covering all variants (empty, single item, multiple items,
//     soft delete, permanent delete, etc.), loop through, and print `handleEvent(event)`.
//
// 3. Safe JSON Validation & Destructuring with if-case:
//   - Write `void inspectUserJson(Map<String, Object?> json)` using `if (json case { ... } when ...)`
//     to simultaneously check:
//     * `'id'` is `int` (and `id > 0`),
//     * `'username'` is `String` (and `username.trim().isNotEmpty`),
//     * `'score'` is `num` (and `score >= 0`).
//   - If matched, print `'Valid user: #$id | $username | Score: $score'`;
//     otherwise print `'Invalid JSON data: $json'`.
//   - Test in run() with 3 JSON samples: 1 valid, 1 wrong type (`'id': 'abc'`),
//     and 1 failing the `when` guard (`'score': -5`).

void run() {
  OrderStatus current = .shipping;
  print('Label: ${current.label} - Is final: ${current.isFinal}');

  print(statusActionHint(.delivered));
  //
  print('');
  const List<UiEvent> events = [
    RefreshRequested(),

    SearchChanged('Dart'),
    SearchChanged('   '),
    SearchChanged('Flutter'),

    ItemDeleted(id: 101),
    ItemDeleted(id: 102, isPermanent: true),

    BulkUpdated([]),
    BulkUpdated([201]),
    BulkUpdated([301, 302, 303, 304]),
  ];

  for (final event in events) {
    print(handleEvent(event));
  }
  //
  print('');
  final List<Map<String, Object?>> users = [
    {'id': 1, 'username': 'duc_trong', 'score': 95.5},
    {'id': 'abc', 'username': 'invalid_user', 'score': 80},
    {'id': 3, 'username': 'negative_score', 'score': -5},
  ];

  for (final json in users) {
    inspectUserJson(json);
  }
}

enum OrderStatus {
  pending('Chờ vận chuyển', isFinal: false),
  shipping('Đang vận chuyển', isFinal: false),
  delivered('Đã giao', isFinal: true),
  cancelled('Đã huỷ', isFinal: true);

  final String label;
  final bool isFinal;

  const OrderStatus(this.label, {required this.isFinal});
}

sealed class UiEvent {
  const UiEvent();
}

final class RefreshRequested extends UiEvent {
  const RefreshRequested();
}

final class SearchChanged extends UiEvent {
  final String query;

  const SearchChanged(this.query);
}

final class ItemDeleted extends UiEvent {
  final int id;
  final bool isPermanent;

  const ItemDeleted({required this.id, this.isPermanent = false});
}

final class BulkUpdated extends UiEvent {
  final List<int> ids;

  const BulkUpdated(this.ids);
}

String statusActionHint(OrderStatus status) => switch (status) {
  .pending => 'Đơn hàng đang chờ vận chuyển',
  .shipping => 'Đơn hàng đang trên đường giao',
  .delivered => 'Đơn hàng đã hoàn tất',
  .cancelled => 'Đơn hàng đã bị huỷ',
};

String handleEvent(UiEvent event) => switch (event) {
  // Khi thiếu nhánh:
  // The type 'UiEvent' isn't exhaustively matched by the switch cases since it doesn't match the pattern 'RefreshRequested()'.
  // Try adding a wildcard pattern or cases that match 'RefreshRequested()'.
  RefreshRequested() => 'Làm mới toàn bộ danh sách',
  SearchChanged(:final query) when query.trim().isEmpty =>
    'Xóa bộ lọc tìm kiếm',
  SearchChanged(:final query) => 'Đang tìm kiếm từ khóa: "${query.trim()}"',
  ItemDeleted(:final id, isPermanent: true) => 'Xóa vĩnh viễn mục #$id',
  ItemDeleted(:final id, isPermanent: false) => 'Đưa mục #$id vào thùng rác',
  BulkUpdated(ids: []) => 'Không có mục nào được chọn để cập nhật',
  BulkUpdated(ids: [final singleId]) => 'Cập nhật riêng mục #$singleId',
  BulkUpdated(ids: [final first, ...final rest]) =>
    'Cập nhật hàng loạt ${rest.length + 1} mục (bắt đầu từ #$first)',
};

void inspectUserJson(Map<String, Object?> json) {
  if (json
      case {
        'id': final int id,
        'username': final String username,
        'score': final num score,
      }
      when id > 0 && username.trim().isNotEmpty && score >= 0) {
    print('Người dùng hợp lệ: #$id | $username | Điểm: $score');
  } else {
    print('Dữ liệu JSON không hợp lệ: $json');
  }
}
