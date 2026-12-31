import 'dart:convert';

import 'package:game_engine/game_engine.dart';

/// Every card in the deck, keyed by [Card.id].
final _cards = {for (final card in buildDeck()) card.id: card};

/// Decodes [source], which must hold a JSON object.
///
/// Throws a [FormatException] if it doesn't.
Map<String, Object?> decodeObject(String source) {
  final json = jsonDecode(source);

  if (json is Map<String, Object?>) {
    return json;
  }

  throw FormatException('Must be a JSON object', source);
}

/// The value of [key] in [json]. A missing value is read as `null`, so is
/// only allowed if [T] is nullable.
///
/// Throws a [FormatException] if the value isn't a [T].
T read<T>(Map<String, Object?> json, String key) {
  final value = json[key];

  if (value is T) {
    return value;
  }

  throw FormatException('"$key" must be of type $T', value);
}

/// The card in the deck with the ID [id].
///
/// Throws a [FormatException] if there isn't one.
Card readCard(Object? id) =>
    _cards[id] ?? (throw FormatException('Unknown card ID', id));

/// The one of [values] named [name].
///
/// Throws a [FormatException] if there isn't one.
T readEnum<T extends Enum>(List<T> values, Object? name) =>
    values.asNameMap()[name] ?? (throw FormatException('Unknown $T', name));
