import 'dart:io';

import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  late HttpServer server;

  setUp(() async {
    server = await startServer(InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() => server.close(force: true));

  test('upgrades a WebSocket request', () async {
    final webSocket = WebSocketChannel.connect(
      Uri.parse('ws://localhost:${server.port}'),
    );

    await webSocket.ready;
    await webSocket.sink.close();
  });

  test('responds to a plain HTTP request with 404 Not Found', () async {
    final client = HttpClient();
    addTearDown(client.close);

    final request = await client.get('localhost', server.port, '/');
    final response = await request.close();

    expect(response.statusCode, HttpStatus.notFound);
  });
}
