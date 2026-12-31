import 'card_type.dart';
import 'category.dart';
import 'deck.dart';

/// A single card from the draw or discard pile.
class Card {
  /// Every card in the deck, keyed by [id].
  static final _deck = {for (final card in buildDeck()) card.id: card};

  /// Uniquely identifies this card among all cards in play.
  final String id;

  /// Whether this is a food card or a Spoilt card.
  final CardType type;

  /// The type of food (or drink) this card belongs to.
  ///
  /// Applies to both [CardType.standard] and [CardType.spoilt] cards.
  final Category category;

  /// The maintainer's original description of the card's imagery, e.g.
  /// `Fish Fingers` or `Mouldy Potato`.
  final String name;

  const Card({
    required this.id,
    required this.type,
    required this.category,
    required this.name,
  });

  /// The card in the deck with the ID that [toJson] returns.
  ///
  /// Throws a [FormatException] if there isn't one.
  factory Card.fromJson(Object? json) =>
      _deck[json] ?? (throw FormatException('Unknown card ID', json));

  /// This card as JSON, which is its [id].
  String toJson() => id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Card &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          type == other.type &&
          category == other.category &&
          name == other.name;

  @override
  int get hashCode => Object.hash(id, type, category, name);

  @override
  String toString() =>
      'Card(id: $id, type: $type, category: $category, name: $name)';
}
