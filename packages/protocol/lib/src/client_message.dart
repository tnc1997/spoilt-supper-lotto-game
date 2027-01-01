/// A message from the app to the server.
///
/// It doesn't say who the player is, since the server knows that from the
/// connection.
sealed class ClientMessage {
  const ClientMessage();

  /// Reads the object that [toJson] returns.
  ///
  /// Returns an [UnknownClientMessage] if its type isn't recognised.
  ///
  /// Throws a [FormatException] if [json] isn't a valid message.
  ///
  /// Check that what the app sent is a JSON object before passing it on,
  /// as `jsonDecode` returns `dynamic`, so anything else would compile and
  /// then throw a [TypeError].
  factory ClientMessage.fromJson(Map<String, Object?> json) {
    final type = json['type'];

    if (type is String) {
      return switch (type) {
        'createRoom' => CreateRoom.fromJson(json),
        'joinRoom' => JoinRoom.fromJson(json),
        'startGame' => const StartGame(),
        'drawFromDrawPile' => const DrawFromDrawPile(),
        'drawFromDiscardPile' => const DrawFromDiscardPile(),
        'placeDrawnCard' => const PlaceDrawnCard(),
        'discardDrawnCard' => const DiscardDrawnCard(),
        _ => UnknownClientMessage(type),
      };
    }

    throw FormatException('Could not deserialize ClientMessage', json);
  }

  /// Which message this is.
  String get type;

  /// This message as a JSON object.
  Map<String, Object?> toJson() => {'type': type};
}

/// Asks the server to create a room and put the sender in it.
final class CreateRoom extends ClientMessage {
  /// The sender's name, which the server trims. If it's `null` or empty, the
  /// server names the player after their seat, e.g. `Player 1`.
  final String? name;

  /// The server's password for creating rooms.
  final String password;

  const CreateRoom({required this.name, required this.password});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CreateRoom.fromJson(Map<String, Object?> json) {
    final name = json['name'];
    final password = json['password'];

    if (name is String? && password is String) {
      return CreateRoom(name: name, password: password);
    }

    throw FormatException('Could not deserialize CreateRoom', json);
  }

  @override
  String get type => 'createRoom';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'name': name,
        'password': password,
      };
}

/// Asks the server to put the sender in an existing room.
final class JoinRoom extends ClientMessage {
  /// The room's code, which the server matches ignoring case.
  final String code;

  /// The sender's name, which the server treats as it does [CreateRoom.name].
  final String? name;

  const JoinRoom({required this.code, required this.name});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory JoinRoom.fromJson(Map<String, Object?> json) {
    final code = json['code'];
    final name = json['name'];

    if (code is String && name is String?) {
      return JoinRoom(code: code, name: name);
    }

    throw FormatException('Could not deserialize JoinRoom', json);
  }

  @override
  String get type => 'joinRoom';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'code': code,
        'name': name,
      };
}

/// Asks the server to start the game.
final class StartGame extends ClientMessage {
  const StartGame();

  @override
  String get type => 'startGame';
}

/// Draws the top card of the draw pile.
final class DrawFromDrawPile extends ClientMessage {
  const DrawFromDrawPile();

  @override
  String get type => 'drawFromDrawPile';
}

/// Draws the top card of the discard pile.
final class DrawFromDiscardPile extends ClientMessage {
  const DrawFromDiscardPile();

  @override
  String get type => 'drawFromDiscardPile';
}

/// Places the drawn card on the player's plate.
final class PlaceDrawnCard extends ClientMessage {
  const PlaceDrawnCard();

  @override
  String get type => 'placeDrawnCard';
}

/// Discards the drawn card.
final class DiscardDrawnCard extends ClientMessage {
  const DiscardDrawnCard();

  @override
  String get type => 'discardDrawnCard';
}

/// A message of a type this version doesn't recognise, e.g. from a newer app.
///
/// The server answers it with `RejectionCode.invalidMessage`.
final class UnknownClientMessage extends ClientMessage {
  @override
  final String type;

  const UnknownClientMessage(this.type);
}
