### Bài 0: Làm chủ Dart CLI, Cấu trúc Project & Quy trình hàng ngày

1. **`dart analyze`** — _Kiểm tra kiểu dữ liệu & bắt lỗi lint tĩnh_ (tương đương `cargo check` + `cargo clippy` hoặc `tsc` + `eslint`).
2. **`dart run`** — _Biên dịch JIT và chạy trực tiếp_ (tương đương `cargo run`).
   - `dart run`: tự động chạy file trùng tên package trong `bin/` (ví dụ `bin/hello_world.dart`).
   - `dart run bin/ten_file.dart` hoặc viết tắt `dart run :ten_file`: chạy một entry point khác trong `bin/`.
   - Khi cần build ra file thực thi độc lập tối ưu tốc độ (AOT native binary, giống `cargo build --release`), dùng `dart compile exe bin/hello_world.dart`.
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

### Bài 1.2: Sound Null Safety & Từ khóa `late`

#### 1. Sound Null Safety (`T` vs `T?`)

- Khác với TypeScript (chỉ kiểm tra lúc compile), Dart bảo đảm **an toàn null từ compile-time tới runtime**: biến kiểu `String` không bao giờ chứa `null`; muốn cho phép `null` phải khai báo `String?` (biến cục bộ nullable mặc định là `null`).
- **Bộ toán tử xử lý null:**
  - `?.` và `?[]`: truy cập thuộc tính/phần tử an toàn (trả về `null` nếu vế trái `null`).
  - `??`: giá trị dự phòng khi vế trái `null` (thay cho `||` bên JS vì `||` trong Dart chỉ nhận `bool`).
  - `??=`: chỉ gán giá trị nếu biến hiện tại đang `null`.
  - `!` (Null assertion): khẳng định biến khác `null` (giống `!` TS / `.unwrap()` Rust). Nếu sai, ném `TypeError` ngay tại vị trí dấu `!`.

#### 2. Flow Analysis & Type Promotion

- Khi kiểm tra `if (x == null) return;` hoặc `if (x != null)`, trình biên dịch tự động thăng cấp (promote) biến cục bộ từ `T?` thành `T` ở các dòng sau đó mà không cần dùng thêm `?.` hay `!`.
- **Giới hạn cần nhớ:** Type promotion mặc định chỉ áp dụng cho **biến cục bộ** (và private `final` field bắt đầu bằng `_`), không tự áp dụng cho public field của class (do getter có thể bị override).

#### 3. Từ khóa `late`

- **Khởi tạo trễ:** Khai báo biến non-nullable chưa gán giá trị ngay (`late String sessionId;`) để gán sau (thường dùng trong `initState()` của Flutter). Nếu đọc trước khi gán sẽ gây `LateInitializationError` ở runtime.
- **Khởi tạo lười (Lazy):** Kết hợp `late final config = loadConfig();` — biểu thức vế phải **chưa chạy** lúc khai báo mà chỉ thực thi đúng 1 lần duy nhất khi biến được đọc lần đầu tiên.

---

### Bài 1.3: Hàm, Tham số kiểu Dart & Cascade Notation

#### 1. Hàm & Cú pháp Arrow (`=>`)

- Arrow `=> expr;` chỉ dùng cho **1 biểu thức đơn** (tự động `return`), không dùng khối `{ ... }` nhiều dòng như JS/TS.
- **Bẫy từ JS/TS sang:** Viết `() => { 'a': 1 }` sẽ bị hiểu là trả về `Map`/`Set` chứ không phải thân hàm. Hàm nhiều dòng thì bỏ `=>` và dùng `{ ... }`.
- **Function tear-off:** Truyền thẳng tên hàm khi trùng chữ ký (ví dụ `list.forEach(print);`) thay vì bọc closure `(x) => print(x)`.

#### 2. Hệ thống Tham số (Named vs Optional Positional)

- **Named parameters `{ ... }` (Cốt lõi của Flutter Widgets):** Mặc định là tùy chọn (`T?` hoặc có giá trị mặc định `= default`). Muốn ép buộc truyền thì thêm `required` ở đầu. Khi gọi có thể truyền theo bất kỳ thứ tự nào miễn đúng tên.
- **Optional positional parameters `[ ... ]`:** Truyền theo đúng thứ tự vị trí, được phép bỏ qua từ phải sang trái (ví dụ `[double discount = 0.0, double tax = 0.1]`).
- **Lưu ý:** Một hàm chỉ được chọn dùng `{ ... }` **hoặc** `[ ... ]`, không trộn chung cả hai.

#### 3. Cascade Notation (`..` và `?..`) & Format số thực

