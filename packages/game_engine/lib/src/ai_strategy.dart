import 'card_type.dart';
import 'game.dart';
import 'pile.dart';

/// Makes the choices in a computer opponent's turn.
///
/// A turn has at most two choices: which pile to draw from, and whether to
/// place or discard the drawn card. The rest of the turn is decided by the
/// rules, so a strategy is only asked when there's a choice to make, and
/// whoever asks makes the moves on a `GameController`.
///
/// Each method is given the [Game] as it is when the choice is made, with
/// the computer opponent as its `currentPlayer`. Read it rather than hold
/// on to it, as [Game] explains.
abstract interface class AIStrategy {
  /// The pile to draw from at the start of the turn.
  ///
  /// Only asked when both piles can be drawn from, i.e. both
  /// [Game.canDrawFromDrawPile] and [Game.canDrawFromDiscardPile] are
  /// `true`.
  Pile choosePile(Game game);

  /// Whether to place the [Game.drawnCard] rather than discard it.
  ///
  /// Only asked when it can be either, i.e. both [Game.canPlaceDrawnCard]
  /// and [Game.canDiscardDrawnCard] are `true`, which is when it's a
  /// [CardType.standard] card whose slot on the plate is filled, so placing
  /// it replaces the card in that slot.
  bool shouldPlaceDrawnCard(Game game);
}
