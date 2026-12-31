import 'dart:convert';

import 'package:game_engine/game_engine.dart';

import 'card_play.dart';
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

    GameState state() =>
        GameState.fromJson(read<Map<String, Object?>>(json, 'state'));

    return switch (type) {
      'gameStarted' => GameStarted(
          state: state(),
          playerIndex: read<int>(json, 'playerIndex'),
        ),
      'cardDrawn' => CardDrawn(state: state()),
      'cardPlayed' => CardPlayed(
          state: state(),
          playerIndex: read<int>(json, 'playerIndex'),
          card: readCard(json['card']),
          play: readEnum(CardPlay.values, json['play']),
        ),
      'error' => ErrorMessage(
          // A newer server may send a code that this version doesn't have.
          code: ErrorCode.values.asNameMap()[read<String?>(json, 'code')],
          message: read<String>(json, 'message'),
        ),
      _ => UnknownServerMessage(type),
    };
  }

  /// Which message this is.
  String get type;

  /// The fields of this message besides its [type].
  Map<String, Object?> get _fields;

  /// This message as JSON.
  String encode() => jsonEncode({'type': type, ..._fields});
}

/// The game has started.
final class GameStarted extends ServerMessage {
  /// The game as it starts.
  final GameState state;

  /// The index into [GameState.players] of the player receiving this message.
  final int playerIndex;

  const GameStarted({required this.state, required this.playerIndex});

  @override
  String get type => 'gameStarted';

  @override
  Map<String, Object?> get _fields =>
      {'state': state.toJson(), 'playerIndex': playerIndex};
}

/// The current player has drawn a card.
final class CardDrawn extends ServerMessage {
  /// The game with the card drawn.
  final GameState state;

  const CardDrawn({required this.state});

  @override
  String get type => 'cardDrawn';

  @override
  Map<String, Object?> get _fields => {'state': state.toJson()};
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
  final CardPlay play;

  const CardPlayed({
    required this.state,
    required this.playerIndex,
    required this.card,
    required this.play,
  });

  @override
  String get type => 'cardPlayed';

  @override
  Map<String, Object?> get _fields => {
        'state': state.toJson(),
        'playerIndex': playerIndex,
        'card': card.id,
        'play': play.name,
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

  @override
  String get type => 'error';

  @override
  Map<String, Object?> get _fields => {'code': code?.name, 'message': message};
}

/// A message of a type this version doesn't recognise, e.g. from a newer
/// server.
///
/// The app ignores it.
final class UnknownServerMessage extends ServerMessage {
  @override
  final String type;

  const UnknownServerMessage(this.type);

  @override
  Map<String, Object?> get _fields => const {};
}
