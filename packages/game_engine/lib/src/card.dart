import 'card_type.dart';
import 'category.dart';

/// A single card from the draw or discard pile.
class Card {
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

  /// Reads the object that [toJson] returns. The card needn't be one in the
  /// deck.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory Card.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final type = json['type'];
    final category = json['category'];
    final name = json['name'];

    if (id is String &&
        type is String &&
        category is String &&
        name is String) {
      return Card(
        id: id,
        type: CardType.fromJson(type),
        category: Category.fromJson(category),
        name: name,
      );
    }

    throw FormatException('Could not deserialize Card', json);
  }

  /// This card as a JSON object.
  Map<String, Object?> toJson() => {
        'id': id,
        'type': type.toJson(),
        'category': category.toJson(),
        'name': name,
      };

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
