/// A way of playing the drawn card.
enum DrawnCardPlay {
  /// Places the card in its slot on the current player's plate, replacing
  /// the card in it, if any.
  place,

  /// Discards the card onto the discard pile.
  discard,
}
