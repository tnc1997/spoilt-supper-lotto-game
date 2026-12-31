/// One of the two piles a card can be drawn from.
enum Pile {
  /// The face-down pile of cards still to be drawn.
  draw,

  /// The face-up pile of discarded cards.
  discard;

  /// The value that [toJson] returns.
  ///
  /// Throws a [FormatException] if there isn't one.
  factory Pile.fromJson(Object? json) =>
      values.asNameMap()[json] ?? (throw FormatException('Unknown Pile', json));

  /// This value as JSON, which is its name.
  String toJson() => name;
}
