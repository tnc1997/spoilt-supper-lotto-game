import 'dart:convert';

import 'package:game_engine/game_engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

void main() {
  final deck = buildDeck();
  final state = GameState(
    players: [
      PlayerState(name: 'Alice', plate: [deck[0], deck[4]]),
      const PlayerState(name: 'Bob', plate: []),
    ],
    currentPlayerIndex: 1,
    winnerIndex: null,
    drawPileCount: 25,
    discardPileCount: 2,
    discardPileTop: deck[1],
    drawnCard: deck[2],
    drawnFrom: Pile.draw,
    canDrawFromDrawPile: false,
    canDrawFromDiscardPile: false,
    canPlaceDrawnCard: true,
    canDiscardDrawnCard: false,
  );
  final stateJson = {
    'players': [
      {
        'name': 'Alice',
        'plate': [deck[0].id, deck[4].id],
      },
      {'name': 'Bob', 'plate': <String>[]},
    ],
    'currentPlayerIndex': 1,
    'winnerIndex': null,
    'drawPileCount': 25,
    'discardPileCount': 2,
    'discardPileTop': deck[1].id,
    'drawnCard': deck[2].id,
    'drawnFrom': 'draw',
    'canDrawFromDrawPile': false,
    'canDrawFromDiscardPile': false,
    'canPlaceDrawnCard': true,
    'canDiscardDrawnCard': false,
  };

  final messages = <ServerMessage, Map<String, Object?>>{
    GameStarted(state: state, playerIndex: 1): {
      'type': 'gameStarted',
      'state': stateJson,
      'playerIndex': 1,
    },
    CardDrawn(state: state): {'type': 'cardDrawn', 'state': stateJson},
    CardPlayed(
      state: state,
      playerIndex: 0,
      card: deck[3],
      play: DrawnCardPlay.discard,
    ): {
      'type': 'cardPlayed',
      'state': stateJson,
      'playerIndex': 0,
      'card': deck[3].id,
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
      'state': {
        ...stateJson,
        'players': [
          {'name': 'Carol', 'plate': <String>[], 'isAi': true},
        ],
        'extra': 1,
      },
      'extra': 1,
    });

    expect(
      ServerMessage.fromJson(jsonDecode(source)),
      isA<CardDrawn>()
          .having((m) => m.state.players.single.name, 'name', 'Carol'),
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
    'a missing state': '{"type":"cardDrawn"}',
    'a missing nullable field': jsonEncode({
      'type': 'cardDrawn',
      'state': {...stateJson}..remove('winnerIndex'),
    }),
    'an unknown card': jsonEncode({
      'type': 'cardDrawn',
      'state': {...stateJson, 'drawnCard': 'nope'},
    }),
    'an unknown pile': jsonEncode({
      'type': 'cardDrawn',
      'state': {...stateJson, 'drawnFrom': 'nope'},
    }),
    'a player that is not an object': jsonEncode({
      'type': 'cardDrawn',
      'state': {
        ...stateJson,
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
