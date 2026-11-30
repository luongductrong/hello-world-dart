### Bài 0: Làm chủ Dart CLI, Cấu trúc Project & Quy trình hàng ngày

1. **`dart analyze`** — _Kiểm tra kiểu dữ liệu & bắt lỗi lint tĩnh_ (tương đương `cargo check` + `cargo clippy` hoặc `tsc` + `eslint`).
2. **`dart run`** — _Biên dịch JIT và chạy trực tiếp_ (tương đương `cargo run`).
   - `dart run`: tự động chạy file trùng tên package trong `bin/` (ví dụ `bin/hello_world_dart.dart`).
   - `dart run bin/ten_file.dart` hoặc viết tắt `dart run :ten_file`: chạy một entry point khác trong `bin/`.
   - Khi cần build ra file thực thi độc lập tối ưu tốc độ (AOT native binary, giống `cargo build --release`), dùng `dart compile exe bin/hello_world_dart.dart`.
3. **`dart format .`** — _Tự động chuẩn hóa định dạng toàn bộ project_ (tương đương `cargo fmt`).
4. **`dart test`** & **`dart pub add`** _(sẽ thực hành ở các chặng sau)_:
   - `dart test`: quét và chạy mọi file `*_test.dart` trong thư mục `test/`.
   - `dart pub add <tên_package>`: cài thêm thư viện ngoài vào `pubspec.yaml` (tương đương `cargo add` / `npm install`).

**Cấu trúc thư mục & Quy ước đặt tên:**

- `pubspec.yaml` / `pubspec.lock`: quản lý phiên bản SDK và dependencies (tương đương `Cargo.toml`/`Cargo.lock`).
- `analysis_options.yaml`: cấu hình bộ luật lint (`package:lints`).
- `bin/`: chứa các file entry point có `void main()`. Có thể tạo nhiều file bài tập độc lập (`bin/s1.dart`, `bin/s2.dart`...).
- `lib/`: chứa mã nguồn chính. File đại diện `lib/<tên_package>.dart` đóng vai trò public API (tương đương `src/lib.rs` hay `index.ts`), còn logic nội bộ đặt trong `lib/src/`.
- **Quy tắc đặt tên:** Toàn bộ tên package và file `.dart` bắt buộc dùng `snake_case` (luật lint `file_names`). Khi sang **Flutter**, thư mục `bin/` sẽ biến mất và entry point cố định là `lib/main.dart`.

**Nhịp làm việc chuẩn:**
Gõ code (theo dõi cảnh báo từ Dart extension) -> Lưu (`Ctrl + S` tự format) -> `dart analyze` -> `dart run`.

---

### Bài 1.1: Biến (`var` / `final` / `const`) & Hệ thống Kiểu cơ bản

#### 1. `var` vs `final` vs `const`

- **`var`:** Biến có thể gán lại nhưng **khóa chặt kiểu** theo giá trị khởi tạo (tương đương `let` TS / `let mut` Rust). Tránh viết `var x;` không khởi tạo vì Dart sẽ đẩy kiểu về `dynamic`.
- **`final`:** Chỉ gán **1 lần lúc runtime** (tương đương `const` JS/TS / `let` Rust). Nếu là `List`/`Map`, vẫn có thể thêm/sửa phần tử bên trong (như `finalTags.add(...)`).
- **`const`:** Hằng số **compile-time** và **bất biến sâu (deeply immutable)**.
  - **Canonicalization:** Hai biến `const` cùng giá trị trỏ về chung 1 địa chỉ bộ nhớ (`identical(a, b) == true`), còn `final` tạo 2 vùng nhớ riêng (`identical(c, d) == false`). Đây là cơ chế giúp Flutter bỏ qua rebuild Widget khi gắn `const`.
  - **Lưu ý bẫy static type:** `const ['a']` vẫn có kiểu tĩnh là `List<String>` (Dart không có kiểu `readonly List` riêng), nên gọi `.add()` lên list `const` sẽ **không bị `dart analyze` báo lỗi** mà chỉ nổ `UnsupportedError` ở runtime.

#### 2. Số, Phép chia & Chuỗi

- Số chia thành `int` (64-bit native, hỗ trợ phân cách `3_600`) và `double` (IEEE 754), chung kiểu cha `num`.
- **Phép chia:** `/` **luôn trả về `double`** (kể cả `10 / 2` ra `5.0`). Muốn chia lấy phần nguyên (ra `int`) bắt buộc dùng `~/` (ví dụ `totalSeconds ~/ 3_600`).
- **String interpolation:** Biến đơn dùng `$x`, biểu thức hoặc khi có chữ cái dính sát ngay sau tên biến thì dùng `${hours}h`.
- **Boolean:** Điều kiện `if` bắt buộc là `bool` thuần, không có truthy/falsy như JS.

#### 3. Bộ ba `var` vs `Object?` vs `dynamic`

- **`var`:** Suy luận kiểu tĩnh tại thời điểm khai báo, kiểm tra kiểu đầy đủ ở compile-time.
- **`Object?` (tương đương `unknown` trong TS):** Chứa được mọi kiểu dữ liệu kể cả `null`, nhưng không cho gọi method trực tiếp — phải kiểm tra kiểu (`if (val is String)`) để kích hoạt **Type Promotion** rồi mới thao tác.
- **`dynamic` (tương đương `any` trong TS):** Tắt hoàn toàn kiểm tra kiểu tĩnh, mất gợi ý và tô màu method trong IDE, sai tên hàm chỉ nổ `NoSuchMethodError` ở runtime. Chỉ dùng khi bất khả kháng (như parse JSON thô).

---