- **`..` (Cascade):** Gọi liên tiếp nhiều method/gán thuộc tính lên cùng một đối tượng mà **vẫn giữ nguyên tham chiếu gốc** (rất tiện cho `StringBuffer`, `List`, builder pattern).
- **`?..` (Null-aware cascade):** Đặt ở mắt xích đầu tiên; nếu đối tượng gốc là `null`, toàn bộ chuỗi cascade phía sau tự động bỏ qua an toàn mà không ném lỗi.
- **`.toStringAsFixed(n)`:** Làm tròn và chuyển `num` (`int`/`double`) sang `String` với đúng `n` chữ số thập phân (ví dụ `110.00000000000001.toStringAsFixed(2)` -> `'110.00'`), dùng để né sai số hiển thị số thực IEEE 754 khi in tiền tệ hoặc tỷ lệ.

---

### Bài tập kết Chặng 1: Nhập xuất Console (`dart:io`) & Parse kiểu an toàn

1. **Đọc/Ghi Console (`dart:io` & `dart:convert`):**
   - `stdout.write('...')`: in chuỗi ra màn hình mà **không tự xuống dòng** (dùng cho lời nhắc nhập liệu).
   - `stdin.readLineSync(encoding: utf8)`: đọc 1 dòng từ bàn phím (trả về `String?`). Truyền `encoding: utf8` (từ `dart:convert`) giúp đọc tiếng Việt có dấu trên Windows không bị lỗi font.
   - Rút gọn chuẩn hóa input: `final input = stdin.readLineSync(encoding: utf8)?.trim() ?? '';`.
2. **Ép kiểu chuỗi sang số an toàn (`tryParse`):**
   - `int.tryParse(str)` và `double.tryParse(str)`: trả về `null` nếu chuỗi không hợp lệ thay vì ném `FormatException` như `int.parse(str)` (tương tự `.parse().ok()` bên Rust).
   - Kết hợp với `??` để fallback về giá trị mặc định gọn gàng: `final port = int.tryParse(rawPort) ?? defaultPort;`.

---

### Bài 2.1: Collections (`List`, `Set`, `Map`) & Bản chất Lazy của `Iterable<T>`

#### 1. Bộ ba Collection cốt lõi & Các hàm khởi tạo / cập nhật hữu ích

- **`List<T>`:** Mảng động theo thứ tự; truy cập ngoài biên (`list[99]`) ném `RangeError`.
  - **`List.generate(int length, E Function(int index) generator, {bool growable = true})`:** Tạo nhanh một danh sách gồm `length` phần tử bằng cách chạy hàm `generator` cho từng chỉ số `0 .. length - 1` (ví dụ `List.generate(10, (i) => i + 1)` -> `[1, 2, ..., 10]`). Rất hay dùng để sinh danh sách Widget động hoặc dữ liệu mẫu.
- **`Set<T>`:** Không chứa phần tử trùng lặp, duy trì thứ tự chèn (`LinkedHashSet`).
- **`Map<K, V>`:** Bảng key-value; truy cập `map[key]` trả về `V?`.
  - `map.putIfAbsent(key, () => defaultValue)`: chỉ chèn nếu key chưa tồn tại (trả về giá trị hiện có hoặc mới chèn).
  - `map.update(key, (oldVal) => newVal, ifAbsent: () => initVal)`: cập nhật giá trị dựa trên giá trị cũ.
- **Bẫy dấu ngoặc nhọn `{}` rỗng:** Viết `final x = {};` luôn bị suy luận là `Map<dynamic, dynamic>`, **không** phải `Set`. Muốn tạo `Set` rỗng bắt buộc ghi rõ kiểu: `final s = <String>{};`.

#### 2. Bản chất Lazy của `Iterable<T>` (Giống `Iterator` Rust, khác `Array` JS)

- Các hàm biến đổi trên `Iterable` như `.where()` (lọc), `.map()` (biến đổi), `.take(n)`, `.skip(n)`, `.whereType<T>()` (lọc an toàn theo kiểu) đều chạy **lazy** — chưa thực thi ngay khi gọi mà chỉ tạo pipeline.
- Pipeline chỉ chạy khi gặp **thao tác tiêu thụ** (`.toList()`, `.toSet()`, `.fold()`, `.first`, vòng lặp `for-in`), giúp tận dụng **short-circuiting** (ví dụ `.take(2).toList()` dừng ngay khi đủ 2 phần tử thỏa mãn).
- **Cộng dồn với `.fold<R>(initialValue, (acc, item) => acc + ...)`:** Tương đương `.reduce(fn, init)` bên JS; trả về giá trị cộng dồn mới mà không cần gán lại `acc += ...`.

