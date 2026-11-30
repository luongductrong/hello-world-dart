# Dart qua lăng kính JS/TS: Tưởng giống... nhưng KHÔNG

> Tài liệu đối chiếu dành cho lập trình viên đã có nền **JavaScript / TypeScript & React** vững (kèm góc nhìn bổ trợ từ **Java** và **Rust**) khi chuyển sang **Dart 3** để làm **Flutter**.
>
> Thoạt nhìn, Dart cực kỳ "thân thiện" với dân JS/TS: cũng có `async`/`await`, `?.`, `??`, arrow `=>`, `...` spread, `class`, và dùng Garbage Collector (GC) giống JS/Java nên không phải vật lộn với Borrow Checker như Rust. Nhưng chính sự **na ná đến 80%** này lại là nguồn gốc của hàng loạt cú "cua gắt" ở 20% còn lại — nơi hệ thống **Sound Type Safety**, **Nominal OOP** và triết lý tối ưu cho UI của Dart vận hành khác hẳn JS/TS.
>
> Mỗi mục dưới đây đi đúng theo công thức: **Giống JS/TS ở chỗ nào -> "BUT..." trong Dart phải thế này, thế nọ.**
>
> _(Xem thêm phần tra cứu chi tiết toán tử tại [operators.md](./operators.md) và hệ thống kiểu dữ liệu tại [data-types.md](./data-types.md))._

---

## Mục lục

