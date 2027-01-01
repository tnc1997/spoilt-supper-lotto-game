import 'dart:io';

import 'package:protocol/protocol.dart';
import 'package:server/server.dart';
import 'package:test/test.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  late HttpServer server;

  setUp(() async {
    server = await startServer(InternetAddress.loopbackIPv4, 0);
  });

  tearDown(() => server.close(force: true));

  WebSocketChannel connect([Iterable<String>? protocols]) {
    return WebSocketChannel.connect(
      Uri.parse('ws://localhost:${server.port}'),
      protocols: protocols,
    );
  }

  test('upgrades a WebSocket request that asks for the subprotocol', () async {
    final webSocket = connect([subprotocol]);

    await webSocket.ready;

    expect(webSocket.protocol, subprotocol);
    await webSocket.sink.close();
  });

  test('refuses a WebSocket request for another subprotocol', () async {
    final webSocket = connect(['v0.spoiltsupper.thomasclark.app']);

    await expectLater(
      webSocket.ready,
      throwsA(isA<WebSocketChannelException>()),
    );
  });

  test('refuses a WebSocket request without a subprotocol', () async {
    final webSocket = connect();

    await expectLater(
      webSocket.ready,
      throwsA(isA<WebSocketChannelException>()),
    );
  });

  test('responds to a plain HTTP request with 404 Not Found', () async {
    final client = HttpClient();
    addTearDown(client.close);

    final request = await client.get('localhost', server.port, '/');
    final response = await request.close();

    expect(response.statusCode, HttpStatus.notFound);
  });
}