---

### Bài 2.2: Tư duy Khai báo — Collection `if`, Collection `for` & Spread

1. **Collection `if` / `else` (Tương đương `{cond && <Comp/>}` trong React JSX):**
   - Đặt trực tiếp bên trong literal của `List`, `Set` hoặc `Map` (không dùng dấu ngoặc nhọn `{ ... }` bao thân lệnh như `if` thông thường).
   - Muốn chèn nhiều phần tử cùng lúc theo điều kiện, kết hợp với spread: `if (isAdmin) ...['Mục 1', 'Mục 2'],`.
2. **Collection `for` (Tương đương `.map()` render danh sách trong JSX):**
   - Duyệt và tạo phần tử trực tiếp trong collection literal, có thể lồng nhiều tầng `for` và `if`:

```dart
final activeTeams = <String>[
  for (final team in teams)
    if (team['active'] == true) 'Team: ${team['name']}',
];
```

3. **Spread (`...`, `...?`) & Null-aware Elements (`?expr` — Dart 3.8+):**
   - `...list`: trải toàn bộ phần tử của collection khác vào collection hiện tại.
   - `...?nullableList`: trải an toàn, tự động bỏ qua nếu collection nguồn là `null`.
   - `?nullableItem` / `'key': ?nullableValue`: chèn 1 phần tử đơn hoặc 1 cặp key-value vào `List` / `Set` / `Map` nếu giá trị khác `null`, tự bỏ qua nếu `null`.

4. **Các hàm kiểm tra & làm phẳng trên `Iterable<T>`:**
   - `.expand((x) => [...])`: biến mỗi phần tử thành một `Iterable` con rồi trải phẳng thành 1 luồng duy nhất (tương đương `.flatMap()` của JS).
   - `.any((x) => cond)` / `.every((x) => cond)`: kiểm tra tồn tại / toàn bộ thỏa điều kiện, đều hỗ trợ short-circuiting.

---

### Bài tập kết Chặng 2: `typedef` & Tối ưu Pipeline `Iterable`

1. **Đặt bí danh kiểu với `typedef` (tương đương `type` alias trong TypeScript):**
   - Dùng để rút gọn các kiểu dữ liệu phức tạp hoặc lồng nhau (ví dụ `typedef ModuleData = Map<String, Object>;`), giúp chữ ký hàm ngắn gọn và dễ bảo trì hơn.
2. **Nguyên tắc chốt dữ liệu khi tái sử dụng `Iterable`:**
   - Vì `.where()`, `.map()` là **lazy**, nếu kết quả lọc cần dùng cho nhiều phép tính tiếp theo (đếm `.length`, trải `.expand()`, cộng dồn `.fold()`, kiểm tra `.every()`), hãy gọi `.toList()` một lần để chốt dữ liệu, tránh duyệt lặp lại điều kiện lọc nhiều lần.
3. **Khai báo cây phân cấp bằng Collection `for` + `if` + Spread `...`:**
   - Có thể lồng nhiều tầng `for` bên trong `...[...]` để sinh cấu trúc cha-con ngay trong một `List` literal duy nhất mà không cần tạo mảng tạm rồi gọi `.add()`.

---

### Bài 3.1: Class, Library Privacy & Hệ thống Constructor trong Dart

#### 1. Đóng gói theo cấp Library (`_`) & Khởi tạo đối tượng

- Khởi tạo object không cần từ khóa `new` (`Product(...)`).
- **Library Privacy:** Dart không có `public` / `private` / `protected`. Mọi biến, hàm, class bắt đầu bằng dấu gạch dưới `_` (ví dụ `_tag`, `_internal`) đều là **private theo cấp file `.dart` (library)** — các class khác nằm chung file vẫn truy cập được, nhưng file khác `import` vào sẽ bị chặn.
- Mọi field public tự động sinh sẵn getter (và setter nếu không phải `final`).

#### 2. 5 kiểu Constructor đặc thù

1. **Initializing formals (`this.field`):** Gán trực tiếp tham số vào field ngay trên chữ ký constructor (`const Product({required this.id, this.inStock = true})`), không cần viết thân hàm `this.id = id;`.
2. **Initializer List (`:`):** Chạy **trước** thân constructor, dùng để gán các field `final` từ dữ liệu tính toán (như trong `fromJson`) hoặc kiểm tra điều kiện bằng `assert(...)`.
   - _Lưu ý CLI:_ Lệnh `dart run` mặc định bỏ qua `assert`; muốn bật kiểm tra phải chạy `dart run --enable-asserts` (bên Flutter debug mode mặc định bật sẵn).
