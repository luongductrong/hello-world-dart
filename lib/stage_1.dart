// lib\stage_1.dart

import 'dart:io' as io;
import 'dart:convert' as convert;

const defaultEnv = 'dev';
const defaultPort = 8080;
const defaultTimeout = 30.0;
const allowedEnvs = ['dev', 'staging', 'prod'];

void run() {
  String? appName;
  String appEnv = defaultEnv;
  int appPort = defaultPort;
  double timeoutRequest = defaultTimeout;
  String? apiKey;

  print('--- KHỞI TẠO CẤU HÌNH ỨNG DỤNG ---');
  while (appName == null) {
    final name = getUserInput('Tên ứng dụng (bắt buộc)');
    if (name.isNotEmpty) {
      appName = name;
    } else {
      print('Tên ứng dụng không được bỏ trống!');
    }
  }

  final env = getUserInput(
    'Môi trường [${allowedEnvs.join('/')}] (mặc định: $defaultEnv)',
  );
  if (env.isNotEmpty) {
    if (allowedEnvs.contains(env)) {
      appEnv = env;
    } else {
      print(
        '[Cảnh báo] Môi trường không hợp lệ, tự động dùng mặc định: $defaultEnv',
      );
    }
  }

  final rawPort = getUserInput('Cổng server (mặc định: $defaultPort)');
  if (rawPort.isNotEmpty) {
    final port = int.tryParse(rawPort);
    if (port != null && port >= 1 && port <= 65535) {
      appPort = port;
    } else {
      print(
        '[Cảnh báo] Cổng không hợp lệ, tự động dùng mặc định: $defaultPort',
      );
    }
  }

  final rawTimeout = getUserInput(
    'Timeout tính bằng giây (mặc định: $defaultTimeout)',
  );
  if (rawTimeout.isNotEmpty) {
    final timeout = double.tryParse(rawTimeout);
    if (timeout != null && timeout > 0) {
      timeoutRequest = timeout;
    } else {
      print(
        '[Cảnh báo] Timeout không hợp lệ, tự động dùng mặc định: $defaultTimeout',
      );
    }
  }

  final rawKey = getUserInput('API Key (Enter để bỏ qua)');
  apiKey = resolveApiKey(rawKey);

  //
  final config = buildConfigReport(
    appName: appName,
    environment: appEnv,
    port: appPort,
    timeoutSeconds: timeoutRequest,
    isProduction: appEnv == 'prod',
    apiKey: apiKey,
  );
  print(config);
}

String getUserInput(String prompt) {
  io.stdout.write('$prompt: ');
  final rawInput = io.stdin.readLineSync(encoding: convert.utf8);
  return rawInput?.trim() ?? '';
}

String? resolveApiKey(String? rawKey) {
  if (rawKey != null) {
    final key = rawKey.trim();
    return key.isEmpty ? null : key;
  }
  return null;
}

String buildConfigReport({
  required String appName,
  String environment = defaultEnv,
  int port = defaultPort,
  double timeoutSeconds = defaultTimeout,
  bool isProduction = false,
  String? apiKey,
}) {
  final buffer = StringBuffer()
    ..writeln('\n========================================')
    ..writeln('CẤU HÌNH ĐÃ KHỞI TẠO THÀNH CÔNG')
    ..writeln('- Ứng dụng  : $appName')
    ..writeln('- Môi trường: $environment')
    ..writeln('- Cổng      : $port')
    ..writeln('- Timeout   : ${timeoutSeconds.toStringAsFixed(1)}s')
    ..writeln('- API Key   : ${apiKey ?? 'CHƯA CẤU HÌNH'}')
    ..write(
      isProduction
          ? '[LƯU Ý PROD] Đã bật chế độ production: Tắt debug log và bật HTTPS!\n'
          : '',
    )
    ..writeln('========================================');

  return buffer.toString();
}
