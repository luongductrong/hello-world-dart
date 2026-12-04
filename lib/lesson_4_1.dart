// lib\lesson_4_1.dart

// Tasks:
//
// 1. Hybrid Record Return & Record Destructuring:
//   - Write a function (bool, {String reason}) validatePassword(String password):
//     * If password.length < 8 -> return (false, reason: 'Password must be at least 8 characters').
//     * If !password.contains(RegExp(r'\d')) -> return (false, reason: 'Password must contain at least 1 digit').
//     * Otherwise -> return (true, reason: 'Valid password').
//   - In run(), test with '12345' and 'dart314pro', using Record destructuring
//     `final (isValid, :reason) = ...;` to print the results.
//
// 2. Value Equality & Using Records as Composite Map Keys:
//   - Create 2 named records with swapped field order:
//     const pointA = (x: 10, y: 20);
//     const pointB = (y: 20, x: 10);
//     Print pointA == pointB (must be true).
//   - Create `final routeTitles = <({String locale, String path}), String>{ ... };` with 2 key-value pairs:
//     * (locale: 'vi', path: '/home'): 'Home (VI)'
//     * (locale: 'en', path: '/home'): 'Home'
//   - Look up and print the title using a freshly constructed record literal:
//     `routeTitles[(path: '/home', locale: 'vi')]`
//     (intentionally swap `path` and `locale` order to verify Dart still matches the same type and key).
//
// 3. Object Destructuring, List Rest Pattern & Multi-Wildcard `_`:
//   - Create class ServerConfig with 3 final fields: `host` (String), `port` (int), `useSsl` (bool),
//     and a const constructor.
//   - Create a config instance and use Object Destructuring:
//     `final ServerConfig(:host, port: serverPort) = config;` to extract and print them.
//   - Given `final events = ['BOOT', 'LOAD_ENV', 'CONNECT_DB', 'LISTEN_PORT', 'READY'];`:
//     * Use List Destructuring with multiple `_` wildcards and a rest element `...` in a single line
//       to extract `firstEvent` (1st item), `dbEvent` (3rd item), and `otherEvents` (4th item onward),
//       skipping the 2nd item with `_`.
//     * Print all 3 extracted variables, and swap 2 variables `var (a, b) = (100, 999);` using a Record pattern.

void run() {
  final (isValid, :reason) = validatePassword('12345');
  print('isValid: $isValid - Reason: $reason');

  final (isValid2, reason: reason2) = validatePassword('dart314pro');
  print('isValid: $isValid2 - Reason: $reason2');

  //
  const pointA = (x: 10, y: 20);
  const pointB = (y: 20, x: 10);

  print('pointA == pointB?: ${pointA == pointB}');
  //
  final routeTitles = <({String locale, String path}), String>{
    (locale: 'vi', path: '/home'): 'Trang chủ',
    (locale: 'en', path: '/home'): 'Home',
  };

  print(routeTitles[(path: '/home', locale: 'vi')]);
  //
  const config = ServerConfig(host: 'iamgroot', port: 3715, useSsl: true);
  final ServerConfig(:host, port: serverPort) = config;

  print('Host: $host - Port: $serverPort');
  //
  final events = ['BOOT', 'LOAD_ENV', 'CONNECT_DB', 'LISTEN_PORT', 'READY'];
  final [firstEvent, _, dbEvent, ...otherEvents] = events;
  print(
    'First event: $firstEvent - DB event: $dbEvent - Other events: $otherEvents',
  );
  //
  var (a, b) = (100, 999);
  print('a = $a, b = $b');
  (a, b) = (b, a);
  print('a = $a, b = $b');
}

class ServerConfig {
  final String host;
  final int port;
  final bool useSsl;

  const ServerConfig({
    required this.host,
    required this.port,
    required this.useSsl,
  });
}

(bool, {String reason}) validatePassword(String password) {
  if (password.length < 8) {
    return (false, reason: 'Mật khẩu phải có ít nhất 8 ký tự');
  }
  if (!password.contains(RegExp(r'\d'))) {
    return (false, reason: 'Mật khẩu phải chứa ít nhất 1 chữ số');
  }
  return (true, reason: 'Mật khẩu hợp lệ');
}
