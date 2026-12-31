import 'package:game_engine/game_engine.dart';

import 'player_state.dart';

/// Everything about a game that its players may see.
///
/// Every player is sent the same state, including the drawn card, as everyone
/// would see it at the table. The order of the draw pile is left out, so only
/// the number of cards in it is known.
///
/// The app runs no rules, so the state also says which moves the current
/// player can make. These are the same for every recipient, so the app must
/// only offer them to the player whose turn it is.
class GameState {
  /// The players in turn order.
  final List<PlayerState> players;

  /// The index into [players] of the player whose turn it is.
  final int currentPlayerIndex;

  /// The index into [players] of the winner, or `null` if no one has won.
  final int? winnerIndex;

  /// The number of cards in the draw pile.
  final int drawPileCount;

  /// The number of cards in the discard pile.
  final int discardPileCount;

  /// The card on top of the discard pile, or `null` if the pile is empty.
  final Card? discardPileTop;

  /// The card the current player has drawn and not yet played, if any.
  final Card? drawnCard;

  /// The pile the [drawnCard] came from, or `null` if there isn't one.
  final Pile? drawnFrom;

  /// Whether the current player can draw from the draw pile.
  final bool canDrawFromDrawPile;

  /// Whether the current player can draw from the discard pile.
  final bool canDrawFromDiscardPile;

  /// Whether the current player can place the [drawnCard].
  final bool canPlaceDrawnCard;

  /// Whether the current player can discard the [drawnCard].
  final bool canDiscardDrawnCard;

  const GameState({
    required this.players,
    required this.currentPlayerIndex,
    required this.winnerIndex,
    required this.drawPileCount,
    required this.discardPileCount,
    required this.discardPileTop,
    required this.drawnCard,
    required this.drawnFrom,
    required this.canDrawFromDrawPile,
    required this.canDrawFromDiscardPile,
    required this.canPlaceDrawnCard,
    required this.canDiscardDrawnCard,
  });

  /// The state of [game] as it is now.
  factory GameState.fromGame(Game game) => GameState(
        players: [
          for (final player in game.players)
            PlayerState(
              name: player.name,
              plate: List.of(game.plateOf(player).cards),
            ),
        ],
        currentPlayerIndex: game.currentPlayerIndex,
        winnerIndex: game.winnerIndex,
        drawPileCount: game.drawPile.length,
        discardPileCount: game.discardPile.length,
        discardPileTop: game.discardPile.isEmpty ? null : game.discardPile.last,
        drawnCard: game.drawnCard,
        drawnFrom: game.drawnFrom,
        canDrawFromDrawPile: game.canDrawFromDrawPile,
        canDrawFromDiscardPile: game.canDrawFromDiscardPile,
        canPlaceDrawnCard: game.canPlaceDrawnCard,
        canDiscardDrawnCard: game.canDiscardDrawnCard,
      );

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory GameState.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'players': final List<Object?> players,
          'currentPlayerIndex': final int currentPlayerIndex,
          'winnerIndex': final int? winnerIndex,
          'drawPileCount': final int drawPileCount,
          'discardPileCount': final int discardPileCount,
          'discardPileTop': final String? discardPileTop,
          'drawnCard': final String? drawnCard,
          'drawnFrom': final String? drawnFrom,
          'canDrawFromDrawPile': final bool canDrawFromDrawPile,
          'canDrawFromDiscardPile': final bool canDrawFromDiscardPile,
          'canPlaceDrawnCard': final bool canPlaceDrawnCard,
          'canDiscardDrawnCard': final bool canDiscardDrawnCard,
        }) {
      return GameState(
        players: [
          for (final player in players)
            if (player is Map<String, Object?>)
              PlayerState.fromJson(player)
            else
              throw FormatException('A player must be an object', player),
        ],
        currentPlayerIndex: currentPlayerIndex,
        winnerIndex: winnerIndex,
        drawPileCount: drawPileCount,
        discardPileCount: discardPileCount,
        discardPileTop:
            discardPileTop == null ? null : Card.fromJson(discardPileTop),
        drawnCard: drawnCard == null ? null : Card.fromJson(drawnCard),
        drawnFrom: drawnFrom == null ? null : Pile.fromJson(drawnFrom),
        canDrawFromDrawPile: canDrawFromDrawPile,
        canDrawFromDiscardPile: canDrawFromDiscardPile,
        canPlaceDrawnCard: canPlaceDrawnCard,
        canDiscardDrawnCard: canDiscardDrawnCard,
      );
    }

    throw FormatException('Could not deserialize GameState, json=$json');
  }

  /// This state as a JSON object.
  Map<String, Object?> toJson() => {
        'players': [for (final player in players) player.toJson()],
        'currentPlayerIndex': currentPlayerIndex,
        'winnerIndex': winnerIndex,
        'drawPileCount': drawPileCount,
        'discardPileCount': discardPileCount,
        'discardPileTop': discardPileTop?.toJson(),
        'drawnCard': drawnCard?.toJson(),
        'drawnFrom': drawnFrom?.toJson(),
        'canDrawFromDrawPile': canDrawFromDrawPile,
        'canDrawFromDiscardPile': canDrawFromDiscardPile,
        'canPlaceDrawnCard': canPlaceDrawnCard,
        'canDiscardDrawnCard': canDiscardDrawnCard,
      };
}
