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
    if (json case {'type': final String type}) {
      return switch (type) {
        'startGame' => const StartGame(),
        'drawFromDrawPile' => const DrawFromDrawPile(),
        'drawFromDiscardPile' => const DrawFromDiscardPile(),
        'placeDrawnCard' => const PlaceDrawnCard(),
        'discardDrawnCard' => const DiscardDrawnCard(),
        _ => UnknownClientMessage(type),
      };
    }

    throw FormatException('Could not deserialize ClientMessage, json=$json');
  }

  /// Which message this is.
  String get type;

  /// This message as a JSON object.
  Map<String, Object?> toJson() => {'type': type};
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
