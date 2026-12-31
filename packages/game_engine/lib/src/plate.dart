import 'card.dart';
import 'card_type.dart';
import 'category.dart';

/// A player's place-setting board, with one slot per [Category].
///
/// A plate can't be changed once it's built. When a card is placed, the
/// game gives the player a new plate, so a plate that's held on to keeps
/// showing the cards it was built with.
class Plate {
  final Map<Category, Card> _slots;

  /// Creates a plate with each of [cards] in the slot for its category, and
  /// every other slot empty.
  ///
  /// Throws an [ArgumentError] if two of [cards] share a category, since a
  /// slot holds one card.
  Plate([Iterable<Card> cards = const []]) : _slots = _slotsOf(cards);

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory Plate.fromJson(Map<String, Object?> json) {
    if (json case {'cards': final List<Object?> cards}) {
      try {
        return Plate([
          for (final card in cards)
            if (card case final Map<String, Object?> map)
              Card.fromJson(map)
            else
              throw FormatException('Could not deserialize Card, json=$card'),
        ]);
      } on ArgumentError catch (error) {
        throw FormatException('Could not deserialize Plate: $error');
      }
    }

    throw FormatException('Could not deserialize Plate, json=$json');
  }

  /// The cards on this plate, in no particular order.
  Iterable<Card> get cards => _slots.values;

  /// The card occupying [category]'s slot, or `null` if it's empty.
  Card? operator [](Category category) => _slots[category];

  /// Whether [category]'s slot has a [CardType.standard] card, so that it
  /// counts towards a full plate. A [CardType.spoilt] card doesn't.
  bool isFilled(Category category) =>
      _slots[category]?.type == CardType.standard;

  /// Whether every slot is filled, i.e. the meal is complete.
  bool get isFull => Category.values.every(isFilled);

  /// This plate as a JSON object.
  Map<String, Object?> toJson() => {
        'cards': [for (final card in cards) card.toJson()],
      };

  /// Whether [other] is a plate with the same card in every slot.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Plate &&
          Category.values
              .every((category) => this[category] == other[category]);

  @override
  int get hashCode => Object.hashAll(Category.values.map((c) => this[c]));

  /// Returns [cards] keyed by category.
  ///
  /// Throws an [ArgumentError] if two of the cards share a category.
  static Map<Category, Card> _slotsOf(Iterable<Card> cards) {
    final slots = <Category, Card>{};

    for (final card in cards) {
      if (slots.containsKey(card.category)) {
        throw ArgumentError.value(
          card.name,
          'cards',
          'Must not have two ${card.category.name} cards',
        );
      }

      slots[card.category] = card;
    }

    return Map.unmodifiable(slots);
  }
}
