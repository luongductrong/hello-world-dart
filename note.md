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