3. **Redirecting Constructor (`: this(...)`):** Ủy quyền khởi tạo sang một constructor khác trong cùng class (ví dụ `Product.free(...) : this(id: id, name: name, price: 0.0);`).
4. **Named Constructor (`ClassName.ten(...)`):** Đặt tên riêng cho từng kịch bản khởi tạo (như `Product.fromJson(Map<String, Object?> json)`). Không thể gắn `const` nếu bên trong có thao tác runtime như tra cứu `Map` hay gọi `.toDouble()`.
5. **`const` & `factory` Constructor:**
   - `const`: Yêu cầu **100% field phải là `final`**, giúp các instance trùng giá trị dùng chung 1 vùng nhớ (`identical(a, b) == true`).
   - `factory`: Không tự tạo instance mới mà trả về một đối tượng có sẵn (cache/Singleton) hoặc subclass; không truy cập được `this` bên trong.

---

### Bài 3.2: Kế thừa (`extends`), `abstract class`, Implicit Interface (`implements`) & Super Parameters

1. **`extends` & Super Parameters (`super.field`):**
   - Dart chỉ hỗ trợ **đơn kế thừa** (1 class con `extends` tối đa 1 class cha).
   - **Super Parameters:** Cho phép chuyển tiếp trực tiếp tham số từ constructor con lên constructor cha (`const CreditCard({required super.ownerName})`) mà không cần viết `: super(ownerName: ownerName)`. Lưu ý: loại tham số (positional vs named) ở con và cha phải khớp nhau.
2. **`abstract class`:**
   - Không thể khởi tạo trực tiếp; có thể chứa lẫn lộn abstract method/getter (không thân hàm, bắt buộc con cài đặt) và concrete method (đã cài đặt sẵn để con thừa hưởng qua `extends`).
3. **Implicit Interface (`implements`):**
   - Mọi `class` bình thường trong Dart đều tự động đóng vai trò là một **interface**.
   - `class B implements A`: không kế thừa bất kỳ dòng code nào của `A`, mà bắt buộc `@override` lại 100% chữ ký public (fields/getters/setters/methods) của `A`. Một class có thể `implements` nhiều class cùng lúc.
   - Kết hợp `if (obj is SomeInterface)` để gọi hành vi riêng theo kiểu đa hình an toàn nhờ Type Promotion.
4. **Getters & Setters (`get` / `set`):**
   - Định nghĩa thuộc tính tính toán (`String get maskedNumber => ...;`), khi truy cập không dùng cặp ngoặc `()`.
5. **Giới hạn Type Promotion với Interface độc lập (Khác TypeScript):**
   - Dart chỉ promote biến `x` từ kiểu `T` sang `S` khi `S` **là kiểu con của `T`** (`S <: T`). Nếu `S` là một interface độc lập không kế thừa `T`, lệnh `if (x is S)` sẽ **không** promote `x` (vì Dart không có intersection type `T & S`).
   - **Cách xử lý chuẩn Dart 3:** Dùng pattern matching `if (x case S alias) { alias.method(); }` để tạo biến mới mang kiểu `S`, hoặc ép kiểu tường minh `(x as S).method()`.

---

### Bài 3.3: Mixins & Extension Methods

1. **Mixin (`mixin`, `with`, `on`):**
   - Dùng để tái sử dụng hành vi (method + state) theo chiều ngang mà không cần kế thừa đơn. Mixin **không có constructor** và không thể khởi tạo trực tiếp.
   - `mixin A on Base`: ràng buộc mixin `A` chỉ được gắn vào class kế thừa/implement `Base`, nhờ đó bên trong `A` gọi được các method và `super.method()` của `Base`.
   - **Thứ tự Linearization (Last-win):** Trong `class C extends Base with M1, M2`, `M2` bọc ngoài cùng. Khi gọi `super.render()`, luồng chạy đi ngược từ phải sang trái: `M2 -> M1 -> Base`.
   - Kiểm tra kiểu bằng `obj is MyMixin` hoạt động bình thường như interface.

2. **Extension Methods (`extension Name on Type`):**
   - Bổ sung getter/method/operator cho các kiểu có sẵn (kể cả kiểu built-in như `num`, `DateTime` hoặc kiểu nullable như `String?`) mà không cần sửa source code gốc hay bọc wrapper class.
   - **Static Dispatch (Khác prototype của JS):** Extension được phân giải hoàn toàn ở **compile-time** dựa trên kiểu tĩnh. Gọi extension method trên biến `dynamic` sẽ văng `NoSuchMethodError` ở runtime.
   - Extension không có tên (`extension on Type`) chỉ dùng được nội bộ trong cùng file (private theo library); muốn export ra ngoài bắt buộc phải đặt tên.
   - Trong extension trên kiểu nullable (`on T?`), `this` không thể promote trực tiếp — luôn gán vào biến cục bộ `final value = this;` trước khi kiểm tra `null`.

