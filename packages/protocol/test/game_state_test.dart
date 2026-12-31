import 'dart:convert';

import 'package:game_engine/game_engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

void main() {
  final players = [Player(name: 'Alice'), Player(name: 'Bob')];
  final deck = buildDeck();

  test('takes the state of a game', () {
    final game = GameController(
      players: players,
      plates: {
        players[0]: [deck[0]],
      },
      drawPile: deck.sublist(3),
      discardPile: [deck[1], deck[2]],
    );

    final state = GameState.fromGame(game);

    expect(state.players.map((p) => p.name), ['Alice', 'Bob']);
    expect(state.players[0].plate, [deck[0]]);
    expect(state.drawPileCount, deck.length - 3);
    expect(state.discardPileCount, 2);
    expect(state.discardPileTop, deck[2]);
    expect(state.canDrawFromDrawPile, isTrue);
    expect(state.canDrawFromDiscardPile, isTrue);
  });

  test('takes the drawn card, and survives encoding and decoding', () {
    final game = GameController(
      players: players,
      drawPile: deck.sublist(1),
      drawnCard: deck[0],
      drawnFrom: Pile.draw,
    );

    final state = GameState.fromJson(GameState.fromGame(game).toJson());

    expect(state.drawnCard, deck[0]);
    expect(state.drawnFrom, Pile.draw);
    expect(state.canPlaceDrawnCard, isTrue);
    expect(state.canDiscardDrawnCard, isFalse);
    expect(state.discardPileTop, isNull);
    expect(state.winnerIndex, isNull);
  });

  test('takes the winner of a game', () {
    final game = GameController(
      players: players,
      plates: {
        players[1]: [for (var i = 0; i < 20; i += 4) deck[i]],
      },
      drawPile: [],
    );

    expect(GameState.fromGame(game).winnerIndex, 1);
  });

  test('does not reveal the order of the draw pile', () {
    String encode(List<Card> drawPile) => jsonEncode(
          GameState.fromGame(
            GameController(players: players, drawPile: drawPile),
          ).toJson(),
        );

    final encoded = encode(deck);

    expect(encode(deck.reversed.toList()), encoded);

    for (final card in deck) {
      expect(encoded, isNot(contains(card.id)));
    }
  });
}
