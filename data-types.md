# Hướng dẫn chi tiết về Kiểu dữ liệu (Data Types) trong Dart

Tài liệu này giúp bạn nắm rõ bản chất hệ thống kiểu của **Dart 3** (`num`, `int`, `double`, `BigInt`, `dart:typed_data`, nhóm kiểu đặc biệt như `Object?` / `dynamic` / `Never`, Records và Collections), cách Dart xử lý **tràn số (overflow)**, sự khác biệt giữa **Native và Web**, cùng quy tắc thực chiến chọn kiểu dữ liệu khi làm việc với Dart và Flutter.

Nội dung đối chiếu trọng tâm với **JavaScript / TypeScript**, kèm so sánh nhanh với **Java** và **Rust**.

---

## Mục lục

1. [Giải đáp nhanh 3 thắc mắc cốt lõi về hệ thống kiểu của Dart](#1-giải-đáp-nhanh-3-thắc-mắc-cốt-lõi-về-hệ-thống-kiểu-của-dart)
2. [Bảng tra cứu các kiểu số (Numeric Types)](#2-bảng-tra-cứu-các-kiểu-số-numeric-types)
3. [Tràn số (Integer Overflow) trong Dart hoạt động thế nào?](#3-tràn-số-integer-overflow-trong-dart-hoạt-động-thế-nào)
4. [Hệ thống kiểu đặc biệt & Đối chiếu TypeScript (`Object?`, `dynamic`, `void`, `Never`)](#4-hệ-thống-kiểu-đặc-biệt--đối-chiếu-typescript-object-dynamic-void-never)
5. [Giải tỏa nỗi lo "Tốn bộ nhớ": Khi nào dùng `dart:typed_data` & Bảng chọn kiểu thực chiến](#5-giải-tỏa-nỗi-lo-tốn-bộ-nhớ-khi-nào-dùng-darttyped_data--bảng-chọn-kiểu-thực-chiến)
6. [Chuyển đổi & Ép kiểu dữ liệu (Conversion vs Casting)](#6-chuyển-đổi--ép-kiểu-dữ-liệu-conversion-vs-casting)
7. [Tổng hợp các kiểu dữ liệu cốt lõi khác của Dart 3](#7-tổng-hợp-các-kiểu-dữ-liệu-cốt-lõi-khác-của-dart-3)
8. [Mẹo tự kiểm chứng kiểu & môi trường bằng code Dart](#8-mẹo-tự-kiểm-chứng-kiểu--môi-trường-bằng-code-dart)

---

## 1. Giải đáp nhanh 3 thắc mắc cốt lõi về hệ thống kiểu của Dart

### Tại sao Dart không chia nhỏ `i8`, `i16`, `u32`, `f32` như Rust hay `byte`, `short`, `long` như Java?

Dart được thiết kế hướng đến phát triển ứng dụng đa nền tảng (UI, mobile, web, CLI) nên ưu tiên sự **gọn gàng và tránh phải ép kiểu số qua lại rườm rà**. Thay vì hàng chục kiểu số khác nhau, Dart gom toàn bộ về đúng 3 kiểu cốt lõi:

- **`num`**: Kiểu cha trừu tượng của cả số nguyên và số thực.
- **`int`**: Số nguyên (64-bit trên Native, 53-bit an toàn trên Web).
- **`double`**: Số thực dấu phẩy động 64-bit chuẩn IEEE 754.

Khi thực sự cần quản lý từng byte nhỏ gọn cho mảng dữ liệu lớn (ảnh, âm thanh, file nhị phân, buffer mạng), Dart tách riêng chúng vào thư viện **`dart:typed_data`** (`Uint8List`, `Int16List`, `Float32List`... — tương đương `TypedArray` trong JS/TS).

### "Mọi thứ trong Dart đều là Object" nghĩa là gì?

Khác với Java (phân tách primitive `int` với wrapper `Integer`) hay Rust (giá trị nguyên thủy trên Stack), trong Dart **mọi giá trị đều là một thể hiện (instance) của một class** và kế thừa từ `Object?` — kể cả `int`, `double`, `bool`, `Function` và `null`. Nhờ vậy, bạn có thể gọi trực tiếp phương thức trên số như `42.isEven`, `(-5).abs()` hay `3.14159.toStringAsFixed(2)`.

_(Về hiệu năng: trình biên dịch AOT/JIT của Dart vẫn tự động tối ưu unbox số nguyên và số thực ở tầng máy ảo/mã máy nên bạn không cần lo lắng về chi phí object cho biến thông thường)._

### Có khác biệt gì giữa Dart Native (Mobile/Desktop/CLI) và Dart Web (Flutter Web)?

**Có, và rất quan trọng với kiểu `int`:**

- **Dart Native (Android, iOS, Windows, macOS, Linux, CLI):** `int` là số nguyên có dấu **64-bit** thực thụ.
- **Dart Web (compile sang JavaScript):** Vì JS chỉ có duy nhất kiểu `number` (IEEE 754 64-bit float), `int` trong Dart Web thực chất được biểu diễn bằng số thực JS nên chỉ chính xác tuyệt đối tới $2^{53} - 1$.

---

## 2. Bảng tra cứu các kiểu số (Numeric Types)

### 2.1. Các kiểu số dựng sẵn (`dart:core`)

| Kiểu         | Nền tảng          |       Số bit        | Phạm vi giá trị                                                                              | Dễ nhớ trong thực tế                                | Tương đương JS/TS / Java / Rust                 |
| :----------- | :---------------- | :-----------------: | :------------------------------------------------------------------------------------------- | :-------------------------------------------------- | :---------------------------------------------- |
| **`int`**    | Native (VM / AOT) |     64 (có dấu)     | $-2^{63}$ đến $2^{63} - 1$<br>(`-9_223_372_036_854_775_808` đến `9_223_372_036_854_775_807`) | Khoảng $\pm 9.22 \times 10^{18}$ ($\pm 9.22$ tỷ tỷ) | `long` (Java), `i64` (Rust)                     |
| **`int`**    | Web (compile JS)  | 53 (nguyên an toàn) | $-(2^{53} - 1)$ đến $2^{53} - 1$<br>(`-9_007_199_254_740_991` đến `9_007_199_254_740_991`)   | Khoảng $\pm 9 \times 10^{15}$ ($\pm 9$ triệu tỷ)    | `number` trong vùng `MAX_SAFE_INTEGER` (JS/TS)  |
| **`double`** | Native & Web      |    64 (IEEE 754)    | $\pm 1.797 \times 10^{308}$ (độ chính xác ~15-17 chữ số có nghĩa)                            | Số thực dấu phẩy động tiêu chuẩn                    | `number` (JS/TS), `double` (Java), `f64` (Rust) |
| **`num`**    | Native & Web      |          —          | Kiểu cha chứa được cả `int` lẫn `double`                                                     | Dùng khi hàm nhận cả 2 loại số                      | `number` (JS/TS), `Number` (Java)               |
| **`BigInt`** | Native & Web      |    Tùy ý (Heap)     | Không giới hạn (chỉ phụ thuộc RAM)                                                           | Số siêu lớn, mật mã, ID 128-bit                     | `bigint` (JS/TS), `BigInteger` (Java)           |

> **Cảnh báo chung về `double` (giống JS/Java/Rust):** Vì tuân theo chuẩn nhị phân IEEE 754, `0.1 + 0.2` trong Dart cũng cho ra `0.30000000000000004`. **Không dùng `double` để lưu tiền tệ** cần độ chính xác tuyệt đối — hãy lưu bằng `int` ở đơn vị nhỏ nhất (đồng, cent) hoặc dùng package `decimal`.

---

### 2.2. Mẹo viết số (Number Literals) & Bẫy cần biết trong Dart 3

Từ Dart 3.6+, bạn có thể dùng dấu gạch dưới `_` để phân tách chữ số cho dễ đọc (giống JS/TS, Java và Rust):

```dart
final int budget = 1_500_000_000;      // 1.5 tỷ, dễ đọc hơn hẳn
final int hexColor = 0xFF_42_A5_F5;    // Hệ 16 (Hex), dùng cực nhiều cho mã màu Flutter
final double distance = 1.42e5;        // Ký pháp khoa học = 142000.0
final double price = 19_999.50;        // Gạch dưới cho số thực

// Ngoại lệ đặc biệt của Dart: gán integer literal trực tiếp cho biến kiểu double
final double height = 10;              // Hợp lệ! Dart tự hiểu là 10.0

// NHƯNG với biến int thì KHÔNG tự chuyển sang double:
final int width = 10;
// final double w = width;             // LỖI COMPILE: int không gán trực tiếp cho double
final double w = width.toDouble();     // Hợp lệ
```

> **Lưu ý khi chuyển từ JS/TS & Rust:** Dart **không có cú pháp literal cho hệ nhị phân (`0b1010`) hay hệ bát phân (`0o755`)**. Nếu cần viết số từ chuỗi nhị phân/bát phân, hãy dùng `int.parse('1010', radix: 2)` hoặc `int.parse('755', radix: 8)`.

---

## 3. Tràn số (Integer Overflow) trong Dart hoạt động thế nào?

Đây là điểm khác biệt lớn giữa **Dart**, **Rust** và **JavaScript**:

1. **Khi gán hằng số cố định vượt quá 64-bit:** Trình biên dịch báo lỗi **ngay lúc compile**:
   ```dart
   // final x = 9_223_372_036_854_775_808; // LỖI COMPILE: The integer literal can't be represented in 64 bits
   ```
2. **Khi phép tính bị tràn lúc chạy (Runtime) trên Dart Native:**
   - Khác với Rust (panic ngay ở chế độ Debug), **Dart KHÔNG báo lỗi hay ném Exception**. Thay vào đó, `int` 64-bit sẽ **âm thầm quay vòng (two's complement wrapping)** ở cả Debug lẫn Release (giống `long` của Java và chế độ Release của Rust):
   ```dart
   const int maxInt64 = 9_223_372_036_854_775_807; // 0x7FFFFFFFFFFFFFFF
   print(maxInt64 + 1); // In ra: -9223372036854775808 (âm thầm quay vòng sang số âm!)
   ```
3. **Khi chạy trên Dart Web (JS):**
   - Không quay vòng 64-bit, mà sau $2^{53} - 1$ sẽ bắt đầu **làm tròn mất độ chính xác từng đơn vị** giống hệt `number` của JavaScript (`9007199254740992 + 1 == 9007199254740992`).

### Giải pháp khi bài toán có nguy cơ tràn số

Dart không có các method `checked_add` / `saturating_add` như Rust. Khi cần tính toán số nguyên vượt ngưỡng 64-bit (hoặc muốn đồng nhất hành vi tuyệt đối giữa Mobile và Web với số lớn hơn $2^{53} - 1$), hãy dùng **`BigInt`**:

```dart
final a = BigInt.parse('9223372036854775807');
final b = a + BigInt.one;
print(b); // 9223372036854775808 (Chính xác tuyệt đối, không tràn trên cả Native lẫn Web)
```

---

## 4. Hệ thống kiểu đặc biệt & Đối chiếu TypeScript (`Object?`, `dynamic`, `void`, `Never`)

Nếu bạn đã quen TypeScript, đây là phần giúp bạn làm chủ hoàn toàn hệ thống kiểu Sound Null Safety của Dart 3 chỉ trong 1 phút.

### 4.1. Bảng ánh xạ trực tiếp Dart $\leftrightarrow$ TypeScript $\leftrightarrow$ Rust

| Kiểu trong Dart | Tương đương TypeScript           | Tương đương Rust          | Bản chất & Cách dùng đúng                                                                                                             |
| :-------------- | :------------------------------- | :------------------------ | :------------------------------------------------------------------------------------------------------------------------------------ |
| **`Object?`**   | `unknown`                        | —                         | **Top type (chứa được mọi thứ kể cả `null`) nhưng an toàn.** Phải kiểm tra kiểu (`if (x is String)`) trước khi gọi method riêng       |
| **`Object`**    | `{}` _(mọi giá trị khác `null`)_ | —                         | Kiểu cha của mọi giá trị **non-nullable**. Không cho phép gán `null`                                                                  |
| **`dynamic`**   | `any`                            | —                         | **Tắt kiểm tra kiểu lúc compile.** Gọi bừa method nào cũng không báo đỏ, sai sẽ crash ở runtime (`NoSuchMethodError`). Hạn chế tối đa |
| **`void`**      | `void`                           | `()` _(unit)_             | Biểu thị hàm không trả về giá trị có nghĩa (người gọi không nên dùng kết quả trả về)                                                  |
| **`Never`**     | `never`                          | `!` _(never)_             | **Bottom type.** Biểu thị hàm **không bao giờ kết thúc bình thường** (luôn `throw` lỗi hoặc vòng lặp vô tận)                          |
| **`Null`**      | `null`                           | `None` _(trong `Option`)_ | Kiểu duy nhất chỉ có 1 giá trị là `null`                                                                                              |

### 4.2. Cẩn thận: `var` KHÔNG phải là một kiểu dữ liệu

- **`var name = 'Dart';`**: `var` chỉ là từ khóa nhờ compiler suy luận kiểu. Sau dòng này, kiểu của `name` bị khóa cứng là `String` — gán `name = 123;` sẽ lỗi compile ngay lập tức.
- **Bẫy chết người:** Nếu viết `var x;` mà **không gán giá trị khởi tạo**, Dart sẽ ngầm gán kiểu **`dynamic`** cho `x`!
  - _Cách phòng tránh:_ Luôn bật `strict-inference: true` trong `analysis_options.yaml` và khai báo rõ kiểu (`String? x;`) nếu chưa khởi tạo ngay.

### 4.3. Ví dụ so sánh `Object?` và `dynamic`

```dart
Object? safeData = 'Flutter';
dynamic unsafeData = 'Flutter';

// safeData.toUpperCase();          // LỖI COMPILE: Object? không có method toUpperCase
if (safeData is String) {
  print(safeData.toUpperCase());    // Hợp lệ nhờ Type Promotion tự động
}

print(unsafeData.toUpperCase());    // Chạy được
// print(unsafeData.nonExistent()); // KHÔNG báo lỗi compile -> Crash runtime (NoSuchMethodError)!
```

### 4.4. Khi nào dùng kiểu `Never`?

Tương tự `never` trong TS và `!` trong Rust, khai báo hàm helper trả về `Never` giúp Dart Analyzer biết luồng chạy chắc chắn dừng lại tại đó (nhờ vậy rút gọn được việc kiểm tra `null`):

```dart
Never fail(String message) {
  throw ArgumentError(message);
}

int parsePositive(int? value) {
  if (value == null) fail('Giá trị không được null');
  // Dart tự biết xuống tới đây `value` chắc chắn là `int` (non-nullable)!
  return value * 2;
}
```

---

## 5. Giải tỏa nỗi lo "Tốn bộ nhớ": Khi nào dùng `dart:typed_data` & Bảng chọn kiểu thực chiến

### Sự thật về RAM trong Dart & Flutter

- **Với biến cục bộ, tham số hàm, trường trong Class/State:** Cứ dùng `int` và `double` tiêu chuẩn. Tiết kiệm vài byte ở biến đơn lẻ hoàn toàn không mang lại lợi ích hiệu năng nào.
- **Với mảng hàng trăm nghìn / hàng triệu phần tử số hoặc dữ liệu nhị phân (ảnh, file, socket, âm thanh):**
  Một `List<int>` thông thường trên hệ 64-bit tiêu tốn **8 bytes cho mỗi phần tử**. Nếu lưu ảnh 10 triệu byte bằng `List<int>`, bạn tốn tới **80 MB RAM**.
  Trong trường hợp này, hãy dùng **`dart:typed_data`** (giống `Uint8Array`, `Float32Array` ở JS/TS và `Vec<u8>`, `Vec<f32>` ở Rust):

| Kiểu trong `dart:typed_data`       |     Số bit / phần tử     | Phạm vi mỗi phần tử              | Tương đương JS / Rust       | Ứng dụng thực tế                                      |
| :--------------------------------- | :----------------------: | :------------------------------- | :-------------------------- | :---------------------------------------------------- |
| **`Uint8List`**                    | 8-bit không dấu (1 byte) | `0` đến `255`                    | `Uint8Array` / `Vec<u8>`    | Byte file, ảnh (`Image.memory`), mã hóa, gói tin mạng |
| **`Int8List`**                     |  8-bit có dấu (1 byte)   | `-128` đến `127`                 | `Int8Array` / `Vec<i8>`     | Dữ liệu nhị phân có dấu kích thước nhỏ                |
| **`Uint16List`** / **`Int16List`** |     16-bit (2 bytes)     | `0..65535` / `-32768..32767`     | `Uint16Array` / `Vec<u16>`  | Dữ liệu âm thanh PCM 16-bit, mã UTF-16                |
| **`Uint32List`** / **`Int32List`** |     32-bit (4 bytes)     | Khoảng $4.29$ tỷ / $\pm 2.14$ tỷ | `Uint32Array` / `Vec<u32>`  | Điểm ảnh RGBA 32-bit, chỉ mục đồ họa                  |
| **`Float32List`**                  |  32-bit thực (4 bytes)   | $\pm 3.4 \times 10^{38}$         | `Float32Array` / `Vec<f32>` | Đồ họa, Canvas/Shader, mô hình AI (TFLite)            |
| **`Float64List`**                  |  64-bit thực (8 bytes)   | $\pm 1.79 \times 10^{308}$       | `Float64Array` / `Vec<f64>` | Ma trận khoa học độ chính xác cao                     |

```dart
import 'dart:typed_data';

final bytes = Uint8List.fromList([255, 128, 0]); // Chỉ tốn đúng 3 bytes dữ liệu!
// Lưu ý: giá trị vượt 0..255 sẽ tự cắt bit theo modulo 256 (giống Uint8Array ở JS)
```

### Bảng chọn kiểu thực chiến (Cheat Sheet)

| Nhu cầu trong dự án Dart / Flutter                                 | Chọn kiểu nào?                              | Lý do                                                                |
| :----------------------------------------------------------------- | :------------------------------------------ | :------------------------------------------------------------------- |
| Số nguyên thông thường (tuổi, số lượng, index, tiền VNĐ)           | **`int`**                                   | Mặc định, nhanh, gọn, dư sức tới $\pm 9.22$ tỷ tỷ trên Native        |
| Tọa độ UI, kích thước Widget (`width`, `height`, `padding`), tỷ lệ | **`double`**                                | Chuẩn của toàn bộ Flutter Layout Engine                              |
| Hàm tiện ích nhận cả `int` và `double` (như `clamp`, tính tổng)    | **`num`**                                   | Linh hoạt mà vẫn đảm bảo an toàn kiểu                                |
| Số siêu lớn vượt $2^{53}-1$ cần đồng bộ Web & Mobile, mật mã       | **`BigInt`**                                | Chính xác tuyệt đối, không bị tràn hay mất chữ số                    |
| Buffer file, ảnh, stream byte mạng                                 | **`Uint8List`**                             | Nhẹ gấp 8 lần `List<int>`, tương thích chuẩn với `dart:io` & Flutter |
| Dữ liệu không rõ kiểu từ nguồn ngoài (JSON, API)                   | **`Object?`** (hoặc `Map<String, Object?>`) | An toàn hơn `dynamic`, ép kiểm tra kiểu trước khi dùng               |
| Trả về nhiều giá trị gọn nhẹ từ hàm (tọa độ, kết quả kèm lỗi)      | **Record** `(int, String)`                  | Không cần tạo class rác, bất biến, so sánh theo giá trị              |

---

## 6. Chuyển đổi & Ép kiểu dữ liệu (Conversion vs Casting)

Người chuyển từ JS/TS và Rust rất hay nhầm lẫn giữa **chuyển đổi giá trị (Conversion)** và **ép kiểu đối tượng (Type Casting)**. Trong Dart, 2 việc này tách bạch hoàn toàn:

### 6.1. Chuyển đổi giữa các kiểu số & chuỗi (Conversion)

Không dùng `as` để đổi kiểu số hay chuỗi. Luôn dùng các phương thức chuyển đổi tường minh:

```dart
// 1. int <-> double
final int a = 10;
final double b = a.toDouble();     // 10.0

final double pi = 3.99;
final int c1 = pi.toInt();         // 3 (cắt phần thập phân hướng về 0, giống pi.truncate())
final int c2 = pi.round();         // 4 (làm tròn gần nhất)
final int c3 = pi.floor();         // 3 (làm tròn xuống)
final int c4 = pi.ceil();          // 4 (làm tròn lên)

// 2. String -> int / double
final int n1 = int.parse('42');          // 42 (ném FormatException nếu chuỗi lỗi!)
final int? n2 = int.tryParse('abc');     // null (AN TOÀN — luôn ưu tiên cho input từ user)
final double? d1 = double.tryParse('3.14'); // 3.14

// 3. Số -> String
final String s1 = 42.toString();           // '42'
final String s2 = 3.14159.toStringAsFixed(2); // '3.14'
```

### 6.2. Kiểm tra & Ép kiểu trong cây kế thừa (`is` vs `as`)

- **Ưu tiên `is` (An toàn + Type Promotion):**
  ```dart
  void process(Object? input) {
    if (input is int) {
      print(input + 1); // Compiler tự động nâng kiểu input thành int
    }
  }
  ```
- **Dùng `as` (Kiểm tra ở runtime — dễ văng `TypeError`):**
  Chỉ dùng khi bạn chắc chắn kiểu dữ liệu thực tế lúc chạy (ví dụ trích xuất trường từ JSON đã rõ cấu trúc):
  ```dart
  final Map<String, Object?> json = {'id': 101, 'name': 'An'};
  final id = json['id'] as int; // Đúng kiểu -> 101. Nếu json['id'] là '101' -> ném TypeError!
  ```
  > **Nhắc lại bẫy từ Rust:** Viết `10 as double` trên Dart Native sẽ **crash runtime với `TypeError`** vì `int` không phải là lớp con của `double`. Phải viết `10.toDouble()`.

---

## 7. Tổng hợp các kiểu dữ liệu cốt lõi khác của Dart 3

### 7.1. Kiểu cơ bản khác

- **`bool`**: Chỉ nhận `true` hoặc `false`. Tuyệt đối **không có truthy/falsy** như JS (`if (0)` hay `if ('')` là lỗi biên dịch).
- **`String` (UTF-16 — giống JS/Java, khác UTF-8 của Rust):**
  - Dart **không có kiểu `char` riêng** (giống JS). Một ký tự đơn vẫn là `String` độ dài 1 (`'a'`).
  - Hỗ trợ nội suy chuỗi `$var` và `${expr}`, chuỗi thô không xử lý ký tự thoát `r'C:\Users\name'`, và chuỗi nhiều dòng `'''...'''`.
  - **Bẫy kinh điển với Emoji & UTF-16:** Vì `String` lưu chuỗi đơn vị mã UTF-16 (`codeUnits`), các ký tự nằm ngoài mặt phẳng BMP (như emoji) tốn **2 code units** (surrogate pair):
    ```dart
    const emoji = '\u{1F600}'; // Ký tự mặt cười Unicode U+1F600
    print(emoji.length);       // In ra: 2 (số UTF-16 code units, giống JS!)
    print(emoji.runes.length); // In ra: 1 (số Unicode code points UTF-32)
    ```
    _(Khi làm Flutter cần cắt chuỗi hay đếm ký tự hiển thị chính xác với mọi emoji phức tạp như cờ quốc gia hay emoji gia đình, hãy dùng package chuẩn `package:characters` — `text.characters.length`)._
- **`Symbol`**: Biểu diễn định danh (ví dụ `#mySymbol`), chủ yếu dùng nội bộ cho reflection hoặc API ít gặp, gần như không cần dùng trong code ứng dụng hằng ngày.

### 7.2. Kiểu gộp & Tập hợp (Records & Collections)

- **Records (Dart 3 — tương đương Tuple ở Rust & Object literal nhẹ ở TS):**
  Kiểu dữ liệu ẩn danh, **bất biến**, kích thước cố định, có thể chứa cả trường theo vị trí (_positional_) lẫn theo tên (_named_), và **tự động so sánh theo giá trị (value equality)**:

  ```dart
  // Positional record
  final (int, String) point = (10, 'A');
  print(point.$1); // 10 (lưu ý: đánh số từ $1, KHÔNG phải .0 như Rust!)

  // Named record
  final ({String name, int age}) user = (name: 'An', age: 25);
  print(user.name); // 'An'

  // Destructuring gọn gàng
  final (x, label) = point;
  final (:name, :age) = user;

  // Value equality tự động:
  print((1, 'a') == (1, 'a')); // true
  ```

- **`List<T>`** (tương đương `Array<T>` ở JS/TS, `ArrayList<T>` ở Java, `Vec<T>` ở Rust):
  - Mặc định là danh sách co giãn (_growable_): `final items = <String>['a', 'b'];`.
  - Có thể tạo danh sách độ dài cố định (không gọi được `.add()`/`.remove()`): `final fixed = List<int>.filled(5, 0);`.

- **`Set<T>`** (tương đương `Set<T>` ở JS/TS, `LinkedHashSet<T>` ở Java):
  - Tập hợp các phần tử duy nhất, **mặc định giữ nguyên thứ tự chèn**.
  - _Bẫy cú pháp:_ `{}` rỗng mặc định là **`Map<dynamic, dynamic>`**, không phải `Set`! Muốn tạo `Set` rỗng phải ghi rõ kiểu: `final ids = <int>{};` hoặc `final Set<int> ids = {};`.

- **`Map<K, V>`** (tương đương `Map` / Object từ điển ở JS/TS, `LinkedHashMap` ở Java):
  - Lưu cặp key-value, **mặc định giữ nguyên thứ tự chèn**:
    ```dart
    final scores = <String, int>{'An': 9, 'Binh': 8};
    final int? score = scores['An']; // Truy cập Map luôn trả về kiểu nullable (V?)
    ```

- **`Function` (First-class functions):**
  Hàm là một kiểu dữ liệu thực thụ, có thể gán cho biến, truyền vào tham số hoặc định nghĩa bí danh bằng `typedef`:
  ```dart
  typedef IntCallback = void Function(int value);
  ```

---

## 8. Mẹo tự kiểm chứng kiểu & môi trường bằng code Dart

Khác với Rust (có `std::mem::size_of` và `i32::MAX` lúc biên dịch), trong Dart bạn có thể dùng đoạn code nhỏ sau để kiểm tra kiểu runtime, giới hạn số thực và nhận biết code đang chạy trên **Native** hay **Web**:

```dart
void checkDartTypes() {
  const value = 42;
  const pi = 3.14;
  const record = (1, name: 'Dart');

  print('value type: ${value.runtimeType}');   // int
  print('pi type: ${pi.runtimeType}');         // double
  print('record type: ${record.runtimeType}'); // (int, {String name})

  // Các hằng số đặc biệt của double
  print('double.maxFinite = ${double.maxFinite}');
  print('double.minPositive = ${double.minPositive}');
  print('double.infinity = ${double.infinity}');
  print('double.nan.isNaN = ${double.nan.isNaN}');

  // Mẹo nhận biết Native vs Web trong thuần Dart:
  // Trên Native: 0 (int) và 0.0 (double) là 2 kiểu khác nhau -> false
  // Trên Web (JS): cả 0 và 0.0 đều là cùng 1 số JS number -> true
  const bool isRunningOnWeb = identical(0, 0.0);
  print('Đang chạy trên Web (JS): $isRunningOnWeb');
}
```

---

## Tóm tắt nhanh bỏ túi

1. **Chỉ có 3 kiểu số chính: `num`, `int`, `double`** (cộng thêm `BigInt` khi cần số siêu lớn).
2. **`int` là 64-bit có dấu trên Native** (quay vòng âm thầm khi tràn, không panic như Rust debug) và **53-bit an toàn trên Web**.
3. **Dart không có literal `0b` (nhị phân) hay `0o` (bát phân)**; hỗ trợ dấu gạch dưới `1_000_000` và hex `0xFF`.
4. **Dùng `Object?` (giống `unknown` ở TS) thay cho `dynamic` (`any`)**; tránh khai báo `var x;` không khởi tạo.
5. **Chỉ dùng `dart:typed_data` (`Uint8List`, `Float32List`...)** khi thao tác mảng số lớn hoặc dữ liệu nhị phân cần tối ưu RAM.
6. **Không dùng `as` để đổi kiểu số** $\rightarrow$ Dùng `.toInt()`, `.toDouble()`, `int.tryParse()`.
7. **`String` dùng UTF-16** (giống JS/Java, không có kiểu `char`), cần cẩn thận `.length` với emoji; **Record** đánh chỉ số từ `$1` và tự động so sánh theo giá trị.