---

### Bài tập kết Chặng 3: Class Modifiers & Template Method Pattern với Mixin

#### 1. Bảng Dart 3 Class Modifiers (Kiểm soát kế thừa ngoài Library)

| Modifier                   | Ý nghĩa & Quy tắc sử dụng                                                                                            |
| :------------------------- | :------------------------------------------------------------------------------------------------------------------- |
| `abstract class`           | Không thể khởi tạo trực tiếp; có thể chứa cả abstract lẫn concrete members.                                          |
| `interface class`          | Có thể khởi tạo trực tiếp, nhưng ở **ngoài file (library)** chỉ được `implements`, cấm `extends`.                    |
| `abstract interface class` | Chuẩn mực để định nghĩa **Interface thuần túy** trong Dart 3 (không khởi tạo được, bên ngoài chỉ được `implements`). |
| `base class`               | Cho phép `extends` (để bảo toàn cài đặt gốc/constructor), cấm `implements` ở bên ngoài library.                      |
| `final class`              | Khóa hoàn toàn cây kế thừa: bên ngoài library cấm cả `extends` lẫn `implements`.                                     |

#### 2. Mixin gọi `super` trên Getter/Method trừu tượng

- Bên trong `mixin M on Base`, từ khóa `super.member` **bắt buộc** phải trỏ tới một cài đặt **cụ thể (concrete)** đã có thân hàm trên `Base` (nếu trỏ tới abstract member sẽ bị compiler báo lỗi).
- **Giải pháp (Template Method Pattern):** Trên class cha `Base`, tách thành 1 abstract getter cho lớp con cài đặt (`int get baseSubtotal;`) và 1 concrete getter làm điểm neo (`int get subtotal => baseSubtotal;`). Khi đó `mixin` có thể `@override int get subtotal` và gọi `super.subtotal` hợp lệ để bọc thêm logic xử lý bên ngoài.

---

### Bài 4.1: Records & Destructuring Patterns

#### 1. Records (Kiểu tổng hợp ẩn danh, bất biến)

- **3 dạng khai báo:**
  - Positional: `(int, String)` -> truy cập qua `.$1`, `.$2` (đánh số từ 1, khác Rust từ `.0`). Record 1 phần tử bắt buộc có dấu phẩy: `(42,)`.
  - Named: `({bool ok, String message})` -> truy cập qua `.ok`, `.message`.
  - Hybrid: `(bool, {String reason})` -> kết hợp cả hai.
- **Value Equality & `hashCode` tự động:** Hai Record bằng nhau (`==`) khi cùng cấu trúc kiểu và từng trường tương ứng bằng nhau. Với Named Record, **tên trường là một phần của kiểu**, còn **thứ tự khai báo không ảnh hưởng** (`(x: 1, y: 2) == (y: 2, x: 1)` là `true`).
- **Ứng dụng thực tế:** Trả về nhiều giá trị từ hàm gọn nhẹ, làm **composite key cho `Map`** (không cần tạo class và override `==`/`hashCode`) hoặc làm tham số truyền vào Provider trong Flutter (Riverpod).

#### 2. Destructuring Patterns & Wildcard `_`

- **Record:** `final (isValid, :reason) = res;` (dấu `:` bóc trường trùng tên; muốn đổi tên dùng `reason: myReason`).
- **Object (mọi `class`):** `final ServerConfig(:host, port: serverPort) = config;` — bóc trực tiếp qua các public getter của class.
- **List & Map:** `final [first, _, third, ...rest] = list;` (dùng `...` gom phần còn lại; lưu ý List/Map destructuring kiểm tra độ dài/key ở **runtime**, không khớp sẽ ném `StateError`).
- **Wildcard `_` (Dart 3.7+):** Không tạo biến thực nên dùng được nhiều dấu `_` trong cùng 1 pattern mà không bị báo lỗi trùng tên.
- **Hoán đổi nhanh:** `(a, b) = (b, a);`.

---

### Bài 4.2: Enhanced Enums, Sealed Classes, Switch Expressions & Dot Shorthands

#### 1. Enhanced `enum` & Dot Shorthands (`.member` — Dart 3.10+)

