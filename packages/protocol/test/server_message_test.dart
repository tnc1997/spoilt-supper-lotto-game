import 'dart:convert';

import 'package:game_engine/game_engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

void main() {
  final deck = buildDeck();
  final alice = Player(name: 'Alice');
  final game = GameController(
    players: [alice, Player(name: 'Bob')],
    plates: {
      alice: [deck[0], deck[4]],
    },
    drawPile: deck.sublist(6),
    discardPile: [deck[5], deck[1]],
    currentPlayerIndex: 1,
    lastPlayerIndex: 0,
    drawnCard: deck[2],
    drawnFrom: Pile.draw,
  );
  final gameJson = {
    'players': [
      {'name': 'Alice', 'isAi': false},
      {'name': 'Bob', 'isAi': false},
    ],
    'plates': [
      {
        'cards': [deck[0].toJson(), deck[4].toJson()],
      },
      {'cards': <String>[]},
    ],
    'discardPile': [deck[5].toJson(), deck[1].toJson()],
    'drawPile': [
      for (final card
          in deck.sublist(6).toList()..sort((a, b) => a.id.compareTo(b.id)))
        card.toJson(),
    ],
    'currentPlayerIndex': 1,
    'lastPlayerIndex': 0,
    'drawnCard': deck[2].toJson(),
    'drawnFrom': 'draw',
  };

  final messages = <ServerMessage, Map<String, Object?>>{
    PlayerJoined(
      roomCode: 'ABCD',
      players: [alice, Player(name: 'Bob')],
      playerIndex: 1,
    ): {
      'type': 'playerJoined',
      'roomCode': 'ABCD',
      'players': [
        {'name': 'Alice', 'isAi': false},
        {'name': 'Bob', 'isAi': false},
      ],
      'playerIndex': 1,
    },
    GameStarted(game: game, playerIndex: 1): {
      'type': 'gameStarted',
      'game': gameJson,
      'playerIndex': 1,
    },
    CardDrawn(game: game): {'type': 'cardDrawn', 'game': gameJson},
    CardPlayed(
      game: game,
      card: deck[3],
      play: DrawnCardPlay.discard,
    ): {
      'type': 'cardPlayed',
      'game': gameJson,
      'card': deck[3].toJson(),
      'play': 'discard',
    },
    const MessageRejected(code: RejectionCode.notYourTurn, detail: 'Wait'): {
      'type': 'messageRejected',
      'code': 'notYourTurn',
      'detail': 'Wait',
    },
  };

  for (final MapEntry(key: message, value: json) in messages.entries) {
    test('${message.type} survives encoding and decoding', () {
      expect(jsonDecode(jsonEncode(message)), json);

      final decoded = ServerMessage.fromJson(jsonDecode(jsonEncode(message)));

      expect(decoded.runtimeType, message.runtimeType);
      expect(jsonDecode(jsonEncode(decoded)), json);
    });
  }

  test('ignores unrecognised fields, including nested ones', () {
    final source = jsonEncode({
      'type': 'cardDrawn',
      'game': {
        ...gameJson,
        'players': [
          {'name': 'Carol', 'isAi': false, 'extra': 1},
          {'name': 'Dan', 'isAi': false},
        ],
        'plates': [
          {'cards': <String>[], 'extra': 1},
          {'cards': <String>[]},
        ],
        'extra': 1,
      },
      'extra': 1,
    });

    expect(
      ServerMessage.fromJson(jsonDecode(source)),
      isA<CardDrawn>()
          .having((m) => m.game.players.first.name, 'name', 'Carol'),
    );
  });

  test('decodes its own encoding of an error without a code', () {
    const message = MessageRejected(code: null, detail: 'Full');

    expect(
      ServerMessage.fromJson(jsonDecode(jsonEncode(message))),
      isA<MessageRejected>().having((m) => m.code, 'code', isNull),
    );
  });

  test('reads an omitted error code as null', () {
    expect(
      ServerMessage.fromJson(
          jsonDecode('{"type":"messageRejected","detail":"Full"}')),
      isA<MessageRejected>().having((m) => m.code, 'code', isNull),
    );
  });

  test('keeps the detail of an unrecognised error code', () {
    expect(
      ServerMessage.fromJson(jsonDecode(
          '{"type":"messageRejected","code":"roomFull","detail":"Full"}')),
      isA<MessageRejected>()
          .having((m) => m.code, 'code', isNull)
          .having((m) => m.detail, 'detail', 'Full'),
    );
  });

  test('keeps the JSON of an invalid message out of its error message', () {
    expect(
      () => ServerMessage.fromJson(jsonDecode('{"type":"cardDrawn"}')),
      throwsA(isA<FormatException>()
          .having((e) => e.source, 'source', {'type': 'cardDrawn'}).having(
              (e) => e.toString(), 'toString', isNot(contains('type')))),
    );
  });

  test('decodes an unrecognised type without throwing', () {
    expect(
      ServerMessage.fromJson(jsonDecode('{"type":"wave"}')),
      isA<UnknownServerMessage>().having((m) => m.type, 'type', 'wave'),
    );
  });

  final invalid = {
    'a missing type': '{}',
    'a missing game': '{"type":"cardDrawn"}',
    'a joined player that is not an object':
        '{"type":"playerJoined","roomCode":"ABCD","players":[1],"playerIndex":0}',
    'an error code that is not a string':
        '{"type":"messageRejected","code":1,"detail":"Full"}',
    'a card of an unknown category': jsonEncode({
      'type': 'cardDrawn',
      'game': {
        ...gameJson,
        'drawnCard': {...deck[2].toJson(), 'category': 'nope'},
      },
    }),
    'an unknown pile': jsonEncode({
      'type': 'cardDrawn',
      'game': {...gameJson, 'drawnFrom': 'nope'},
    }),
    'a player that is not an object': jsonEncode({
      'type': 'cardDrawn',
      'game': {
        ...gameJson,
        'players': [1],
      },
    }),
  };

  for (final MapEntry(key: description, value: source) in invalid.entries) {
    test('throws a FormatException for $description', () {
      expect(() => ServerMessage.fromJson(jsonDecode(source)),
          throwsFormatException);
    });
  }
}
