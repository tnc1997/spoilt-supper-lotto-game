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
    'seats': [
      {
        'player': {'name': 'Alice', 'isAi': false},
        'plate': {
          'cards': [deck[0].toJson(), deck[4].toJson()],
        },
      },
      {
        'player': {'name': 'Bob', 'isAi': false},
        'plate': {'cards': <String>[]},
      },
    ],
    'discardPile': [deck[5].toJson(), deck[1].toJson()],
    'drawPileCount': 24,
    'currentPlayerIndex': 1,
    'lastPlayerIndex': 0,
    'drawnCard': deck[2].toJson(),
    'drawnFrom': 'draw',
  };

  final messages = <ServerMessage, Map<String, Object?>>{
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
    const ErrorMessage(code: ErrorCode.notYourTurn, message: 'Wait'): {
      'type': 'error',
      'code': 'notYourTurn',
      'message': 'Wait',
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
        'seats': [
          {
            'player': {'name': 'Carol', 'isAi': false, 'extra': 1},
            'plate': {'cards': <String>[], 'extra': 1},
            'extra': 1,
          },
          {
            'player': {'name': 'Dan', 'isAi': false},
            'plate': {'cards': <String>[]},
          },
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
    const message = ErrorMessage(code: null, message: 'Full');

    expect(
      ServerMessage.fromJson(jsonDecode(jsonEncode(message))),
      isA<ErrorMessage>().having((m) => m.code, 'code', isNull),
    );
  });

  test('keeps the message of an unrecognised error code', () {
    expect(
      ServerMessage.fromJson(
          jsonDecode('{"type":"error","code":"roomFull","message":"Full"}')),
      isA<ErrorMessage>()
          .having((m) => m.code, 'code', isNull)
          .having((m) => m.message, 'message', 'Full'),
    );
  });

  test('decodes an unrecognised type without throwing', () {
    expect(
      ServerMessage.fromJson(jsonDecode('{"type":"wave"}')),
      isA<UnknownServerMessage>().having((m) => m.type, 'type', 'wave'),
    );
  });

  final invalid = {
    'text that is not JSON': 'nonsense',
    'a value that is not an object': '[1]',
    'a missing type': '{}',
    'a missing game': '{"type":"cardDrawn"}',
    'a missing nullable field': jsonEncode({
      'type': 'cardDrawn',
      'game': {...gameJson}..remove('lastPlayerIndex'),
    }),
    'an unknown card': jsonEncode({
      'type': 'cardDrawn',
      'game': {...gameJson, 'drawnCard': 'nope'},
    }),
    'an unknown pile': jsonEncode({
      'type': 'cardDrawn',
      'game': {...gameJson, 'drawnFrom': 'nope'},
    }),
    'a seat that is not an object': jsonEncode({
      'type': 'cardDrawn',
      'game': {
        ...gameJson,
        'seats': [1],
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
