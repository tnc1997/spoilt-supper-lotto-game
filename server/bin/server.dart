import 'dart:io';

import 'package:server/server.dart';

Future<void> main() async {
  final ip = InternetAddress.anyIPv4;
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await startServer(ip, port);
  print('Server listening on port ${server.port}');
}