- **Enhanced `enum`:** Hoạt động như một `class` bị giới hạn sẵn số lượng instance; chứa được `final` fields, `const` constructor, getters/methods, `implements` interface và trộn `with` mixin. Danh sách giá trị kết thúc bằng dấu `;` nếu phía dưới có thêm khai báo.
- **Dot Shorthands (`.member`):** Khi trình biên dịch đã biết rõ kiểu đích (từ khai báo biến, tham số hàm, hoặc biểu thức trong `switch`), có thể bỏ tên kiểu và gọi thẳng `.tenThanhVien`:
  - `OrderStatus current = .shipping;`
  - `statusActionHint(.delivered)`
  - Dùng được cho giá trị enum, static member và named constructor (vd `padding: .all(16)` trong Flutter).

#### 2. `sealed class` (Algebraic Data Types — Tương đương `enum` mang dữ liệu của Rust)

- Ngầm là `abstract` (không khởi tạo trực tiếp) và **đóng kín trong cùng 1 file `.dart`** (file ngoài không thể `extends` hoặc `implements`).
- Các class con thường gắn `final class` để khóa tầng lá.
- **Exhaustiveness Checking:** Khi dùng `switch` trên biến kiểu `sealed class`, compiler bắt buộc xử lý đủ 100% class con (thiếu nhánh báo lỗi ngay lúc compile, tránh dùng nhánh mặc định `_` nếu muốn tận dụng kiểm tra này).

#### 3. `switch` Expression & `if-case`

- **`switch` expression:** Trả về trực tiếp giá trị, ngăn cách nhánh bằng dấu `,`, hỗ trợ lồng Object/List/Map pattern, so khớp hằng số/quan hệ (`>= 500`, `isPermanent: true`) và điều kiện phụ `when`. Lưu ý: nhánh có `when` không được tính là bao phủ trọn vẹn kiểu đó nên cần có nhánh dự phòng phía dưới.
- **`if-case` (Tương đương `if let` của Rust):** Kiểm tra kiểu, cấu trúc JSON/Object và giải nén biến an toàn trong 1 bước mà không cần ép kiểu `as` hay kiểm tra `!= null` rời rạc:
  ```dart
  if (json case {'id': final int id, 'score': final num score} when id > 0) { ... }
  ```

---

### Bài 4.3: Generics, Xử lý lỗi (`Exception` vs `Error`, `rethrow`) & Pattern `Result<T, E>`

#### 1. Reified Generics & Ràng buộc Non-nullable

- **Reified Generics (Khác Java & TypeScript):** Dart giữ nguyên thông tin kiểu Generic tới tận **runtime**, cho phép kiểm tra `list is List<String>` hoặc in tên kiểu `$K`, `$V` lúc chương trình đang chạy.
- **Cận trên ngầm định `Object?`:** Khai báo `class Cache<T>` mặc định cho phép truyền kiểu nullable (`Cache<int?>`). Muốn cấm `null`, bắt buộc ràng buộc tường minh: `class Cache<K extends Object, V extends Object>`.

#### 2. `Exception` vs `Error` & `rethrow;` vs `throw e;`

- **`Exception`** (`FormatException`, `TimeoutException`...): lỗi dự đoán được từ dữ liệu/môi trường bên ngoài (tương đương `Result::Err` Rust) -> bắt bằng `try / on SpecificException catch (e, stackTrace)` và xử lý tử tế.
- **`Error`** (`RangeError`, `StateError`, `AssertionError`...): lỗi logic do lập trình viên (tương đương `panic!` Rust) -> không nên `catch` để che giấu, cần sửa tận gốc.
- **`rethrow;` vs `throw e;`:**
  - `rethrow;` đẩy ngoại lệ lên tầng trên và **bảo toàn 100% Stack Trace gốc** (luật lint `use_rethrow_when_possible` luôn khuyến nghị dùng).
  - `throw e;` tạo điểm ném lỗi mới tại chỗ, **xóa mất dấu vết hàm sâu bên trong** đã phát sinh lỗi.

#### 3. Pattern `Result<T, E>` & Phân biệt `switch` statement / expression

- Kết hợp `sealed class Result<T, E>` với hai nhánh `final class Ok<T, E>` và `final class Err<T, E>` giúp thể hiện rõ khả năng thất bại ngay trên chữ ký hàm, hỗ trợ nối chuỗi `.map()`, `.getOrElse()` và bắt buộc người gọi xử lý đủ nhánh bằng `switch`.
- **`switch` statement vs `switch` expression:** Đứng độc lập không gán/trả về giá trị là `switch` statement (dùng `case ...:`); đặt trong vị trí biểu thức (`return switch (...)`, `final msg = switch (...)`, `print(switch (...))`) là `switch` expression (dùng `=>`, ngăn cách bằng `,` và tự động kiểm tra vét cạn).

---

