// lib\lesson_1_2.dart

void run() {
  print(formatNickname(null));
  print(formatNickname('   '));
  print(formatNickname('  DartDev  '));

  String? cachedRole;
  cachedRole ??= 'viewer';
  // IDE: The left operand can't be null, so the right operand is never executed.
  // cachedRole ??= 'admin';
  print(cachedRole);

  String? token;
  // Lỗi deadcode tại đây
  // ignore: dead_code
  print(token?.length ?? 0);
  // Null check operator used on a null value
  // print(token!.length);

  late final config = loadConfig();
  print('1. The app has finished launching');
  print('2. First reading: $config'); // loadConfig chạy
  print('3. Second reading: $config');

  late String sessionId;
  // Late variable 'sessionId' without initializer is definitely unassigned.
  // print(sessionId);

  sessionId = 'abc';
  print(sessionId);
}

String formatNickname(String? rawName) {
  if (rawName == null) return 'Anonymous';

  final trimmed = rawName.trim();

  return trimmed.isEmpty ? 'Anonymous' : trimmed;
}

String loadConfig() {
  print('--> Reading config...');
  return 'ENV=DEV';
}
