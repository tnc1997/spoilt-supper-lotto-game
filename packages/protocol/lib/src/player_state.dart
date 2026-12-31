import 'package:game_engine/game_engine.dart';

/// A player and their plate, as part of a `GameState`.
class PlayerState {
  /// The player's name.
  final String name;

  /// The cards on the player's plate, at most one per category.
  final List<Card> plate;

  const PlayerState({required this.name, required this.plate});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory PlayerState.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'name': final String name,
          'plate': final List<Object?> plate,
        }) {
      return PlayerState(
        name: name,
        plate: [for (final id in plate) Card.fromJson(id)],
      );
    }

    throw FormatException('Could not deserialize PlayerState, json=$json');
  }

  /// This player as a JSON object.
  Map<String, Object?> toJson() => {
        'name': name,
        'plate': [for (final card in plate) card.toJson()],
      };
}