### Bài tập kết Chặng 4: Kiến trúc Quản lý Trạng thái (Repository -> Controller -> View)

- **Phân tách 3 tầng rõ ràng:**
  1. **Model & Repository:** Validate dữ liệu thô bằng `if-case` và trả về `Result<T, ApiError>` (thường bọc cùng Named Record như `({List<Article> items, PageInfo pagination})`) để ép tầng trên xử lý lỗi tường minh.
  2. **Controller:** Giữ trạng thái hiện tại `UiState<T>`, phát trạng thái mới qua `_emit(...)`. Khi làm mới dữ liệu (_pull-to-refresh_), trích xuất dữ liệu cũ từ `UiSuccess` đưa vào `UiLoading(previousData: ...)` để giao diện không bị chớp trắng.
  3. **View (`renderScreen`):** Hàm thuần (pure function) dùng `switch` expression vét cạn toàn bộ biến thể của `sealed class UiState<T>` để ánh xạ thành giao diện.

---

### Bài 5.1: Event Loop, `Future<T>`, `async`/`await` & Record `.wait`

1. **Single-Threaded Event Loop (2 hàng đợi):**
   - Mỗi Isolate của Dart chạy trên 1 thread duy nhất với thứ tự ưu tiên: **Code đồng bộ (Sync) -> Microtask Queue (`Future.microtask`) -> Event Queue (`Future(...)`, `Future.delayed`, I/O, UI events)**.
   - Event Loop luôn vét cạn Microtask Queue trước khi lấy đúng 1 tác vụ từ Event Queue.
2. **Bản chất `Future<T>` (Eager / Hot — giống JS `Promise`, khác Rust `Future`):**
   - Thân hàm `async` bắt đầu chạy ngay thời điểm được gọi cho tới khi gặp `await` đầu tiên.
   - `Future<T>` trong Dart **không thể tự hủy** khi `.timeout()` xảy ra; `.timeout()` chỉ ngừng chờ và ném `TimeoutException` (hoặc chạy `onTimeout`).
   - Kiểu `FutureOr<T>` (`dart:async`): nhận cả giá trị đồng bộ `T` lẫn `Future<T>`.
   - Dùng `unawaited(future)` (`dart:async`) nếu cố ý chạy ngầm không cần `await`.
3. **Chạy song song với Record `.wait` (Dart 3):**
   - Khác với `Future.wait([...])` bị gom chung 1 kiểu trả về `List<T>`, Record `.wait` chạy song song nhiều `Future` **khác kiểu nhau** và giữ nguyên 100% Type Safety khi destructure:

   ```dart
      final (name, count, balance) = await (fetchUserName(), fetchCartCount(), fetchWalletBalance()).wait;
   ```

   - Kết hợp Result<T, E> cho từng hàm con để tránh một Future lỗi làm nổ ParallelWaitError cho cả nhóm.

---

### Bài 5.2: `Stream<T>`, Generator `async*`/`yield` & `StreamController`

1. **Single-Subscription Stream vs Broadcast Stream:**
   - **Single-Subscription (mặc định):** Chỉ cho phép **1 listener duy nhất** (người thứ 2 gọi `.listen()` sẽ ném `StateError`). Chạy lazy (chỉ phát khi có người nghe), hỗ trợ `pause`/`resume` đầy đủ.
   - **Broadcast (`StreamController.broadcast()`):** Cho phép nhiều listener cùng lúc; người nghe mới chỉ nhận sự kiện từ thời điểm đăng ký trở đi (không tự phát lại giá trị cũ).
2. **Tạo Stream khai báo với `async*`, `yield` & `yield*`:**
   - `yield x;` đẩy từng giá trị ra Stream; `yield* otherStream;` nối toàn bộ một Stream con vào Stream hiện tại.
   - Khi bên ngoài dừng sớm (`.take(n)` hoặc `sub.cancel()`), hàm `async*` tự thoát ở lệnh `yield` tiếp theo và luôn chạy khối `finally` để dọn dẹp tài nguyên.
3. **Kiểm soát chủ động bằng `StreamController<T>` & `StreamSubscription<T>`:**
   - Đóng gói tốt: giữ `StreamController` làm `private` (chỉ nội bộ gọi `.add()` / `.addError()`), chỉ mở `public` getter `Stream<T> get stream`.
   - Luôn gọi `await controller.close()` khi hủy store và gọi `await subscription.cancel()` trong `dispose()` của Widget nếu Stream sống lâu hơn màn hình để tránh **Memory Leak**.
   - **`.distinct()`:** Lọc bỏ các giá trị dữ liệu liên tiếp trùng nhau (`==`), rất hay dùng để giảm số lần rebuild UI thừa (sự kiện lỗi từ `addError` không làm mất trạng thái nhớ của `.distinct()`).

