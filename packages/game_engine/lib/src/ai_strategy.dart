import 'card.dart';
import 'card_type.dart';
import 'game.dart';
import 'pile.dart';
import 'plate.dart';

/// Makes the choices in a computer opponent's turn, taking a food card that
/// the plate still needs, and otherwise drawing blind.
///
/// The plate needs a food card if its slot is empty or holds a
/// [CardType.spoilt] card. A spoilt card is never taken from the discard
/// pile, even though it could go into an empty slot, since it doesn't count
/// towards a full plate.
///
/// A turn has at most two choices: which pile to draw from, and whether to
/// place or discard the drawn card. The rest of the turn is decided by the
/// rules, so a strategy is only asked when there's a choice to make, and
/// whoever asks makes the moves on a `GameController`.
///
/// Each method is given the [Game] as it is when the choice is made, with
/// the computer opponent as its `currentPlayer`. Read it rather than hold
/// on to it, as [Game] explains.
class AiStrategy {
  const AiStrategy();

  /// The pile to draw from at the start of the turn.
  ///
  /// Only asked when both piles can be drawn from, i.e. both
  /// [Game.canDrawFromDrawPile] and [Game.canDrawFromDiscardPile] are
  /// `true`.
  Pile choosePile(Game game) =>
      _isNeeded(game.discardPile.last, game.plateOf(game.currentPlayer))
          ? Pile.discard
          : Pile.draw;

  /// Whether to place the [Game.drawnCard] rather than discard it.
  ///
  /// Only asked when it can be either, i.e. both [Game.canPlaceDrawnCard]
  /// and [Game.canDiscardDrawnCard] are `true`, which is when it's a
  /// [CardType.standard] card whose slot on the plate has a card, so placing
  /// it replaces the card in that slot.
  bool shouldPlaceDrawnCard(Game game) =>
      _isNeeded(game.drawnCard!, game.plateOf(game.currentPlayer));

  /// Whether [card] would fill an unfilled slot on [plate].
  bool _isNeeded(Card card, Plate plate) =>
      card.type == CardType.standard && !plate.isFilled(card.category);
}
