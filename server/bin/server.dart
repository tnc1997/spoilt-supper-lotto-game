import 'dart:io';

import 'package:server/server.dart';

Future<void> main() async {
  final password = Platform.environment['PASSWORD'];
  if (password == null || password.isEmpty) {
    stderr.writeln('Set the PASSWORD environment variable to the password for '
        'creating rooms.');
    exitCode = 1;
    return;
  }

  final ip = InternetAddress.anyIPv4;
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await startServer(ip, port, password: password);
  print('Server listening on port ${server.port}');
}