---

### Bài 5.3: Isolates, `Isolate.run()` & Xử lý Đa nhân (Concurrency vs Parallelism)

1. **Bản chất Isolate (Không chia sẻ bộ nhớ -> Không Data Race):**
   - Mỗi Isolate có **Heap riêng**, **GC riêng** và **Event Loop riêng**. Giao tiếp giữa các Isolate bắt buộc qua truyền tin nhắn (`SendPort` / `ReceivePort`), không cần `Mutex`/`Lock`.
   - `Future`/`Stream` giải quyết **Concurrency** (tác vụ I/O-bound trên 1 thread); `Isolate` giải quyết **Parallelism** (tác vụ CPU-bound nặng trên nhiều nhân CPU để tránh chặn Event Loop gây _UI Jank_).
2. **`Isolate.run(() => ...)` (Dùng cho tác vụ chạy 1 lần — 90% trường hợp):**
   - Tự động tạo Worker Isolate -> chạy hàm -> trả `Future<R>` (chuyển giao quyền sở hữu $O(1)$ trong Isolate Group) -> tự hủy Worker.
   - _Lưu ý closure:_ Không được capture các đối tượng gắn chặt với Isolate gốc như `Socket`, `ReceivePort`, `StreamController`; chỉ truyền dữ liệu thuần (`int`, `String`, `List`, `Map`, `Record`, model thuần).
3. **Long-lived Worker Isolate (`Isolate.spawn` + `ReceivePort` / `SendPort`):**
   - **Handshake 2 chiều:** Main tạo `mainReceivePort` -> truyền `mainReceivePort.sendPort` vào `Isolate.spawn` -> Worker tạo `workerReceivePort` và gửi ngược `workerReceivePort.sendPort` về cho Main.
   - Dùng **`StreamIterator`** bọc `ReceivePort` để đọc tin nhắn theo kiểu **pull tuần tự từng bước** (`await events.moveNext()` -> `events.current`).
   - **Bắt buộc đóng port:** Luôn gọi `receivePort.close()` (và `await events.cancel()`) ở cả Main lẫn Worker khi xong việc, nếu không chương trình sẽ treo vĩnh viễn.
4. **Phân biệt vị trí `final` trong Record Pattern:**
   - Khai báo biến (Declaration): `final (int id, int count) = record;` (`final` ở ngoài).
   - So khớp mẫu (`case` / `if-case`): `case (final int id, final int count):` (`final` ở trong).

---

### Bài 5.4: Tổ chức Code, JSON Serialization (`dart:convert`) & Unit Test (`package:test`)

1. **Module System (`import`, `export`, `part`/`part of`):**
   - `import '...' show A, B;` (chỉ lấy ký hiệu cần), `hide C` (loại bỏ), `as prefix` (tránh xung đột tên).
   - **Barrel file (`export`):** Gom và lọc API public cho cả feature (`export 'task_formatter.dart' show formatTaskLine;`).
   - **`part` / `part of`:** Gộp nhiều file vật lý thành **1 Library duy nhất** (dùng chung phạm vi `_private` và import từ file gốc). Ưu tiên tách library riêng bằng `import`/`export`; chỉ dùng `part` cho code-gen (`.g.dart`, `.freezed.dart`) hoặc tách các nhánh của `sealed class`.
2. **JSON Serialization với `dart:convert`:**
   - `jsonEncode` / `JsonEncoder.withIndent('  ').convert(...)` tự động gọi `toJson()` thông qua lời gọi động (`dynamic`) -> `toJson()` **bắt buộc** nằm trong `class` (không viết trong `extension`).
   - `DateTime` dùng `.toIso8601String()` / `DateTime.tryParse(...)`; `enum` dùng `.name` / `Enum.values.asNameMap()[raw]`.
   - `jsonDecode` trả về `dynamic` -> luôn khóa ngay vào `final Object? raw = jsonDecode(...)` rồi bóc tách bằng `if-case`.
3. **Unit Test với `package:test` (`dart test -r expanded`):**
   - Tổ chức bằng `group`, `test`, `setUp`/`tearDown`.
   - Model cần override `operator ==` và `hashCode` (`Object.hash(...)`) để `expect(decoded, equals(original))` so sánh theo giá trị.
   - Bọc trong closure khi test exception: `expect(() => fn(), throwsA(isA<FormatException>()))`.
   - Dùng `await expectLater(future, completion(...))` cho `Future` và `await expectLater(stream, emitsInOrder([..., emitsDone]))` cho `Stream`.

---
