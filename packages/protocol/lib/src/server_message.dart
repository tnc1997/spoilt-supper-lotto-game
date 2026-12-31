import 'dart:convert';

import 'package:game_engine/game_engine.dart';

import 'error_code.dart';
import 'game_state.dart';

/// A message from the server to the app.
sealed class ServerMessage {
  const ServerMessage();

  /// Decodes a message that [encode] returns.
  ///
  /// Returns an [UnknownServerMessage] if its type isn't recognised.
  ///
  /// Throws a [FormatException] if [source] isn't a valid message.
  factory ServerMessage.decode(String source) {
    final json = jsonDecode(source);

    if (json
        case final Map<String, Object?> map && {'type': final String type}) {
      return switch (type) {
        'gameStarted' => GameStarted.fromJson(map),
        'cardDrawn' => CardDrawn.fromJson(map),
        'cardPlayed' => CardPlayed.fromJson(map),
        'error' => ErrorMessage.fromJson(map),
        _ => UnknownServerMessage(type),
      };
    }

    throw FormatException('Could not deserialize ServerMessage, json=$json');
  }

  /// Which message this is.
  String get type;

  /// This message as a JSON object.
  Map<String, Object?> toJson() => {'type': type};

  /// This message as JSON.
  String encode() => jsonEncode(toJson());
}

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
  factory GameStarted.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'state': final Map<String, Object?> state,
          'playerIndex': final int playerIndex,
        }) {
      return GameStarted(
        state: GameState.fromJson(state),
        playerIndex: playerIndex,
      );
    }

    throw FormatException('Could not deserialize GameStarted, json=$json');
  }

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
  factory CardDrawn.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'state': final Map<String, Object?> state,
        }) {
      return CardDrawn(state: GameState.fromJson(state));
    }

    throw FormatException('Could not deserialize CardDrawn, json=$json');
  }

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
  factory CardPlayed.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'state': final Map<String, Object?> state,
          'playerIndex': final int playerIndex,
          'card': final String card,
          'play': final String play,
        }) {
      return CardPlayed(
        state: GameState.fromJson(state),
        playerIndex: playerIndex,
        card: Card.fromJson(card),
        play: DrawnCardPlay.fromJson(play),
      );
    }

    throw FormatException('Could not deserialize CardPlayed, json=$json');
  }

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
  factory ErrorMessage.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'code': final String? code,
          'message': final String message,
        }) {
      return ErrorMessage(
        code: ErrorCode.fromJson(code),
        message: message,
      );
    }

    throw FormatException('Could not deserialize ErrorMessage, json=$json');
  }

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
