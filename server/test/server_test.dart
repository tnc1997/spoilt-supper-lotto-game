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
    server = await startServer(
      InternetAddress.loopbackIPv4,
      0,
      password: 'secret',
    );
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

  /// Connects, and returns a function that sends a message, if given one, and
  /// waits for the next message from the server.
  Future<Future<ServerMessage> Function([Object?])> open() async {
    final webSocket = connect([subprotocol]);
    await webSocket.ready;

    final replies = StreamIterator(webSocket.stream);
    return ([message]) async {
      if (message != null) {
        webSocket.sink.add(message is String ? message : jsonEncode(message));
      }
      await replies.moveNext();
      return ServerMessage.fromJson(jsonDecode(replies.current as String));
    };
  }

  CreateRoom createRoom(String? playerName) {
    return CreateRoom(playerName: playerName, password: 'secret');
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

  for (final password in ['', 'Secret', 'secret ']) {
    test('refuses to create a room with the password "$password"', () async {
      final send = await open();

      expect(
        await send(CreateRoom(playerName: 'Alice', password: password)),
        rejects(RejectionCode.incorrectPassword),
      );
      expect(await send(createRoom('Alice')), isA<PlayerJoined>());
    });
  }

  for (final password in [null, '']) {
    test('refuses to start with the password "$password"', () async {
      final process = await Process.start(
        Platform.resolvedExecutable,
        ['run', 'bin/server.dart'],
        environment: {
          ...Map.of(Platform.environment)..remove('PASSWORD'),
          'PORT': '0',
          if (password != null) 'PASSWORD': password,
        },
        includeParentEnvironment: false,
      );

      addTearDown(process.kill);
      final errors = process.stderr.transform(utf8.decoder).join();
      unawaited(process.stdout.drain<void>());

      expect(await process.exitCode, 1);
      expect(await errors, contains('PASSWORD'));
    });
  }

  test('gives each room its own code', () async {
    final first = await (await open())(createRoom('Alice')) as PlayerJoined;
    final second = await (await open())(createRoom('Bob')) as PlayerJoined;

    expect(second.roomCode, isNot(first.roomCode));
  });

  for (final playerName in [null, '  ']) {
    test('names a player called "$playerName" after their seat', () async {
      final send = await open();

      expect(
        await send(createRoom(playerName)),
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

  /// Creates a room for Alice and returns its code.
  Future<String> createRoomCode() async {
    final reply = await (await open())(createRoom('Alice'));
    return (reply as PlayerJoined).roomCode;
  }

  JoinRoom joinRoom(String roomCode, [String? playerName]) {
    return JoinRoom(roomCode: roomCode, playerName: playerName);
  }

  Matcher joined(List<String> playerNames, int playerIndex) {
    return isA<PlayerJoined>()
        .having((m) => m.players.map((p) => p.name), 'names', playerNames)
        .having((m) => m.playerIndex, 'playerIndex', playerIndex);
  }

  test('tells everyone in the room that a player joined', () async {
    final alice = await open();
    final roomCode =
        (await alice(createRoom('Alice')) as PlayerJoined).roomCode;
    final bob = await open();

    expect(await bob(joinRoom(roomCode, ' Bob ')), joined(['Alice', 'Bob'], 1));
    expect(await alice(), joined(['Alice', 'Bob'], 0));
  });

  test('matches a room code ignoring case', () async {
    final roomCode = await createRoomCode();
    final send = await open();

    expect(
      await send(joinRoom(roomCode.toLowerCase())),
      isA<PlayerJoined>().having((m) => m.roomCode, 'roomCode', roomCode),
    );
  });

  test('refuses to join a room that does not exist', () async {
    final send = await open();

    expect(
      await send(joinRoom('ABCD')),
      rejects(RejectionCode.roomNotFound),
    );
  });

  test('seats 4 players, but no more', () async {
    final roomCode = await createRoomCode();

    for (var seat = 2; seat <= 4; seat++) {
      expect(
        await (await open())(joinRoom(roomCode)),
        isA<PlayerJoined>()
            .having((m) => m.players.last.name, 'last name', 'Player $seat'),
      );
    }

    expect(
      await (await open())(joinRoom(roomCode)),
      rejects(RejectionCode.roomFull),
    );
  });

  test('rejects a name over 20 characters when joining', () async {
    final roomCode = await createRoomCode();
    final send = await open();

    expect(
      await send(joinRoom(roomCode, 'a' * 21)),
      rejects(RejectionCode.invalidMessage),
    );
    expect(await send(joinRoom(roomCode, 'Bob')), joined(['Alice', 'Bob'], 1));
  });

  test('refuses to join a room for a connection already in one', () async {
    final roomCode = await createRoomCode();
    final send = await open();
    await send(joinRoom(roomCode));

    expect(
      await send(joinRoom(roomCode)),
      rejects(RejectionCode.actionNotAllowed),
    );
  });

  /// Creates a room for Alice and joins Bob to it, returning their functions.
  Future<List<Future<ServerMessage> Function([Object?])>> openRoom() async {
    final alice = await open();
    final roomCode =
        (await alice(createRoom('Alice')) as PlayerJoined).roomCode;
    final bob = await open();
    await bob(joinRoom(roomCode, 'Bob'));
    await alice();

    return [alice, bob];
  }

  Matcher started(int playerIndex) {
    return isA<GameStarted>().having(
        (m) => m.game.players.map((p) => p.name), 'names', [
      'Alice',
      'Bob'
    ]).having((m) => m.playerIndex, 'playerIndex', playerIndex);
  }

  for (final sender in [0, 1]) {
    test('starts the game when the player in seat $sender asks', () async {
      final players = await openRoom();

      expect(await players[sender](const StartGame()), started(sender));
      expect(await players[1 - sender](), started(1 - sender));
    });
  }

  test('refuses to start a game outside a room', () async {
    final send = await open();

    expect(
      await send(const StartGame()),
      rejects(RejectionCode.actionNotAllowed),
    );
  });

  test('refuses to start a game with 1 player', () async {
    final send = await open();
    await send(createRoom('Alice'));

    expect(
      await send(const StartGame()),
      rejects(RejectionCode.actionNotAllowed),
    );
  });

  test('refuses to start a game before the last one is won', () async {
    final [alice, bob] = await openRoom();
    await alice(const StartGame());
    await bob();

    expect(
      await bob(const StartGame()),
      rejects(RejectionCode.actionNotAllowed),
    );
  });

  test('refuses to join a room once its game has started', () async {
    final alice = await open();
    final roomCode =
        (await alice(createRoom('Alice')) as PlayerJoined).roomCode;
    await (await open())(joinRoom(roomCode, 'Bob'));
    await alice();
    await alice(const StartGame());

    expect(
      await (await open())(joinRoom(roomCode)),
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
