import 'package:game_engine/game_engine.dart';

import 'json.dart';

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
  factory PlayerState.fromJson(Map<String, Object?> json) => PlayerState(
        name: read<String>(json, 'name'),
        plate: [for (final id in read<List>(json, 'plate')) Card.fromJson(id)],
      );

  /// This player as a JSON object.
  Map<String, Object?> toJson() => {
        'name': name,
        'plate': [for (final card in plate) card.toJson()],
      };
}
