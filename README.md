# Lộ trình học Dart qua thực hành (Interactive Roadmap)

> **Phương pháp:** Học qua **trao đổi + viết code chạy thử ngay**, mỗi khái niệm gắn với bài toán thực tế và gợi ý từ Dart Analyzer. Không đọc tài liệu chay từ đầu đến cuối.
> **Mục tiêu:** Nắm vững Dart 3 cốt lõi và tư duy khai báo để bước thẳng sang Flutter.
> **Nền tảng đối chiếu:** **JavaScript/TypeScript & React** (mạnh), **Rust** (vừa hoàn thành), **Java** (khá), **C** (cơ bản).
> **Đồng hành & Hướng dẫn (AI Mentor):** Gemini 4 Neon

## Chặng 0: Bộ công cụ Dart CLI & Môi trường

- [x] Cài đặt Dart SDK 3.14.0 (thông qua bộ công cụ Flutter) và xác nhận `dart --version`
- [x] Khởi tạo project thuần Dart (`dart create`), hiểu cấu trúc `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml` và quy ước thư mục `bin/`, `lib/`, `test/`
- [x] Nắm quy trình lệnh hàng ngày: `dart run`, `dart analyze` (tương đương ESLint / Clippy), `dart format`, `dart pub add` _(riêng `dart test` sẽ thực hành kỹ ở Chặng 5)_
- [x] Cấu hình extension Dart trong IDE và làm quen với bộ luật lint mặc định (`package:lints`)

## Chặng 1: Cú pháp cốt lõi, Hệ thống Kiểu & Sound Null Safety

- [x] Biến và tính bất biến: `var`, `final`, `const` — phân biệt rõ runtime `final` và compile-time `const` (khác với `const` trong JS và là nền tảng tối ưu hiệu năng Widget trong Flutter)
- [x] Kiểu dữ liệu cơ bản (`int`, `double`, `num`, `String` interpolation, `bool`) và bộ ba dễ nhầm: `var` vs `Object?` vs `dynamic` (đối chiếu với `any` và `unknown` của TypeScript)
- [x] Sound Null Safety: `T` vs `T?`, các toán tử `?.`, `??`, `??=`, `!`, cơ chế type promotion và từ khóa `late` (khi nào nên dùng, khi nào dễ gây lỗi runtime)
- [ ] Hàm & Tham số kiểu Dart: arrow syntax `=>`, **named parameters** (`{required String title, int? count}`) và optional positional parameters (`[int x = 0]`) — cú pháp cốt lõi để xây dựng cây Widget trong Flutter
- [ ] Điều khiển luồng cơ bản & Cascade notation (`..`, `?..`)
- [ ] **Bài tập kết Chặng 1:** Công cụ CLI tạo & kiểm tra cấu hình ứng dụng (kết hợp `final`/`const`, null safety, named parameters, cascade notation và nhập xuất qua `dart:io`)

## Chặng 2: Collections & Tư duy Khai báo (Declarative UI Mindset)

- [ ] `List<T>`, `Set<T>`, `Map<K, V>` và bản chất **lazy** của `Iterable<T>` (đối chiếu với Iterator của Rust và sự khác biệt với Array eager của JavaScript)
- [ ] Cú pháp khai báo đặc trưng của Dart cho Flutter: **Collection `if`**, **Collection `for`** và Spread operator (`...`, `...?`) — đối chiếu trực tiếp với cách render điều kiện và danh sách trong JSX của React
- [ ] Biến đổi dữ liệu theo hướng hàm: `.map()`, `.where()`, `.fold()`, `.expand()`, `.any()`, `.every()` và cách chốt dữ liệu với `.toList()`
- [ ] **Bài tập kết Chặng 2:** Trình sinh cây Menu / Danh sách hiển thị động từ dữ liệu người dùng và phân quyền (áp dụng Collection `if`/`for`, null-aware spread và chuỗi xử lý `Iterable`)

## Chặng 3: OOP kiểu Dart — Class, Constructor, Mixin & Extension

