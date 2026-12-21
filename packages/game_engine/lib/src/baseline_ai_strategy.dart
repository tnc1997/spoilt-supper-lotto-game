import 'ai_strategy.dart';
import 'card.dart';
import 'card_type.dart';
import 'game.dart';
import 'pile.dart';

/// Takes a food card that the plate still needs, and otherwise draws blind.
///
/// The plate needs a food card if its slot is empty or holds a
/// [CardType.spoilt] card. A spoilt card is never taken from the discard
/// pile, even though it could go into an empty slot, since it doesn't count
/// towards a full plate.
class BaselineAiStrategy implements AiStrategy {
  const BaselineAiStrategy();

  @override
  Pile choosePile(Game game) =>
      _isNeeded(game.discardPile.last, game) ? Pile.discard : Pile.draw;

  @override
  bool shouldPlaceDrawnCard(Game game) => _isNeeded(game.drawnCard!, game);

  /// Whether [card] would fill an unfilled slot on the current player's
  /// plate.
  bool _isNeeded(Card card, Game game) =>
      card.type == CardType.standard &&
      !game.plateOf(game.currentPlayer).isFilled(card.category);
}
