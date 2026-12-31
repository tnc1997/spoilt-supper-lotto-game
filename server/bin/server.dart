import 'dart:io';

import 'package:server/server.dart';

Future<void> main() async {
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await startServer(InternetAddress.anyIPv4, port);
  print('Listening on port ${server.port}');
}
