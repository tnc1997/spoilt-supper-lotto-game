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
  final String? playerName;

  /// The server's password for creating rooms.
  final String password;

  const CreateRoom({required this.playerName, required this.password});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CreateRoom.fromJson(Map<String, Object?> json) {
    final playerName = json['playerName'];
    final password = json['password'];

    if (playerName is String? && password is String) {
      return CreateRoom(playerName: playerName, password: password);
    }

    throw FormatException('Could not deserialize CreateRoom', json);
  }

  @override
  String get type => 'createRoom';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'playerName': playerName,
        'password': password,
      };
}

/// Asks the server to put the sender in an existing room.
///
/// The server refuses once the room's first game has started.
final class JoinRoom extends ClientMessage {
  /// The room's code, which the server matches ignoring case.
  final String roomCode;

  /// The sender's name, which the server treats as it does
  /// [CreateRoom.playerName].
  final String? playerName;

  const JoinRoom({required this.roomCode, required this.playerName});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory JoinRoom.fromJson(Map<String, Object?> json) {
    final roomCode = json['roomCode'];
    final playerName = json['playerName'];

    if (roomCode is String && playerName is String?) {
      return JoinRoom(roomCode: roomCode, playerName: playerName);
    }

    throw FormatException('Could not deserialize JoinRoom', json);
  }

  @override
  String get type => 'joinRoom';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'roomCode': roomCode,
        'playerName': playerName,
      };
}

/// Asks the server to start the game.
///
/// Any player in a room with at least 2 players can send this, either before
/// the first game or once the last one has been won, which starts a rematch
/// with the same players and seats.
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
