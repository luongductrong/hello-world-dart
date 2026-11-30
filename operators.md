# Cẩm nang toàn diện về Toán tử & Phép tính trong Dart (Operators & Expressions)

Tài liệu này tổng hợp đầy đủ các **toán tử, phép tính, so sánh, kiểm tra kiểu, Sound Null Safety, Cascade, thao tác bit và nạp chồng toán tử** trong Dart 3. Nội dung được thiết kế đối chiếu trực tiếp với thói quen từ **JavaScript / TypeScript** (trọng tâm), kết hợp ghi chú nhanh với **Java** và **Rust** để tránh các bẫy cú pháp và lỗi runtime thường gặp.

---

## Mục lục

1. [Bảng đối chiếu "Cai nghiện": Khác biệt cốt lõi so với JS/TS, Java & Rust](#1-bảng-đối-chiếu-cai-nghiện-khác-biệt-cốt-lõi-so-với-jsts-java--rust)
2. [Toán tử số học (Arithmetic Operators)](#2-toán-tử-số-học-arithmetic-operators)
3. [Toán tử gán & Gán kết hợp (Assignment Operators)](#3-toán-tử-gán--gán-kết-hợp-assignment-operators)
4. [Toán tử so sánh & Kiểm tra kiểu (Equality, Relational & Type Test)](#4-toán-tử-so-sánh--kiểm-tra-kiểu-equality-relational--type-test)
5. [Toán tử logic & Điều kiện (Logical & Conditional Operators)](#5-toán-tử-logic--điều-kiện-logical--conditional-operators)
6. [Bộ toán tử Sound Null Safety (Null-aware Operators)](#6-bộ-toán-tử-sound-null-safety-null-aware-operators)
7. [Toán tử Cascade (`..`, `?..`) — Vũ khí đặc trưng của Dart](#7-toán-tử-cascade---vũ-khí-đặc-trưng-của-dart)
8. [Toán tử thao tác bit (Bitwise & Shift Operators)](#8-toán-tử-thao-tác-bit-bitwise--shift-operators)
9. [Toán tử Spread trong Collection (`...`, `...?`)](#9-toán-tử-spread-trong-collection--)
10. [Toán tử trong Pattern Matching (Dart 3)](#10-toán-tử-trong-pattern-matching-dart-3)
11. [Thứ tự ưu tiên của các toán tử (Operator Precedence)](#11-thứ-tự-ưu-tiên-của-các-toán-tử-operator-precedence)
12. [Nâng cao: Operator Overloading trong Dart](#12-nâng-cao-operator-overloading-trong-dart)

---

## 1. Bảng đối chiếu "Cai nghiện": Khác biệt cốt lõi so với JS/TS, Java & Rust

Dart có cú pháp khá gần gũi với JS/TS và Java, nhưng có những quy tắc cực kỳ chặt chẽ về kiểu và những khác biệt ngầm rất dễ khiến bạn viết nhầm nếu gõ theo phản xạ cũ:

| Thói quen ở JS / TS / Java / Rust                  |    Trong Dart như thế nào?    | Cách viết chuẩn trong Dart                  | Lý do & Lưu ý quan trọng                                                                      |
| :------------------------------------------------- | :---------------------------: | :------------------------------------------ | :-------------------------------------------------------------------------------------------- |
| `===` và `!==` (JS/TS)                             |         **Không có**          | `==`, `!=` hoặc `identical(a, b)`           | Dart kiểm tra kiểu tĩnh; dùng `==` để so sánh bằng và `identical()` để so sánh cùng vùng nhớ  |
| `**` (lũy thừa ở JS/TS)                            |         **Không có**          | `pow(2, 3)` (từ `dart:math`)                | Ký tự `^` là phép **XOR bit**, không phải lũy thừa                                            |
| `5 / 2` lấy phần nguyên (Java/Rust)                |   **Trả về `double` (2.5)**   | `5 ~/ 2` (trả về `int` là `2`)              | Trong Dart, `/` **luôn trả về `double`** (kể cả `4 / 2` ra `2.0`); chia nguyên dùng `~/`      |
| `-10 % 3 == -1` (JS/Java/Rust)                     |    **Ra `2` (không âm!)**     | `(-10).remainder(3)` nếu cần ra `-1`        | Toán tử `%` trong Dart là **Euclidean modulo** (kết quả luôn không âm)                        |
| `if (name)` / `val \|\| 'default'` (JS/TS)         |       **Lỗi biên dịch**       | `if (name.isNotEmpty)` / `val ?? 'default'` | Dart **không có truthy/falsy**; `&&`, `\|\|` bắt buộc nhận và trả về `bool`                   |
| `x as double` để đổi `int` sang `double` (Rust/TS) | **Lỗi runtime (`TypeError`)** | `x.toDouble()`                              | `as` trong Dart chỉ dùng để **ép kiểu đối tượng trong cây kế thừa**, không chuyển đổi kiểu số |
| `typeof x === 'string'` / `instanceof` (JS)        |         **Không có**          | `x is String` / `x is! String`              | `is` vừa kiểm tra kiểu runtime vừa kích hoạt **Type Promotion** tự động trong khối `if`       |
| `!x` để đảo bit (Rust)                             |    **Chỉ dùng cho `bool`**    | `~x` (dùng dấu ngã `~`)                     | Dart quay về quy ước `~` của JS/Java/C cho phép Bitwise NOT                                   |
| `i++`, `--i`, `a ? b : c` (vắng mặt ở Rust)        |         **Có đầy đủ**         | `i++`, `--i`, `cond ? a : b`                | Dart giữ nguyên các toán tử này từ họ C/JS/Java; toán tử 3 ngôi dùng rất nhiều trong Flutter  |
| `?.`, `??`, `??=`, `!` (JS/TS)                     |       **Có & chặt hơn**       | `?.`, `?[]`, `??`, `??=`, `!`               | Được bảo đảm bởi **Sound Null Safety** ở cả compile-time lẫn runtime                          |

---

## 2. Toán tử số học (Arithmetic Operators)

| Toán tử  | Tên gọi                 | Ví dụ                   | Kết quả             | Ghi chú quan trọng                                                  |
| :------: | :---------------------- | :---------------------- | :------------------ | :------------------------------------------------------------------ | --- | --------------------- |
| **`+`**  | Cộng (hoặc nối chuỗi)   | `10 + 3`<br>`'a' + 'b'` | `13`<br>`'ab'`      | Chuỗi nên ưu tiên dùng string interpolation (`'$a$b'`) thay vì `+`  |
| **`-`**  | Trừ / Đổi dấu           | `10 - 3`, `-x`          | `7`, `-x`           |                                                                     |
| **`*`**  | Nhân                    | `10 * 3`<br>`'ha' * 3`  | `30`<br>`'hahaha'`  | `String` có nạp chồng `*` để lặp chuỗi                              |
| **`/`**  | Chia thực               | `10 / 3`<br>`10 / 2`    | `3.333...`<br>`5.0` | **Luôn trả về `double`**, ngay cả khi 2 toán hạng là `int` chia hết |
| **`~/`** | Chia lấy phần nguyên    | `10 ~/ 3`<br>`-10 ~/ 3` | `3`<br>`-3`         | Làm tròn về phía 0 (truncating division), trả về `int`              |
| **`%`**  | Chia lấy dư (Euclidean) | `10 % 3`<br>`-10 % 3`   | `1`<br>`2`          | **Bẫy lớn:** Luôn trả về số không âm ($0 \le r <                    | b   | $), khác JS/Java/Rust |
| **`++`** | Tăng 1 (tiền tố/hậu tố) | `++i`, `i++`            | Tăng 1              | Hoạt động giống hệt JS/Java                                         |
| **`--`** | Giảm 1 (tiền tố/hậu tố) | `--i`, `i--`            | Giảm 1              | Hoạt động giống hệt JS/Java                                         |

### 4 quy tắc quan trọng khi tính toán số học trong Dart:

#### Quy tắc 1: Tự mở rộng `int` + `double` thành `double` (Khác Rust, giống Java)

Trong Dart, `int` và `double` đều kế thừa từ `num`. Bạn có thể tính toán trực tiếp giữa `int` và `double` mà không cần ép kiểu tay như Rust:

```dart
final int a = 10;
final double b = 2.5;

final double c = a + b;      // Hợp lệ -> 12.5 (kiểu double)
final double d = a / 2;      // Hợp lệ -> 5.0 (phép / luôn ra double)
// final int e = a / 2;      // LỖI COMPILE: double không thể gán cho int
final int f = a ~/ 2;        // Hợp lệ -> 5 (kiểu int)
```

> **Lưu ý từ JS/TS:** Dart **không** có kiểu tự ép chuỗi sang số hay ngược lại. `'5' + 2` hoặc `'5' - 2` đều là **lỗi biên dịch ngay lập tức**.

#### Quy tắc 2: Bẫy `%` với số âm (Euclidean Modulo vs Remainder)

Đây là điểm khác biệt âm thầm dễ gây bug thuật toán nhất khi chuyển từ JS/TS, Java hay Rust sang Dart:

```dart
// Trong JS / Java / Rust: -10 % 3 == -1
// Trong Dart:
print(-10 % 3);           // In ra: 2  (Vì -10 = (-4) * 3 + 2, số dư luôn >= 0)
print((-10).remainder(3)); // In ra: -1 (Giống toán tử % của JS/Java/Rust)
```

#### Quy tắc 3: Phép chia cho 0

- **Chia thực (`/`):** Tuân theo chuẩn IEEE 754 giống JS:
  ```dart
  print(10 / 0);   // Infinity (double.infinity)
  print(-10 / 0);  // -Infinity (double.negativeInfinity)
  print(0 / 0);    // NaN (double.nan)
  ```
- **Chia nguyên (`~/`) và chia dư (`%`) cho `0`:** Ném lỗi runtime `UnsupportedError` ngay lập tức (không trả về `Infinity` hay `NaN`).

#### Quy tắc 4: Lũy thừa dùng `dart:math`

```dart
import 'dart:math';

// final x = 2 ** 3; // LỖI COMPILE: Dart không có toán tử **
// final y = 2 ^ 3;  // CẢNH BÁO: Đây là XOR bit (2 ^ 3 = 1), không phải 8!

final num x = pow(2, 3); // = 8 (kiểu trả về là num)
```

---

## 3. Toán tử gán & Gán kết hợp (Assignment Operators)

| Toán tử                          | Tương đương / Ý nghĩa           | Ghi chú                                                   |
| :------------------------------- | :------------------------------ | :-------------------------------------------------------- |
| `x = y`                          | Gán giá trị                     | Biến không được khai báo `final` hoặc `const`             |
| `x ??= y`                        | Gán `y` **chỉ khi `x == null`** | Cực kỳ gọn khi khởi tạo giá trị mặc định / cache          |
| `x += y`, `x -= y`, `x *= y`     | Cộng, trừ, nhân rồi gán         |                                                           |
| `x /= y`                         | Chia thực rồi gán               | `x` phải có kiểu `double` hoặc `num` (không thể là `int`) |
| `x ~/= y`, `x %= y`              | Chia nguyên, chia dư rồi gán    | Phổ biến khi thao tác với biến `int`                      |
| `x &= y`, `x \|= y`, `x ^= y`    | Thao tác bit và gán             | Áp dụng cho `int`                                         |
| `x <<= y`, `x >>= y`, `x >>>= y` | Dịch bit và gán                 | Áp dụng cho `int`                                         |

### So sánh hành vi trả về của phép gán (`=`):

Khác với Rust (trả về `()`), phép gán trong Dart **trả về chính giá trị vừa gán** (giống JS/Java), nên gán liên hoàn `a = b = 0;` là hợp lệ về mặt cú pháp. Tuy nhiên, vì điều kiện `if` trong Dart bắt buộc là `bool`, bạn **vẫn được bảo vệ khỏi lỗi kinh điển `if (x = 5)`** (chỉ trừ trường hợp biến đó vốn là `bool`, khi đó `dart analyze` sẽ cảnh báo).

---

## 4. Toán tử so sánh & Kiểm tra kiểu (Equality, Relational & Type Test)

### 4.1. Toán tử so sánh (Comparison Operators)

Mọi toán tử so sánh đều trả về **`bool`**:

| Toán tử  | Ý nghĩa           | Ví dụ                          | Kết quả / Hành vi                                                   |
| :------: | :---------------- | :----------------------------- | :------------------------------------------------------------------ |
| **`==`** | Bằng nhau         | `'abc' == 'abc'`<br>`5 == 5.0` | `true`<br>`true` (`int` và `double` so sánh trực tiếp theo giá trị) |
| **`!=`** | Khác nhau         | `5 != 3`                       | `true` (luôn tương đương `!(a == b)`)                               |
| **`<`**  | Nhỏ hơn           | `3 < 5`                        | `true`                                                              |
| **`>`**  | Lớn hơn           | `5 > 3`                        | `true`                                                              |
| **`<=`** | Nhỏ hơn hoặc bằng | `5 <= 5`                       | `true`                                                              |
| **`>=`** | Lớn hơn hoặc bằng | `5 >= 6`                       | `false`                                                             |

### 4 lưu ý quan trọng về `==` trong Dart:

1. **Không có `===`:** Dùng `==` để so sánh bằng (giống Java `.equals()` hay Rust `==`). Khi cần kiểm tra 2 biến có trỏ tới **cùng một ô nhớ duy nhất** (referential equality), dùng hàm top-level **`identical(a, b)`**.
2. **So sánh chuỗi và Record theo giá trị (Value Equality):**
   - Với `String`, `==` so sánh nội dung ký tự (giống JS và Rust, khác Java).
   - Với `Record` (Dart 3), `==` tự động so sánh từng trường bên trong theo giá trị: `(1, 'a') == (1, 'a')` là `true`.
3. **So sánh `List`, `Map`, `Set` và `Class` mặc định theo tham chiếu (giống JS/Java):**

   ```dart
   final a = [1, 2];
   final b = [1, 2];
   print(a == b); // false! (2 object khác nhau trong bộ nhớ)

   // Ngoại lệ: hằng số const được canonicalize (dùng chung 1 vùng nhớ)
   const c = [1, 2];
   const d = [1, 2];
   print(c == d);        // true
   print(identical(c, d)); // true
   ```

   _(Để so sánh nội dung 2 `List`/`Map` thông thường, cần dùng `package:collection` như `ListEquality().equals(a, b)` hoặc thư viện `equatable`/`freezed` cho Class)._

4. **Bẫy `NaN`:** Giống JS/Rust/Java, `double.nan == double.nan` luôn là `false`. Luôn dùng thuộc tính **`.isNaN`** để kiểm tra.

---

### 4.2. Toán tử kiểm tra kiểu & Ép kiểu (`is`, `is!`, `as`)

Đây là nhóm toán tử thay thế cho `typeof`, `instanceof` (JS) và type assertion (TS):

|  Toán tử  | Ý nghĩa                       | Ví dụ                      | Hành vi thực tế                                                                 |
| :-------: | :---------------------------- | :------------------------- | :------------------------------------------------------------------------------ |
| **`is`**  | Kiểm tra đối tượng thuộc kiểu | `if (obj is String)`       | Trả về `bool`. Tự động **Type Promotion** `obj` thành `String` trong nhánh `if` |
| **`is!`** | Kiểm tra **không** thuộc kiểu | `if (obj is! int)`         | Tương đương `!(obj is int)`                                                     |
| **`as`**  | Ép kiểu (Type Cast)           | `final s = obj as String;` | Kiểm tra **tại runtime**. Nếu sai kiểu sẽ ném `TypeError` ngay lập tức          |

#### Cảnh báo đặc biệt cho lập trình viên TypeScript & Rust về `as`:

- **Khác TypeScript:** Trong TS, `val as string` chỉ là lời hứa với compiler và biến mất hoàn toàn khi chạy JS. Trong Dart, `as` **được kiểm tra thật ở runtime**; nếu dữ liệu sai kiểu, app sẽ crash với `TypeError`.
- **Khác Rust:** Trong Rust, `10 as f64` chuyển đổi số nguyên sang số thực. Trong Dart, `as` **không chuyển đổi kiểu dữ liệu** — viết `10 as double` trên Dart VM sẽ gây lỗi runtime `TypeError`! Hãy dùng `.toDouble()` hoặc `.toInt()`.

```dart
Object? data = 'Hello Dart';

// Cách an toàn (khuyên dùng): dùng `is` để kích hoạt Type Promotion
if (data is String) {
  print(data.toUpperCase()); // Compiler tự hiểu data là String
}

// Cách ép kiểu: chỉ dùng `as` khi chắc chắn 100% kiểu dữ liệu (ví dụ parse JSON)
final Map<String, dynamic> json = {'age': 25};
final age = json['age'] as int;
```

---

## 5. Toán tử logic & Điều kiện (Logical & Conditional Operators)

### 5.1. Toán tử logic (`&&`, `||`, `!`)

|  Toán tử   | Tên gọi   | Đặc tính                                                          | Ví dụ                      |
| :--------: | :-------- | :---------------------------------------------------------------- | :------------------------- |
|  **`&&`**  | AND logic | **Ngắn mạch (short-circuit):** vế trái `false` thì bỏ qua vế phải | `isLoggedIn && hasToken()` |
| **`\|\|`** | OR logic  | **Ngắn mạch (short-circuit):** vế trái `true` thì bỏ qua vế phải  | `isAdmin \|\| isOwner()`   |
|  **`!`**   | NOT logic | Đảo ngược giá trị `bool`                                          | `!isLoading`               |

### Bẫy lớn nhất với người chuyển từ JS/TS: Không có Truthy/Falsy và `||` không trả về giá trị

```dart
final String? nickname = null;
final int count = 0;

// JS/TS: if (count) { ... }
// Dart:  if (count) { ... }              // LỖI COMPILE: expected bool
if (count > 0) { /* hợp lệ */ }

// JS/TS: const display = nickname || 'Khách';
// Dart:  final display = nickname || 'Khách'; // LỖI COMPILE: || chỉ dùng cho bool
final display = nickname ?? 'Khách';      // Chuẩn Dart: dùng ??
```

### 5.2. Toán tử 3 ngôi (`condition ? expr1 : expr2`)

Khác với Rust (phải dùng `if/else` expression), Dart hỗ trợ đầy đủ toán tử 3 ngôi giống JS/TS và Java. Đây là cú pháp xuất hiện cực kỳ dày đặc trong cây Widget của Flutter:

```dart
final status = score >= 50 ? 'Đạt' : 'Chưa đạt';

// Trong Flutter (tương đương JSX trong React):
// child: isLoading ? const CircularProgressIndicator() : const Text('Hoàn tất'),
```

---

## 6. Bộ toán tử Sound Null Safety (Null-aware Operators)

Dart áp dụng **Sound Null Safety** (mặc định mọi kiểu `T` đều không thể `null`; muốn nhận `null` phải khai báo tường minh `T?`). Bộ toán tử này tương đồng với TypeScript hiện đại nhưng được đảm bảo tuyệt đối ở runtime:

|  Toán tử  | Tên gọi                   | Ý nghĩa & Cách dùng                                                              | Tương đương JS/TS / Rust             |
| :-------: | :------------------------ | :------------------------------------------------------------------------------- | :----------------------------------- |
| **`?.`**  | Null-aware member access  | Gọi thuộc tính/method nếu khác `null`, ngược lại trả về `null`                   | `?.` (JS/TS)                         |
| **`?[]`** | Null-aware index access   | Truy cập phần tử theo index/key nếu collection khác `null`                       | `?.[` (JS/TS)                        |
| **`??`**  | If-null (Null coalescing) | Trả về vế trái nếu khác `null`; nếu vế trái là `null` thì trả về vế phải         | `??` (JS/TS) / `.unwrap_or()` (Rust) |
| **`??=`** | If-null assignment        | Chỉ gán vế phải vào biến nếu biến hiện tại đang là `null`                        | `??=` (JS/TS)                        |
|  **`!`**  | Null assertion (Bang)     | Ép kiểu `T?` thành `T`. Nếu giá trị thực tế là `null` sẽ ném `TypeError` runtime | `!` (TS) / `.unwrap()` (Rust)        |

### Ví dụ tổng hợp:

```dart
String? userName;
List<String>? tags;
void Function()? onTap;

// 1. Truy cập an toàn thuộc tính, phần tử và gọi hàm
final int? nameLength = userName?.length;   // null
final String? firstTag = tags?[0];          // null
onTap?.call();                              // Không làm gì nếu onTap == null

// 2. Giá trị mặc định với ??
final displayName = userName ?? 'Ẩn danh';  // 'Ẩn danh'

// 3. Gán giá trị nếu đang null với ??=
userName ??= 'Guest';                       // userName bây giờ là 'Guest'
userName ??= 'Other';                       // Bỏ qua vì userName đã khác null

// 4. Null assertion ! (chỉ dùng khi chắc chắn 100% không null)
final int definiteLength = userName!.length;
```

> **Mẹo cho người dùng JS/TS:** Để gọi một callback có thể null (`Function?`), trong JS viết `onTap?.()`, còn trong Dart bắt buộc viết **`onTap?.call()`**.

---

## 7. Toán tử Cascade (`..`, `?..`) — Vũ khí đặc trưng của Dart

Đây là toán tử **không có trong JS/TS, Java hay Rust**. Cascade cho phép thực hiện liên tiếp nhiều thao tác (gán thuộc tính, gọi method) trên **cùng một đối tượng** mà không cần lặp lại tên biến và không phụ thuộc vào kiểu trả về của từng method.

|  Toán tử  | Tên gọi               | Ý nghĩa                                                                            |
| :-------: | :-------------------- | :--------------------------------------------------------------------------------- |
| **`..`**  | Cascade               | Thực thi thao tác trên đối tượng gốc, sau đó **trả về lại chính đối tượng gốc đó** |
| **`?..`** | Null-shorting cascade | Đặt ở thao tác đầu tiên; nếu đối tượng là `null` thì bỏ qua toàn bộ chuỗi cascade  |

### Khác biệt sống còn giữa Method Chaining (`.`) và Cascade (`..`):

- **Dấu chấm `.`:** Trả về kết quả của hàm vừa gọi. Ví dụ `list.add(1)` trả về `void`, nên không thể viết `list.add(1).add(2)`.
- **Dấu hai chấm `..`:** Bỏ qua kết quả trả về của hàm vừa gọi và **trả về lại đối tượng `list`** để bạn gọi tiếp.

```dart
// Không dùng Cascade:
final numbers = <int>[];
numbers.add(10);
numbers.add(20);
numbers.sort();

// Dùng Cascade (gọn, mạch lạc, không cần lặp lại tên biến):
final numbers2 = <int>[]
  ..add(10)
  ..add(20)
  ..sort();

// Dùng Null-shorting Cascade (chỉ cần dấu ?.. ở dòng đầu tiên):
StringBuffer? buffer;
buffer
  ?..write('Hello ')
  ..write('Dart'); // Nếu buffer == null, cả chuỗi tự động được bỏ qua
```

---

## 8. Toán tử thao tác bit (Bitwise & Shift Operators)

Áp dụng cho kiểu số nguyên **`int`**:

|  Toán tử  | Tên gọi                        | Mô tả                                                        | Ví dụ nhị phân       |    Kết quả    |
| :-------: | :----------------------------- | :----------------------------------------------------------- | :------------------- | :-----------: |
|  **`&`**  | Bitwise AND                    | Cả 2 bit là 1 thì ra 1                                       | `0x0C & 0x0A`        | `0x08` (`8`)  |
| **`\|`**  | Bitwise OR                     | Có ít nhất 1 bit là 1 thì ra 1                               | `0x0C \| 0x0A`       | `0x0E` (`14`) |
|  **`^`**  | Bitwise XOR                    | 2 bit khác nhau thì ra 1                                     | `0x0C ^ 0x0A`        | `0x06` (`6`)  |
|  **`~`**  | Bitwise NOT (Unary complement) | Đảo toàn bộ bit (0 thành 1, 1 thành 0)                       | `~0`                 |     `-1`      |
| **`<<`**  | Dịch trái (Shift left)         | Đẩy bit sang trái, thêm 0 vào đuôi (nhân $2^n$)              | `1 << 3`             |      `8`      |
| **`>>`**  | Dịch phải có dấu (Arithmetic)  | Đẩy bit sang phải, giữ nguyên bit dấu (chia $2^n$)           | `-16 >> 2`           |     `-4`      |
| **`>>>`** | Dịch phải không dấu (Logical)  | Đẩy bit sang phải, luôn điền bit `0` vào đầu (giống JS/Java) | `-1 >>> 60` (64-bit) |     `15`      |

> **Lưu ý khi chuyển từ Rust và khi compile sang Web (Flutter Web):**
>
> 1. Phép đảo bit dùng **`~`** (giống JS/Java/C), **không dùng `!`** như Rust.
> 2. Trên Native (Android/iOS/Desktop/CLI), `int` là số nguyên có dấu 64-bit. Khi biên dịch sang JS (Flutter Web), các toán tử bit tuân theo giới hạn số nguyên 32-bit của JavaScript.

---

## 9. Toán tử Spread trong Collection (`...`, `...?`)

Về mặt kỹ thuật ngữ pháp, `...` và `...?` không nằm trong bảng toán tử biểu thức thông thường mà là cú pháp dành riêng cho Collection literals (`List`, `Set`, `Map`). Nếu bạn đã quen React/JS, đây là công cụ xây dựng danh sách Widget cực kỳ quen thuộc trong Flutter:

|  Cú pháp   | Tên gọi           | Ý nghĩa                                                                                        |
| :--------: | :---------------- | :--------------------------------------------------------------------------------------------- |
| **`...`**  | Spread            | Bung toàn bộ phần tử của một `Iterable` (hoặc cặp key-value của `Map`) vào collection hiện tại |
| **`...?`** | Null-aware spread | Nếu biến bên phải là `null`, bỏ qua an toàn thay vì ném lỗi runtime                            |

```dart
final coreItems = ['Home', 'Search'];
final List<String>? adminItems = null;

final menu = [
  ...coreItems,
  ...?adminItems, // An toàn dù adminItems đang là null (JS sẽ quăng TypeError nếu không kiểm tra!)
  'Settings',
];
// Kết quả: ['Home', 'Search', 'Settings']
```

---

## 10. Toán tử trong Pattern Matching (Dart 3)

Từ Dart 3, hệ thống Pattern Matching (rất gần với `match` trong Rust) tái sử dụng một số ký hiệu toán tử với ngữ nghĩa chuyên biệt bên trong `switch` hoặc `if-case`:

|        Ký hiệu trong Pattern         | Ý nghĩa                                     | Ví dụ                                                                  |
| :----------------------------------: | :------------------------------------------ | :--------------------------------------------------------------------- |
|               **`_`**                | Wildcard (bỏ qua giá trị, khớp mọi thứ)     | `final (x, _) = (10, 20);` hoặc nhánh mặc định `_ => ...`              |
|              **`\|\|`**              | Logical-OR pattern (khớp 1 trong các mẫu)   | `case 'admin' \|\| 'mod':`                                             |
|               **`&&`**               | Logical-AND pattern (khớp đồng thời)        | `case >= 0 && <= 100:`                                                 |
| **`<`, `<=`, `>`, `>=`, `==`, `!=`** | Relational pattern                          | `switch (score) { >= 80 => 'Gioi', _ => 'Dat' }`                       |
|           **`?`** (hậu tố)           | Null-check pattern (khớp nếu khác `null`)   | `case final value?:` (tự động loại bỏ nullable `T?` $\rightarrow$ `T`) |
|           **`!`** (hậu tố)           | Null-assert pattern (ném lỗi nếu là `null`) | `final (a!, b!) = nullablePair;`                                       |

```dart
String classifyAge(int age) => switch (age) {
  < 0 => 'Không hợp lệ',
  >= 0 && <= 12 => 'Trẻ em',
  >= 13 && <= 19 => 'Thiếu niên',
  >= 20 && <= 59 => 'Người trưởng thành',
  _ => 'Người cao tuổi',
};
```

---

## 11. Thứ tự ưu tiên của các toán tử (Operator Precedence)

Xếp từ **ưu tiên cao nhất** (thực thi trước) đến **ưu tiên thấp nhất** (thực thi sau), theo đặc tả chính thức của Dart:

|   Mức độ ưu tiên   | Nhóm toán tử                   | Toán tử cụ thể                                                                           |
| :----------------: | :----------------------------- | :--------------------------------------------------------------------------------------- |
|  **1 (Cao nhất)**  | Hậu tố (Unary postfix)         | `expr++`, `expr--`, `()`, `[]`, `?[]`, `.`, `?.`, `!`                                    |
|       **2**        | Tiền tố (Unary prefix)         | `-expr`, `!expr`, `~expr`, `++expr`, `--expr`, `await expr`                              |
|       **3**        | Nhân, Chia, Dư, Chia nguyên    | `*`, `/`, `%`, `~/`                                                                      |
|       **4**        | Cộng, Trừ                      | `+`, `-`                                                                                 |
|       **5**        | Dịch bit                       | `<<`, `>>`, `>>>`                                                                        |
|       **6**        | Thao tác bit AND               | `&`                                                                                      |
|       **7**        | Thao tác bit XOR               | `^`                                                                                      |
|       **8**        | Thao tác bit OR                | `\|`                                                                                     |
|       **9**        | So sánh thứ tự & Kiểm tra kiểu | `>=`, `>`, `<=`, `<`, `as`, `is`, `is!`                                                  |
|       **10**       | So sánh bằng                   | `==`, `!=`                                                                               |
|       **11**       | Logic AND                      | `&&`                                                                                     |
|       **12**       | Logic OR                       | `\|\|`                                                                                   |
|       **13**       | If-null                        | `??`                                                                                     |
|       **14**       | Điều kiện 3 ngôi               | `expr1 ? expr2 : expr3`                                                                  |
|       **15**       | Cascade                        | `..`, `?..`                                                                              |
| **16 (Thấp nhất)** | Gán & Gán kết hợp              | `=`, `+=`, `-=`, `*=`, `/=`, `~/=`, `%=`, `<<=`, `>>=`, `>>>=`, `&=`, `^=`, `\|=`, `??=` |

> **Hai cái bẫy ưu tiên rất hay gặp:**
>
> 1. **`??` có độ ưu tiên THẤP hơn `+` nhưng CAO hơn `? :`**. Khi kết hợp cộng chuỗi/số với `??`, hãy luôn bọc ngoặc: `final total = base + (bonus ?? 0);` (nếu viết `base + bonus ?? 0` sẽ hiểu là `(base + bonus) ?? 0`).
> 2. **`await` có độ ưu tiên rất cao (mức 2)**, chỉ sau nhóm dấu chấm `.` và `()`. Do đó `await fetchUser().name` sẽ cố truy cập `.name` trên `Future` trước khi `await`! Hãy bọc ngoặc: `(await fetchUser()).name`.

---

## 12. Nâng cao: Operator Overloading trong Dart

Khác với JavaScript và Java (không hỗ trợ nạp chồng toán tử), và đơn giản hơn nhiều so với hệ thống Trait `std::ops` của Rust, Dart cho phép bạn định nghĩa lại toán tử trực tiếp ngay trong `class` bằng từ khóa **`operator`**.

### Các toán tử được phép nạp chồng:

| Nhóm toán tử     | Toán tử hỗ trợ                                               |
| :--------------- | :----------------------------------------------------------- |
| Số học           | `+`, `-` (trừ & đổi dấu `operator -()`), `*`, `/`, `~/`, `%` |
| So sánh          | `==`, `<`, `>`, `<=`, `>=`                                   |
| Thao tác bit     | `&`, `\|`, `^`, `~`, `<<`, `>>`, `>>>`                       |
| Truy cập chỉ mục | `[]` (đọc), `[]=` (ghi)                                      |

_(Các toán tử **không** thể nạp chồng: `!=` vì tự động là `!(a == b)`, `&&`, `||`, `??`, `? :`, `=`, `..`)._

### Ví dụ nạp chồng `+` và `==` cho class `Point`:

```dart
class Point {
  final int x;
  final int y;

  const Point(this.x, this.y);

  // Nạp chồng toán tử +
  Point operator +(Point other) => Point(x + other.x, y + other.y);

  // Nạp chồng toán tử == (bắt buộc nhận Object để khớp chữ ký của lớp gốc Object)
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Point && x == other.x && y == other.y;

  // QUY TẮC BẮT BUỘC: Đã override `==` thì PHẢI override `hashCode`
  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Point($x, $y)';
}

void main() {
  final p1 = Point(1, 2);
  final p2 = Point(3, 4);
  final p3 = p1 + p2; // Gọi trực tiếp toán tử +

  print(p3);                     // Point(4, 6)
  print(p3 == const Point(4, 6)); // true
}
```

---

## Tóm tắt nhanh bỏ túi

1. **Không có `===`, `!==`, `**`** $\rightarrow$ Dùng `==`, `identical()`, và `pow()`từ`dart:math`.
2. **Phép chia `/` luôn trả về `double`** $\rightarrow$ Muốn chia nguyên ra `int`, dùng `~/`.
3. **Toán tử `%` luôn ra kết quả không âm (Euclidean)** $\rightarrow$ Cần hành vi như JS/Java/Rust với số âm thì dùng `.remainder()`.
4. **Không có truthy / falsy** $\rightarrow$ Điều kiện `if`, `&&`, `||` bắt buộc là `bool`; gán giá trị dự phòng dùng `??` thay vì `||`.
5. **`as` kiểm tra ở runtime và không đổi kiểu số** $\rightarrow$ Đổi kiểu số dùng `.toInt()` / `.toDouble()`; ưu tiên `is` để tận dụng Type Promotion.
6. **Gọi hàm nullable dùng `fn?.call()`**, không dùng `fn?.()`.
7. **Dùng Cascade (`..`, `?..`)** để thao tác nhiều bước trên cùng một object mà không cần lặp lại tên biến.
8. **Đảo bit dùng `~`** (giống JS/Java, khác `!` của Rust); `^` là XOR bit.
9. **Khi kết hợp `??` hoặc `await` với các toán tử khác**, hãy bọc ngoặc tròn `(...)` cho rõ ràng và tránh lỗi thứ tự ưu tiên.
