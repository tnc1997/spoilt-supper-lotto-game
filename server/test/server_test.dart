import 'dart:async';
import 'dart:convert';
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

  /// Connects, and returns a function that sends a message and waits for the
  /// reply.
  Future<Future<ServerMessage> Function(Object)> open() async {
    final webSocket = connect([subprotocol]);
    await webSocket.ready;

    final replies = StreamIterator(webSocket.stream);
    return (message) async {
      webSocket.sink.add(message is String ? message : jsonEncode(message));
      await replies.moveNext();
      return ServerMessage.fromJson(jsonDecode(replies.current as String));
    };
  }

  CreateRoom createRoom(String? name) {
    return CreateRoom(name: name, password: '');
  }

  Matcher rejects(RejectionCode code) {
    return isA<MessageRejected>().having((m) => m.code, 'code', code);
  }

  test('creates a room and puts the sender in it', () async {
    final send = await open();

    expect(
      await send(createRoom(' Alice ')),
      isA<PlayerJoined>()
          .having((m) => m.roomCode, 'roomCode', matches(r'^[A-Z]{4}$'))
          .having((m) => m.players.map((p) => p.name), 'names',
              ['Alice']).having((m) => m.playerIndex, 'playerIndex', 0),
    );
  });

  test('gives each room its own code', () async {
    final first = await (await open())(createRoom('Alice')) as PlayerJoined;
    final second = await (await open())(createRoom('Bob')) as PlayerJoined;

    expect(second.roomCode, isNot(first.roomCode));
  });

  for (final name in [null, '  ']) {
    test('names a player called "$name" after their seat', () async {
      final send = await open();

      expect(
        await send(createRoom(name)),
        isA<PlayerJoined>()
            .having((m) => m.players.map((p) => p.name), 'names', ['Player 1']),
      );
    });
  }

  test('accepts a name of 20 characters, but no more', () async {
    final send = await open();

    expect(
      await send(createRoom('a' * 21)),
      rejects(RejectionCode.invalidMessage),
    );
    expect(await send(createRoom('a' * 20)), isA<PlayerJoined>());
  });

  test('refuses to create a room for a connection already in one', () async {
    final send = await open();
    await send(createRoom('Alice'));

    expect(
      await send(createRoom('Alice')),
      rejects(RejectionCode.actionNotAllowed),
    );
  });

  for (final message in [
    'nope',
    '[]',
    '{"type":"createRoom"}',
    '{"type":"wave"}',
  ]) {
    test('rejects $message as invalid', () async {
      final send = await open();

      expect(await send(message), rejects(RejectionCode.invalidMessage));
    });
  }
}
