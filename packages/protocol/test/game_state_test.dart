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