- [ ] Class, thuộc tính và phạm vi đóng gói theo cấp **library** (quy ước tiền tố `_` thay cho từ khóa `private`/`protected` của Java/TS)
- [ ] Hệ thống Constructor đặc thù của Dart: initializing formals (`this.field`), **Named Constructors** (`User.fromJson`), Initializer List (`: assert(...)`), **`const` Constructor** (quan trọng cho Flutter rebuild) và **`factory` Constructor**
- [ ] Kế thừa & Đa hình: `extends`, `abstract class`, `implements` (mọi class trong Dart đều đóng vai trò implicit interface), getter/setter và `@override`
- [ ] **Mixins** (`mixin ... on ...`, `with`) và **Extension Methods** (`extension ... on ...`) — hai công cụ tái sử dụng logic xuất hiện dày đặc trong các codebase Flutter thực tế
- [ ] **Bài tập kết Chặng 3:** Mô phỏng hệ thống Giỏ hàng / Phân quyền mini (áp dụng `const` constructor, `factory`/`fromJson`, mixin chia sẻ hành vi và extension tiện ích)

## Chặng 4: Dart 3 Hiện đại — Records, Patterns, Sealed Classes & Xử lý lỗi

- [ ] **Records** (`(int, String)`, `({bool ok, String message})`): kiểu dữ liệu bất biến gọn nhẹ, so sánh theo giá trị (value equality) và trả về nhiều giá trị từ hàm
- [ ] **Class Modifiers** (`sealed`, `final`, `base`, `interface`) và Enhanced `enum` — trọng tâm là dùng `sealed class` để mô hình hóa Algebraic Data Types (tương đương `enum` mang dữ liệu của Rust)
- [ ] **Pattern Matching & Switch Expressions**: destructuring Object/Record/List/Map, điều kiện `when`, `if-case` và cơ chế kiểm tra vét cạn (exhaustiveness checking) ở compile-time
- [ ] Generics (`<T extends ...>`) & Xử lý lỗi: phân biệt `Exception` vs `Error`, `try / on SpecificException catch (e, st) / finally`, `rethrow`, và cách tự xây dựng pattern `Result<T, E>` bằng `sealed class` (chuyển giao tư duy xử lý lỗi tường minh từ Rust)
- [ ] **Bài tập kết Chặng 4:** Bộ quản lý trạng thái gọi API (`Loading` / `Success` / `Failure`) sử dụng `sealed class`, `Record` và `switch` expression (tư duy nền cho BLoC / Riverpod trong Flutter)

## Chặng 5: Bất đồng bộ (Async), Stream, Isolates & Mini-Project Tổng hợp

- [ ] Buổi 5.1: Event Loop trong Dart (Microtask queue vs Event queue — đối chiếu JS) và `Future<T>`, `async`/`await`, `Future.wait`, xử lý lỗi bất đồng bộ
- [ ] Buổi 5.2: **`Stream<T>`** — nền tảng của `StreamBuilder`, BLoC và dữ liệu realtime (`async*`, `yield`, `listen`, `StreamController`, Single-subscription vs Broadcast stream)
- [ ] Buổi 5.3: Tổng quan về **Isolates** (`Isolate.run()`) — mô hình đa luồng không chia sẻ bộ nhớ (đối chiếu Web Workers của JS và OS Thread của Rust để hiểu cách tránh giật khung hình trong Flutter)
- [ ] Buổi 5.4: Tổ chức code (`import` với `show`/`hide`/`as`, barrel file `export`, nắm khái niệm `part`/`part of`), JSON serialization (`dart:convert`) và viết Unit Test với `package:test` (`dart test`)
- [ ] Buổi 5.5: **Mini-Project Capstone Chặng 5:** Ứng dụng CLI Quản lý & Theo dõi Tác vụ bất đồng bộ (tích hợp `Future`/`Stream`, đọc ghi JSON với `fromJson`/`toJson`, quản lý trạng thái bằng `sealed class`, đẩy tác vụ nặng sang `Isolate.run` và có bộ Unit Test hoàn chỉnh)
