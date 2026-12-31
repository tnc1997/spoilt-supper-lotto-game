/// Decodes each element of [json] with [fromJson].
///
/// Throws a [FormatException] if an element isn't a JSON object.
List<T> listFromJson<T>(
  List<Object?> json,
  T Function(Map<String, Object?>) fromJson,
) =>
    [
      for (final element in json)
        if (element case final Map<String, Object?> object)
          fromJson(object)
        else
          throw FormatException('Must be a JSON object', element),
    ];
