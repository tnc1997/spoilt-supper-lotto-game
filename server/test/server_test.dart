import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:game_engine/game_engine.dart';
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

  const moves = <ClientMessage>[
    DrawFromDrawPile(),
    DrawFromDiscardPile(),
    PlaceDrawnCard(),
    DiscardDrawnCard(),
  ];

  /// Opens a room for Alice and Bob and starts its game.
  Future<(List<Future<ServerMessage> Function([Object?])>, Game)>
      startGame() async {
    final players = await openRoom();
    final reply = await players[0](const StartGame()) as GameStarted;
    await players[1]();

    return (players, reply.game);
  }

  /// Sends [message] from the player in seat [sender], and returns the reply,
  /// after checking that the other player was sent the same one.
  Future<ServerMessage> broadcast(
    List<Future<ServerMessage> Function([Object?])> players,
    int sender,
    ClientMessage message,
  ) async {
    final reply = await players[sender](message);
    expect(reply, isNot(isA<MessageRejected>()));
    expect((await players[1 - sender]()).toJson(), reply.toJson());

    return reply;
  }

  /// Draws a card for the current player, then places it if that gets them
  /// closer to a full plate, or discards it if not.
  Future<CardPlayed> takeTurn(
    List<Future<ServerMessage> Function([Object?])> players,
    Game game,
  ) async {
    final sender = game.currentPlayerIndex;
    final drawn = await broadcast(
        players,
        sender,
        game.canDrawFromDrawPile
            ? const DrawFromDrawPile()
            : const DrawFromDiscardPile()) as CardDrawn;

    final category = drawn.game.drawnCard!.category;
    final plate = drawn.game.plateOf(drawn.game.currentPlayer);

    return await broadcast(
        players,
        sender,
        drawn.game.canPlaceDrawnCard && !plate.isFilled(category)
            ? const PlaceDrawnCard()
            : const DiscardDrawnCard()) as CardPlayed;
  }

  test('sends everyone the card drawn and then placed', () async {
    final (players, _) = await startGame();

    final drawn =
        await broadcast(players, 0, const DrawFromDrawPile()) as CardDrawn;
    expect(drawn.game.drawnFrom, Pile.draw);

    expect(
      await broadcast(players, 0, const PlaceDrawnCard()),
      isA<CardPlayed>()
          .having((m) => m.card, 'card', drawn.game.drawnCard)
          .having((m) => m.play, 'play', DrawnCardPlay.place)
          .having((m) => m.game.lastPlayerIndex, 'lastPlayerIndex', 0)
          .having((m) => m.game.currentPlayerIndex, 'currentPlayerIndex', 1),
    );
  });

  test('lets the next player draw a discarded card', () async {
    var (players, game) = await startGame();

    CardPlayed played;
    do {
      if (game.isGameOver) {
        game = (await players[0](const StartGame()) as GameStarted).game;
        await players[1]();
      }
      played = await takeTurn(players, game);
      game = played.game;
    } while (played.play != DrawnCardPlay.discard);

    expect(
      await broadcast(
          players, game.currentPlayerIndex, const DrawFromDiscardPile()),
      isA<CardDrawn>()
          .having((m) => m.game.drawnCard, 'drawnCard', played.card)
          .having((m) => m.game.drawnFrom, 'drawnFrom', Pile.discard),
    );
  });

  test('starts a rematch once the game is won', () async {
    var (players, game) = await startGame();

    while (!game.isGameOver) {
      game = (await takeTurn(players, game)).game;
    }

    for (final sender in [0, 1]) {
      expect(
        await players[sender](const DrawFromDrawPile()),
        rejects(RejectionCode.actionNotAllowed),
      );
    }

    final rematch = await players[1](const StartGame());
    expect(rematch, started(1));
    expect((rematch as GameStarted).game.isGameOver, isFalse);
    expect(await players[0](), started(0));
  });

  for (final move in moves) {
    test('rejects ${move.type} from a player out of turn', () async {
      final (players, _) = await startGame();

      expect(await players[1](move), rejects(RejectionCode.notYourTurn));
      // Nothing was sent to the other player, so this is their next message.
      expect(await players[0](const DrawFromDrawPile()), isA<CardDrawn>());
    });

    test('rejects ${move.type} without a game', () async {
      final outsider = await open();
      expect(await outsider(move), rejects(RejectionCode.actionNotAllowed));

      final [alice, _] = await openRoom();
      expect(await alice(move), rejects(RejectionCode.actionNotAllowed));
    });
  }

  for (final move in moves.skip(1)) {
    test('rejects ${move.type} at the start of a game', () async {
      final (players, _) = await startGame();

      expect(await players[0](move), rejects(RejectionCode.actionNotAllowed));
    });
  }

  test('rejects drawing a second card', () async {
    final (players, _) = await startGame();
    await broadcast(players, 0, const DrawFromDrawPile());

    expect(
      await players[0](const DrawFromDrawPile()),
      rejects(RejectionCode.actionNotAllowed),
    );
    // Nothing was sent to the other player, so this is their next message.
    await broadcast(players, 0, const PlaceDrawnCard());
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
