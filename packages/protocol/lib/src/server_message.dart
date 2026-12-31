import 'dart:convert';

import 'package:game_engine/game_engine.dart';

import 'error_code.dart';
import 'game_state.dart';
import 'json.dart';

/// A message from the server to the app.
sealed class ServerMessage {
  const ServerMessage();

  /// Decodes a message that [encode] returns.
  ///
  /// Returns an [UnknownServerMessage] if its type isn't recognised.
  ///
  /// Throws a [FormatException] if [source] isn't a valid message.
  factory ServerMessage.decode(String source) {
    final json = decodeObject(source);
    final type = read<String>(json, 'type');

    return switch (type) {
      'gameStarted' => GameStarted.fromJson(json),
      'cardDrawn' => CardDrawn.fromJson(json),
      'cardPlayed' => CardPlayed.fromJson(json),
      'error' => ErrorMessage.fromJson(json),
      _ => UnknownServerMessage(type),
    };
  }

  /// Which message this is.
  String get type;

  /// This message as a JSON object.
  Map<String, Object?> toJson() => {'type': type};

  /// This message as JSON.
  String encode() => jsonEncode(toJson());
}

/// The [GameState] of the message [json].
GameState _readState(Map<String, Object?> json) =>
    GameState.fromJson(read<Map<String, Object?>>(json, 'state'));

/// The game has started.
final class GameStarted extends ServerMessage {
  /// The game as it starts.
  final GameState state;

  /// The index into [GameState.players] of the player receiving this message.
  final int playerIndex;

  const GameStarted({required this.state, required this.playerIndex});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory GameStarted.fromJson(Map<String, Object?> json) => GameStarted(
        state: _readState(json),
        playerIndex: read<int>(json, 'playerIndex'),
      );

  @override
  String get type => 'gameStarted';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'state': state.toJson(),
        'playerIndex': playerIndex,
      };
}

/// The current player has drawn a card.
final class CardDrawn extends ServerMessage {
  /// The game with the card drawn.
  final GameState state;

  const CardDrawn({required this.state});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CardDrawn.fromJson(Map<String, Object?> json) =>
      CardDrawn(state: _readState(json));

  @override
  String get type => 'cardDrawn';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'state': state.toJson(),
      };
}

/// A player has placed or discarded their drawn card. If this won the game,
/// [state] has a [GameState.winnerIndex].
final class CardPlayed extends ServerMessage {
  /// The game after the play.
  final GameState state;

  /// The index into [GameState.players] of the player who played the card.
  final int playerIndex;

  /// The card that was played.
  final Card card;

  /// Whether it was placed or discarded.
  final DrawnCardPlay play;

  const CardPlayed({
    required this.state,
    required this.playerIndex,
    required this.card,
    required this.play,
  });

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CardPlayed.fromJson(Map<String, Object?> json) => CardPlayed(
        state: _readState(json),
        playerIndex: read<int>(json, 'playerIndex'),
        card: Card.fromJson(json['card']),
        play: DrawnCardPlay.fromJson(json['play']),
      );

  @override
  String get type => 'cardPlayed';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'state': state.toJson(),
        'playerIndex': playerIndex,
        'card': card.toJson(),
        'play': play.toJson(),
      };
}

/// The server rejected a message.
final class ErrorMessage extends ServerMessage {
  /// Why it was rejected, or `null` if this version doesn't recognise the
  /// code that was sent.
  final ErrorCode? code;

  /// Details for logs and debugging.
  final String message;

  const ErrorMessage({required this.code, required this.message});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory ErrorMessage.fromJson(Map<String, Object?> json) => ErrorMessage(
        code: ErrorCode.fromJson(read<String?>(json, 'code')),
        message: read<String>(json, 'message'),
      );

  @override
  String get type => 'error';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'code': code?.toJson(),
        'message': message,
      };
}

/// A message of a type this version doesn't recognise, e.g. from a newer
/// server.
///
/// The app ignores it.
final class UnknownServerMessage extends ServerMessage {
  @override
  final String type;

  const UnknownServerMessage(this.type);
}
