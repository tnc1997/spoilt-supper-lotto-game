import 'dart:convert';

import 'json.dart';

/// A message from the app to the server.
///
/// It doesn't say who the player is, since the server knows that from the
/// connection.
sealed class ClientMessage {
  const ClientMessage();

  /// Decodes a message that [encode] returns.
  ///
  /// Returns an [UnknownClientMessage] if its type isn't recognised.
  ///
  /// Throws a [FormatException] if [source] isn't a valid message.
  factory ClientMessage.decode(String source) {
    final type = read<String>(decodeObject(source), 'type');

    return switch (type) {
      'startGame' => const StartGame(),
      'drawFromDrawPile' => const DrawFromDrawPile(),
      'drawFromDiscardPile' => const DrawFromDiscardPile(),
      'placeDrawnCard' => const PlaceDrawnCard(),
      'discardDrawnCard' => const DiscardDrawnCard(),
      _ => UnknownClientMessage(type),
    };
  }

  /// Which message this is.
  String get type;

  /// This message as JSON.
  String encode() => jsonEncode({'type': type});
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
/// The server answers it with `ErrorCode.invalidMessage`.
final class UnknownClientMessage extends ClientMessage {
  @override
  final String type;

  const UnknownClientMessage(this.type);
}