1. [Biến bất biến: `const` (JS) vs `final` & `const` (Dart)](#1-biến-bất-biến-const-js-vs-final--const-dart)
2. [Chuỗi xử lý mảng: `.map()`, `.where()`, `.fold()` — Eager vs Lazy `Iterable`](#2-chuỗi-xử-lý-mảng-map-where-fold--eager-vs-lazy-iterable)
3. [Hàm, Arrow `=>`, Named Parameters & Callback](#3-hàm-arrow--named-parameters--callback)
4. [Collection `if`/`for` & Spread (`...`, `...?`) vs JSX & Object Spread](#4-collection-iffor--spread---vs-jsx--object-spread)
5. [Sound Null Safety, `as`, `is` và `Object?` vs `dynamic`](#5-sound-null-safety-as-is-và-object-vs-dynamic)
6. [Class, `this`, Private `_` & Duck Typing vs Nominal Typing](#6-class-this-private-_-duck-typing-vs-nominal-typing)
7. [Object Literal, JSON & So sánh bằng (`==` vs `===`)](#7-object-literal-json--so-sánh-bằng--vs-)
8. [Discriminated Union (TS) vs `sealed class`, Records & Pattern Matching](#8-discriminated-union-ts-vs-sealed-class-records--pattern-matching)
9. [Số học: `5 / 2`, `-10 % 3` và `int` 64-bit](#9-số-học-5--2--10--3-và-int-64-bit)
10. [Xử lý lỗi: `try / catch` với `on`, `rethrow` và `Error` vs `Exception`](#10-xử-lý-lỗi-try--catch-với-on-rethrow-và-error-vs-exception)
11. [Bất đồng bộ & Đa luồng: `Future`, `Stream` & `Isolate` vs `Promise` & Web Workers](#11-bất-đồng-bộ--đa-luồng-future-stream--isolate-vs-promise--web-workers)
12. [Module, Import & Quản lý gói: `pub` vs `npm`/`ESM`](#12-module-import--quản-lý-gói-pub-vs-npmesm)
13. [Cheat Sheet tra nhanh: JS/TS sang Dart](#13-cheat-sheet-tra-nhanh-jsts-sang-dart)

---

## 1. Biến bất biến: `const` (JS) vs `final` & `const` (Dart)

### Giống JS/TS

Cả hai đều có block scope `{ ... }`, hỗ trợ suy luận kiểu (Type Inference) và khuyến khích mặc định khai báo biến chỉ gán một lần.

### BUT...

1. **`const` của JS thực chất tương đương `final` của Dart:**
   - **JS:** `const now = Date.now();` và `const list = [1, 2]; list.push(3);` hoàn toàn hợp lệ (tính lúc runtime, bất biến nông — chỉ khóa biến chứ không khóa ruột).
   - **Dart:** Đó chính là hành vi của **`final`**. Còn **`const`** trong Dart là **hằng số lúc biên dịch (compile-time constant)** và **bất biến sâu (deeply immutable)** (gần với `const` của Rust hơn nhiều!):

     ```dart
     final now = DateTime.now();   // Hợp lệ: tính lúc runtime
     // const now2 = DateTime.now(); // LỖI COMPILE: không phải hằng số compile-time

     final finalList = [1, 2];
     finalList.add(3);             // Hợp lệ (bất biến nông giống const JS)

     const constList = [1, 2];
     // constList.add(3);          // CRASH RUNTIME: UnsupportedError (bất biến sâu!)
     ```

2. **Canonicalization — Lý do Flutter cực chuộng `const`:**
   Hai biểu thức `const` có cùng giá trị trong Dart sẽ dùng chung **đúng 1 vùng nhớ duy nhất** (`identical(const [1, 2], const [1, 2]) == true`). Trong Flutter, đặt `const` trước một Widget giúp framework bỏ qua hoàn toàn bước vẽ lại nhánh Widget đó khi state cha thay đổi.

3. **Bẫy `var x;` không khởi tạo & Quy ước đặt tên hằng số:**
   - Trong Dart, viết `var x;` mà không gán giá trị sẽ âm thầm biến `x` thành **`dynamic`** (tắt kiểm tra kiểu như `any` của TS).
   - Chuẩn Effective Dart khuyến khích đặt tên hằng số bằng **`lowerCamelCase`** (`const maxRetry = 3;`), thay vì `UPPER_SNAKE_CASE` như JS/Java/Rust.

---

## 2. Chuỗi xử lý mảng: `.map()`, `.where()`, `.fold()` — Eager vs Lazy `Iterable`

### Giống JS/TS

Dart có trọn bộ method phong cách lập trình hàm quen thuộc trên `List`: biến đổi phần tử, lọc điều kiện, kiểm tra tồn tại, gộp giá trị.

### BUT...

1. **JS chạy ngay (Eager) vs Dart "lười" (Lazy `Iterable` — giống Iterator của Rust):**
   - **JS:** `arr.filter(...).map(...)` chạy ngay lập tức và tạo ra 2 `Array` mới trên Heap.
   - **Dart:** `.where(...)` và `.map(...)` **KHÔNG trả về `List`**, mà trả về một **`Iterable<T>` chạy lười (lazy)**!

     ```dart
     final nums = [1, 2, 3];
     final doubled = nums.map((x) {
       print('Đang tính $x');
       return x * 2;
     });
     // Chưa có gì được in ra cả! Vì chưa ai duyệt `doubled`.

     final list = doubled.toList(); // Lúc này mới chạy 1 vòng lặp và in ra!
     ```

   - **Cú "cua gắt" chết người:** Nếu bạn **không gọi `.toList()`** mà truyền biến `Iterable` đó đi duyệt 2 lần (ví dụ đọc `doubled.length` rồi lại lặp `for (final x in doubled)`), toàn bộ hàm callback bên trong `.map()` sẽ **chạy lại từ đầu thêm một lần nữa**!
   - _(Mẹo Flutter: Khi biến đổi danh sách dữ liệu thành danh sách Widget cho `children: [...]`, bạn thường phải kết thúc bằng `.toList()`, hoặc viết gọn hơn bằng Collection `for` ở Mục 4)._

2. **Tên method hơi khác JS & Bẫy `.reduce()` vs `.fold()`:**
   - `.filter()` (JS) $\rightarrow$ **`.where()`** (Dart)
   - `.some()` (JS) $\rightarrow$ **`.any()`** (Dart)
   - `.flatMap()` (JS) $\rightarrow$ **`.expand()`** (Dart)
   - **`.reduce()` (Dart) vs `.fold()` (Dart):**
     - Trong JS, `arr.reduce(fn, init)` vừa có giá trị khởi tạo vừa đổi được kiểu trả về.
     - Trong Dart, **`.reduce()` KHÔNG nhận giá trị khởi tạo**, không thể đổi kiểu trả về, và sẽ **ném `StateError` crash app nếu danh sách rỗng**! Muốn có hành vi đầy đủ như `reduce` của JS (hay `fold` của Rust), luôn dùng **`.fold(initialValue, (acc, item) => ...)`**.

---

## 3. Hàm, Arrow `=>`, Named Parameters & Callback

### Giống JS/TS

Hàm là công dân hạng nhất (first-class), có closure capture biến ngoài tự do (nhờ GC, không cần chọn `Fn`/`FnMut`/`FnOnce` hay `move` như Rust), và có cú pháp mũi tên `=>` rất gọn.

### BUT...

1. **Cái bẫy kinh điển của `=> { ... }` trong Dart:**
   - **JS:** `const fn = (x) => { return x + 1; };` — cặp `{ ... }` sau `=>` là **thân hàm nhiều dòng**.
   - **Dart:** Cú pháp `=>` **chỉ chấp nhận duy nhất 1 biểu thức (single expression)**. Nếu bạn viết nhiều dòng, phải bỏ `=>` và dùng `{ ... }` bình thường.
   - **Cẩn thận:** Nếu bạn gõ theo phản xạ JS: `final fn = () => { print('hi'); };` sẽ lỗi cú pháp, thậm chí gõ `final fn = (x) => { x };` thì Dart hiểu là hàm đang **trả về một `Set` chứa 1 phần tử `x`** (còn `() => {}` là trả về một **`Map` rỗng**)!

2. **Named Parameters là cú pháp gốc, KHÔNG phải Destructuring Object:**
   - **TS/React:** Muốn truyền tham số có tên, bạn gói vào 1 object props rồi destructure:
     ```ts
     function createButton({
       label,
       disabled = false,
     }: {
       label: string;
       disabled?: boolean;
     }) {}
     createButton({ label: "Gửi" }); // Phải bọc trong cặp ngoặc nhọn { ... }
     ```
   - **Dart/Flutter:** Hỗ trợ thẳng ở tầng ngôn ngữ, khi gọi **không có ngoặc nhọn**:
     ```dart
     void createButton({required String label, bool disabled = false}) {}
     createButton(label: 'Gửi'); // Không cần ngoặc nhọn!
     ```
     _(Ngoài ra Dart còn có Optional Positional Parameters `[int x = 0]`, nhưng không được trộn lẫn cả `[...]` và `{...}` trong cùng 1 hàm)._

3. **Gọi hàm có thể `null`: `onTap?.call()` thay vì `onTap?.()`:**

   ```dart
   void Function()? onTap;
   // onTap?.();     // LỖI CÚ PHÁP trong Dart!
   onTap?.call();    // Chuẩn Dart
   ```

4. **Method Tear-offs (Truyền thẳng tên hàm/method không lo mất `this`):**
   Trong JS, truyền `items.forEach(console.log)` hay `onClick={controller.submit}` rất dễ dính lỗi mất `this` hoặc truyền thừa tham số `(item, index, array)` (như cú lừa kinh điển `['1', '2', '3'].map(parseInt)` ra `[1, NaN, NaN]`).
   Trong Dart, hàm không nhận thừa tham số và **tear-off giữ nguyên đối tượng `this`**, nên viết `nums.forEach(print)` hoặc `onPressed: controller.submit` cực kỳ sạch và an toàn.

---

## 4. Collection `if`/`for` & Spread (`...`, `...?`) vs JSX & Object Spread

### Giống JS/TS

Cả hai đều có toán tử spread `...` để ghép mảng/tập hợp và cùng chia sẻ tư duy xây dựng giao diện khai báo (Declarative UI: React JSX $\leftrightarrow$ Flutter Widget tree).

### BUT...

1. **Collection `if` và `for` — Không còn trò `cond && <Comp />` của React:**
   Trong React/JS, để thêm phần tử có điều kiện vào mảng bạn phải viết `...(isAdmin ? ['Admin'] : [])` hoặc `{count && <Badge />}` (vốn dễ dính bug hiển thị số `0` ra màn hình).
   Dart đưa thẳng `if` và `for` vào bên trong `[...]`, `{...}`:

   ```dart
   final menu = [
     'Trang chủ',
     if (isAdmin) 'Quản trị',
     for (final item in dynamicItems) 'Mục: $item',
   ];
   ```

   _(Lưu ý: không có dấu ngoặc nhọn `{}` bao quanh thân của `if`/`for` trong collection — chỉ chèn trực tiếp phần tử hoặc dùng `...[...]`)._

2. **Null-aware Spread `...?`:**
   - **JS:** `[...nullableArr]` khi `nullableArr` là `null`/`undefined` sẽ văng `TypeError: nullableArr is not iterable`.
   - **Dart:** Dùng **`...?nullableList`** để tự động bỏ qua an toàn nếu biến là `null`.

3. **KHÔNG thể Spread một `class` instance như `{ ...user, age: 26 }`:**
   Trong Dart, `{ ...map, 'age': 26 }` chỉ hoạt động với **`Map`**, **không hoạt động với instance của `class`**. Để sao chép và sửa một vài thuộc tính của đối tượng bất biến (rất phổ biến trong State Management của Flutter), cộng đồng Dart dùng quy ước viết phương thức **`.copyWith(age: 26)`** (tự viết hoặc sinh code tự động bằng package `freezed` / `dart_mappable`).

---

## 5. Sound Null Safety, `as`, `is` và `Object?` vs `dynamic`

### Giống JS/TS

TypeScript (khi bật `strictNullChecks`) và Dart có bộ ký hiệu gần như giống hệt nhau: `T?`, `?.`, `??`, `??=`, `!`, `as`, và phân biệt kiểu tổng an toàn (`unknown` $\leftrightarrow$ `Object?`) với kiểu tắt kiểm tra (`any` $\leftrightarrow$ `dynamic`).

### BUT...

1. **Không có `undefined` và KHÔNG có Truthy / Falsy:**
   - Dart chỉ có duy nhất **`null`** (tạm biệt nỗi ám ảnh `null` vs `undefined`).
   - Điều kiện của `if`, `while`, `&&`, `||` **bắt buộc phải là `bool`**. Viết `if (items.length)` hay `const name = input || 'Guest'` đều là **lỗi biên dịch ngay lập tức**. Luôn dùng `??` cho giá trị mặc định.

2. **TypeScript xóa kiểu ở Runtime vs Dart Sound Type System kiểm tra thật ở Runtime:**
   - **TS:** `const u = data as User;` hay `val!` chỉ là lời trấn an compiler; biên dịch ra JS là biến mất sạch. Nếu `data` thực chất là một `number`, JS vẫn chạy tiếp cho đến khi nổ lỗi ở một chỗ rất xa.
   - **Dart:** Kiểu dữ liệu được bảo toàn hoàn toàn ở runtime (**Soundness**).
     - `data as String` khi `data` là `int` $\rightarrow$ **ném `TypeError` ngay tại dòng đó**.
     - `10 as double` $\rightarrow$ **crash `TypeError`** vì `as` không chuyển đổi kiểu số như Rust (phải dùng `10.toDouble()`).
     - Vì thế, luôn ưu tiên kiểm tra bằng **`if (data is String)`** thay vì ép thẳng bằng `as`.

3. **Giới hạn của Type Promotion trên Field của Class (cú vấp hay gặp từ TS):**
   Trong TypeScript, sau `if (this.user !== null)`, bạn truy cập ngay `this.user.name` bình thường.
   Trong Dart, vì một field public hoặc non-final trên class có thể bị lớp con override thành một `getter` trả về giá trị khác nhau mỗi lần gọi, trình biên dịch **từ chối promote field đó** (từ Dart 3.2+, chỉ các `private final` field như `final User? _user;` mới tự promote được).

   ```dart
   class Profile {
     final String? nickname;
     Profile(this.nickname);

     void show() {
       // if (nickname != null) print(nickname.length); // LỖI COMPILE vì nickname là public field!

       // Cách chuẩn Dart: gán ra biến cục bộ (hoặc dùng if-case)
       final name = nickname;
       if (name != null) {
         print(name.length); // OK: biến cục bộ luôn được Type Promotion!
       }
     }
   }
   ```

---

## 6. Class, `this`, Private `_` & Duck Typing vs Nominal Typing

### Giống JS/TS

Cú pháp hướng đối tượng truyền thống với `class`, `extends`, `implements`, `abstract`, `static`, `get`/`set`, và `super`.

### BUT...

1. **Structural Typing (TS) vs Nominal Typing (Dart — giống Java/Rust):**
   - **TS:** Chỉ cần object có đủ `{ x: number, y: number }` là truyền được vào hàm nhận `Point`.
   - **Dart:** Hai class `PointA` và `PointB` có thuộc tính giống hệt nhau vẫn là **2 kiểu hoàn toàn xa lạ**. Muốn thay thế nhau phải khai báo kế thừa (`extends`) hoặc thực thi (`implements`) tường minh.

2. **Không có từ khóa `private` / `protected` — Private theo cấp FILE (Library):**
   - Dart dùng **tiền tố gạch dưới `_`** (`_balance`, `_helper()`) để đánh dấu private.
   - **Cua gắt:** Phạm vi của `_` là **toàn bộ file (library)** chứ không phải nội bộ 1 `class`! Hai class đặt chung trong 1 file `.dart` vẫn đọc/ghi được thuộc tính `_` của nhau.

3. **`this` trong Dart KHÔNG bao giờ "lật mặt":**
   Bỏ hẳn nỗi lo `.bind(this)` của JS. Trong Dart, `this` luôn gắn cứng với đối tượng sở hữu method.

4. **Hệ thống Constructor "siêu đa năng" & `mixin`:**
   - Dart **không có method/constructor overloading** theo danh sách tham số như Java (hay overload signature như TS). Thay vào đó, Dart dùng **Named Constructors** cực kỳ rõ nghĩa: `User.fromJson(map)`, `User.guest()`, `Color.fromARGB(...)`.
   - Mọi `class` mặc định đều đóng vai trò một **implicit interface** (có thể `implements` bất kỳ class nào).
   - Thay cho đa kế thừa, Dart dùng **`mixin`** (`class Duck extends Bird with Swimmable, Flyable`) và **`extension`** để gắn thêm method tiện ích lên các kiểu có sẵn như `String` hay `BuildContext` (rất giống tư duy Trait của Rust mà không đụng chạm `prototype` nguy hiểm như JS).

---

## 7. Object Literal, JSON & So sánh bằng (`==` vs `===`)

### Giống JS/TS

Đều hỗ trợ viết cấu trúc key-value gọn nhẹ với `{ ... }`, và so sánh 2 chuỗi bằng `==` theo nội dung ký tự.

### BUT...

1. **`{ 'name': 'An' }` là `Map`, KHÔNG phải Object có thể chấm `.name`:**
   - **JS:** `const u = { name: 'An' }; console.log(u.name);`
   - **Dart:** `final u = {'name': 'An'};` có kiểu `Map<String, String>`. Phải truy cập bằng **`u['name']`** (trả về `String?` vì key có thể không tồn tại), **không thể viết `u.name`**.
   - **Parse JSON:** Trong TS bạn hay viết `const user: User = await res.json();`. Trong Dart, `jsonDecode(raw)` chỉ trả về `Map<String, dynamic>` (hoặc `List<dynamic>`) chứ không tự biến thành instance của `class User`. Bạn bắt buộc ánh xạ thủ công qua `User.fromJson(json)` (hoặc dùng codegen như `json_serializable` / `freezed`).

2. **Không có `===` và bẫy `==` trên `List`/`Map`/`Class`:**
   - Dart chỉ có `==` và `!=`. Muốn kiểm tra cùng địa chỉ bộ nhớ (referential equality), dùng hàm **`identical(a, b)`**.
   - `String` và `Record` so sánh bằng theo **giá trị**.
   - Nhưng **`List`, `Set`, `Map` và `class` tự định nghĩa mặc định so sánh bằng theo tham chiếu** (giống JS/Java):
     ```dart
     print([1, 2] == [1, 2]);               // false!
     print(const [1, 2] == const [1, 2]);   // true (nho const canonicalization)
     print((1, 'a') == (1, 'a'));           // true (Record tu so sanh gia tri!)
     ```
   - Để so sánh 2 object của `class` theo giá trị (cực kỳ quan trọng trong Flutter BLoC / Riverpod để tránh rebuild thừa), bạn phải override cả `operator ==` lẫn `hashCode` (hoặc dùng `equatable` / `freezed`).

---

## 8. Discriminated Union (TS) vs `sealed class`, Records & Pattern Matching

### Giống JS/TS

Dart 3 hỗ trợ mô hình hóa các nhánh trạng thái có kiểm tra vét cạn (exhaustiveness check) và destructuring gọn gàng gần như TS và Rust.

### BUT...

1. **Dart KHÔNG có Union Type linh hoạt kiểu `string | number`:**
   Bạn không thể khai báo tham số `void log(String | int value)`. Để đạt sức mạnh tương đương Discriminated Union của TS (hoặc `enum` chứa dữ liệu của Rust), Dart 3 dùng **`sealed class`** + **`switch` expression**:

   ```dart
   sealed class ApiState {}
   class Loading extends ApiState {}
   class Success extends ApiState {
     final String data;
     Success(this.data);
   }
   class Failure extends ApiState {
     final String message;
     Failure(this.message);
   }

   // Switch expression: trả về giá trị trực tiếp, KHÔNG cần `break`, ép xử lý 100% nhánh!
   String render(ApiState state) => switch (state) {
     Loading() => 'Đang tải...',
     Success(:final data) => 'Dữ liệu: $data',
     Failure(:final message) => 'Lỗi: $message',
   };
   ```

2. **Records — Tuple & Object nhẹ, nhưng đánh số từ `$1`:**

   ```dart
   // TS:   const pair: [number, string] = [200, 'OK']; pair[0]
   // Dart: Record bất biến, tự có value equality
   final (int, String) pair = (200, 'OK');
   print(pair.$1); // 200 (chú ý: $1, $2... không phải [0] như TS hay .0 như Rust!)

   // Named Record: giống inline object type của TS
   final ({String name, int age}) user = (name: 'An', age: 25);
   final (:name, :age) = user; // Destructuring shorthand cực gọn
   ```

---

## 9. Số học: `5 / 2`, `-10 % 3` và `int` 64-bit

### Giống JS/TS

`5 / 2` cho ra `2.5`, và `double` tuân theo chuẩn IEEE 754 64-bit (`0.1 + 0.2 == 0.30000000000000004`).

### BUT...

1. **Phép `/` luôn trả về `double`, chia nguyên dùng `~/`:**
   Ngay cả `4 / 2` cũng có kiểu `double` (`2.0`) nên **không thể gán vào biến `int`**. Muốn chia lấy phần nguyên (ra `int`), dùng **`~/`** (`5 ~/ 2 == 2`).
2. **Bẫy chết người với phép `%` trên số âm:**
   - **JS / Java / Rust:** `-10 % 3` ra **`-1`**.
   - **Dart:** `-10 % 3` ra **`2`** (phép chia dư Euclidean, kết quả luôn $\ge 0$)! Muốn kết quả `-1` giống JS, phải gọi **`(-10).remainder(3)`**.
3. **Không có toán tử lũy thừa `**`:** Dùng `pow(2, 3)`từ`dart:math`(ký tự`^` là XOR bit).
4. **Hành vi `int` khác nhau giữa Native và Web:** Trên Mobile/Desktop/CLI, `int` là số nguyên 64-bit thực thụ (tràn số sẽ âm thầm quay vòng sang âm); khi compile sang Flutter Web (JS), `int` chịu giới hạn nguyên an toàn $2^{53} - 1$ của JS `number`. Cần số lớn đồng nhất mọi nền tảng hãy dùng `BigInt`.

---

## 10. Xử lý lỗi: `try / catch` với `on`, `rethrow` và `Error` vs `Exception`

### Giống JS/TS

Đều sử dụng cơ chế `try / catch / finally` và `throw` thay vì bắt buộc trả về `Result<T, E>` như Rust (tuy nhiên ở Dart 3 bạn hoàn toàn có thể tự tạo `sealed class Result<T, E>` nếu thích phong cách Rust!).

### BUT...

1. **Phân tách rõ `Exception` vs `Error`:**
   - **`Exception`** (`FormatException`, `SocketException`...): Lỗi nghiệp vụ/môi trường có thể dự đoán và phục hồi $\rightarrow$ **nên bắt và xử lý**.
   - **`Error`** (`RangeError`, `TypeError`, `StateError`...): Lỗi do lập trình viên viết bug $\rightarrow$ **không nên bắt để nuốt lỗi**, mà phải sửa code!

2. **Bắt đúng loại lỗi bằng `on` & lấy kèm Stack Trace:**
   Thay vì `catch (e) { if (e instanceof FormatException) ... }` như JS, Dart tách rõ phần lọc kiểu bằng **`on`**:
   ```dart
   try {
     final n = int.parse(input);
   } on FormatException catch (e) {
     print('Chuỗi không phải số: $e');
   } catch (e, stackTrace) {
     // Tham số thứ 2 luôn là StackTrace
     print('Lỗi khác: $e\n$stackTrace');
     rethrow; // QUAN TRỌNG: dùng `rethrow` thay vì `throw e` để giữ nguyên stack trace gốc!
   }
   ```

---

## 11. Bất đồng bộ & Đa luồng: `Future`, `Stream` & `Isolate` vs `Promise` & Web Workers

### Giống JS/TS

Mô hình bất đồng bộ của Dart gần như là anh em song sinh với JS:

- Single-threaded Event Loop với 2 hàng đợi (Microtask queue chạy hết trước rồi mới tới Event queue).
- `Future<T>` $\leftrightarrow$ `Promise<T>` (đều là **eager** — vừa gọi hàm `async` là tác vụ bắt đầu chạy, khác với `Future` lazy của Rust).
- `async` / `await` đặt phía trước biểu thức, `Future.wait([...])` $\leftrightarrow$ `Promise.all([...])`.

### BUT...

1. **`Stream<T>` là công dân hạng nhất của ngôn ngữ:**
   Nếu bên JS/TS bạn phải cài thêm `RxJS` (`Observable`) để xử lý luồng dữ liệu theo thời gian (WebSocket, sự kiện bấm nút, dữ liệu realtime Firebase), thì trong Dart **`Stream<T>` được tích hợp sẵn** cùng cú pháp `async*`, `yield`, và `await for`.
   - **Cua gắt cực hay dính:** Mặc định một `Stream` là **Single-subscription** — tức là chỉ được gọi `.listen()` **đúng 1 lần** (lần thứ 2 sẽ ném `StateError`!). Muốn nhiều nơi (nhiều Widget) cùng nghe một stream, phải tạo **Broadcast Stream** (`StreamController.broadcast()` hoặc `.asBroadcastStream()`).
   - Luôn gọi `.cancel()` trên `StreamSubscription` khi hủy Widget (`dispose()`) để tránh rò rỉ bộ nhớ.

2. **Đa luồng bằng `Isolate` — Mạnh và gọn hơn Web Workers rất nhiều:**
   Giống Web Workers của JS (và khác OS Thread chia sẻ bộ nhớ của Rust), mỗi **Isolate** trong Dart có vùng nhớ Heap và Event Loop riêng biệt, không bao giờ xảy ra Data Race.
   Nhưng thay vì phải tách file worker riêng và viết `postMessage`/`onmessage` rườm rà như JS, Dart 3 cho phép đẩy tác vụ nặng (parse JSON khổng lồ, xử lý ảnh để không làm giật 60/120fps trên UI Flutter) sang luồng khác chỉ trong **1 dòng code**:

   ```dart
   import 'dart:isolate';

   // Chạy hàm nặng trên một Isolate riêng và trả kết quả về Future
   final parsedData = await Isolate.run(() => parseHugeJson(rawString));
   ```

---

## 12. Module, Import & Quản lý gói: `pub` vs `npm`/`ESM`

### Giống JS/TS

Cấu trúc quản lý gói rất quen thuộc:

- `pubspec.yaml` $\leftrightarrow$ `package.json`
- `pubspec.lock` $\leftrightarrow$ `package-lock.json`
- `pub.dev` $\leftrightarrow$ `npm` (`dart pub add http` $\leftrightarrow$ `npm install http`)

### BUT...

1. **Không có `default export`, không tự tìm `index.dart` và không destructuring import:**
   - Dart **không** viết `import { User, parse } from './user';`.
   - Mọi thành phần không có tiền tố `_` trong file đều tự động là public. Khi viết `import 'package:my_app/user.dart';`, tất cả biểu tượng public của file đó đều vào scope.
   - Muốn kiểm soát chính xác thứ cần nạp hoặc tránh trùng tên, dùng **`show`**, **`hide`**, hoặc **`as`**:
     ```dart
     import 'package:my_app/user.dart' show User;
     import 'package:my_app/math_utils.dart' as math_utils;
     ```
   - Để gom nhiều file con xuất ra từ một đầu mối duy nhất (như `index.ts`), tạo một **barrel file** chứa các dòng `export 'src/user.dart';`.

2. **Từ khóa `part` / `part of`:**
   Dart cho phép tách một library duy nhất ra nhiều file vật lý (nhờ đó các file này dùng chung được cả biến private `_`). Bạn ít khi cần tự viết `part`, nhưng sẽ gặp nó liên tục trong các dự án Flutter dùng công cụ sinh code (`part 'user.g.dart';`, `part 'user.freezed.dart';`).

3. **Tooling tích hợp trọn gói (giống Rust `cargo`):**
   Không cần cấu hình chồng chéo `eslint` + `prettier` + `tsc` + `jest`. Dart SDK đi kèm sẵn: `dart analyze`, `dart format`, `dart fix`, `dart test`, và `dart pub`. Các thư viện tải về được cache tập trung toàn máy (Pub cache), không sinh ra thư mục `node_modules` nặng hàng trăm MB trong từng project.

---

## 13. Cheat Sheet tra nhanh: JS/TS sang Dart

| JS / TS                   | Dart 3 tương đương                      | Cú "cua gắt" (Khác biệt quan trọng nhất)                                                |
| :------------------------ | :-------------------------------------- | :-------------------------------------------------------------------------------------- |
| `const x = ...`           | `final x = ...;`                        | `final` là runtime bất biến nông; `const` trong Dart là **compile-time & bất biến sâu** |
| `let x = ...`             | `var x = ...;` (hoặc ghi rõ kiểu)       | Tránh `var x;` không khởi tạo vì sẽ âm thầm thành `dynamic`                             |
| `unknown` / `any`         | `Object?` / `dynamic`                   | Luôn ưu tiên `Object?`; `as` trong Dart **kiểm tra thật ở runtime** (sai là crash!)     |
| `arr.filter(f).map(g)`    | `list.where(f).map(g).toList()`         | `.where()`/`.map()` trả về **Lazy `Iterable`**; nhớ `.toList()` để chốt dữ liệu         |
| `arr.reduce(f, init)`     | `list.fold(init, f)`                    | `.reduce()` của Dart **không có `init`** và crash nếu mảng rỗng                         |
| `(x) => { ... }`          | `(x) { ... }`                           | `=>` chỉ dùng cho **1 biểu thức**; `=> { x }` là trả về `Set`, `=> {}` là trả về `Map`! |
| `fn({ a, b = 1 })`        | `fn({required int a, int b = 1})`       | Named parameters là cú pháp gốc; gọi `fn(a: 5)` không cần `{}`                          |
| `cb?.()`                  | `cb?.call()`                            | Bắt buộc dùng `.call()` khi gọi hàm nullable                                            |
| `[...(ok ? [a] : [])]`    | `[if (ok) a]`                           | Có sẵn Collection `if`/`for` và null-aware spread `...?`                                |
| `{ ...user, age: 2 }`     | `user.copyWith(age: 2)`                 | Không spread được instance của `class` (chỉ spread được `Map`)                          |
| `if (val)` / `a \|\| b`   | `if (val != null)` / `a ?? b`           | Không có `undefined`, không có truthy/falsy; `if` chỉ nhận `bool`                       |
| `private x`               | `_x`                                    | Private theo cấp **file (library)**, không phải cấp `class`                             |
| `const obj = { a: 1 }`    | `final map = {'a': 1};`                 | Là `Map`, truy cập `map['a']` (trả về `int?`), không viết `map.a` được                  |
| `===` / `==`              | `identical(a, b)` / `==`                | `List`/`Map`/`Class` mặc định `==` theo tham chiếu; `Record` & `String` theo giá trị    |
| `type S = A \| B`         | `sealed class S {}`                     | Không có union type tùy ý; kết hợp `sealed class` + `switch` expression                 |
| `5 / 2`, `-10 % 3`        | `5 ~/ 2` (nguyên), `(-10).remainder(3)` | `/` luôn ra `double`; `%` của Dart luôn trả về số **không âm** (Euclidean)              |
| `catch (e) { throw e; }`  | `on MyEx catch (e, st) { rethrow; }`    | Dùng `on` lọc loại lỗi và `rethrow` để không làm mất stack trace gốc                    |
| `Promise` / `Web Worker`  | `Future` & `Stream` / `Isolate.run()`   | `Stream` tích hợp sẵn (cẩn thận Single vs Broadcast); `Isolate.run()` cực gọn           |
| `import { a } from './f'` | `import 'f.dart' show a;`               | Không có `default export`, không tự tìm `index.dart`, không destructuring import        |
