/// A way of playing the drawn card.
enum DrawnCardPlay {
  /// Places the card in its slot on the current player's plate, replacing
  /// the card in it, if any.
  place,

  /// Discards the card onto the discard pile.
  discard;

  /// The value that [toJson] returns.
  ///
  /// Throws a [FormatException] if there isn't one.
  factory DrawnCardPlay.fromJson(Object? json) =>
      values.asNameMap()[json] ??
      (throw FormatException('Unknown DrawnCardPlay', json));

  /// This value as JSON, which is its name.
  String toJson() => name;
}
