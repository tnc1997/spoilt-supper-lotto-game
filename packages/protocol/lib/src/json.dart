import 'dart:convert';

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
