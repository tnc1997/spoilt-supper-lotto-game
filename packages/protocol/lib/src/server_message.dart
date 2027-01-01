import 'package:game_engine/game_engine.dart';

import 'rejection_code.dart';

/// A message from the server to the app.
///
/// A message holds its [Game] itself, not a copy, so encode it before making
/// another move, or it will show the game as it is by then.
sealed class ServerMessage {
  const ServerMessage();

  /// Reads the object that [toJson] returns.
  ///
  /// Returns an [UnknownServerMessage] if its type isn't recognised.
  ///
  /// Throws a [FormatException] if [json] isn't a valid message.
  ///
  /// Check that what the server sent is a JSON object before passing it on,
  /// as `jsonDecode` returns `dynamic`, so anything else would compile and
  /// then throw a [TypeError].
  factory ServerMessage.fromJson(Map<String, Object?> json) {
    if (json case {'type': final String type}) {
      return switch (type) {
        'playerJoined' => PlayerJoined.fromJson(json),
        'gameStarted' => GameStarted.fromJson(json),
        'cardDrawn' => CardDrawn.fromJson(json),
        'cardPlayed' => CardPlayed.fromJson(json),
        'messageRejected' => MessageRejected.fromJson(json),
        _ => UnknownServerMessage(type),
      };
    }

    throw FormatException('Could not deserialize ServerMessage', json);
  }

  /// Which message this is.
  String get type;

  /// This message as a JSON object.
  Map<String, Object?> toJson() => {'type': type};
}

/// A player has joined the recipient's room, which may be the recipient.
final class PlayerJoined extends ServerMessage {
  /// The code that players join the room with.
  final String roomCode;

  /// The players in the room, in seat order.
  final List<Player> players;

  /// The index into [players] of the player receiving this message.
  final int playerIndex;

  const PlayerJoined({
    required this.roomCode,
    required this.players,
    required this.playerIndex,
  });

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory PlayerJoined.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'roomCode': final String roomCode,
          'players': final List<Object?> players,
          'playerIndex': final int playerIndex,
        }) {
      return PlayerJoined(
        roomCode: roomCode,
        players: listFromJson(players, Player.fromJson),
        playerIndex: playerIndex,
      );
    }

    throw FormatException('Could not deserialize PlayerJoined', json);
  }

  @override
  String get type => 'playerJoined';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'roomCode': roomCode,
        'players': [for (final player in players) player.toJson()],
        'playerIndex': playerIndex,
      };
}

/// The game has started.
final class GameStarted extends ServerMessage {
  /// The game as it starts.
  final Game game;

  /// The index into [Game.players] of the player receiving this message.
  final int playerIndex;

  const GameStarted({required this.game, required this.playerIndex});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory GameStarted.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'game': final Map<String, Object?> game,
          'playerIndex': final int playerIndex,
        }) {
      return GameStarted(
        game: GameController.fromJson(game),
        playerIndex: playerIndex,
      );
    }

    throw FormatException('Could not deserialize GameStarted', json);
  }

  @override
  String get type => 'gameStarted';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'game': game.toJson(),
        'playerIndex': playerIndex,
      };
}

/// The current player has drawn a card.
final class CardDrawn extends ServerMessage {
  /// The game with the card drawn.
  final Game game;

  const CardDrawn({required this.game});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CardDrawn.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'game': final Map<String, Object?> game,
        }) {
      return CardDrawn(game: GameController.fromJson(game));
    }

    throw FormatException('Could not deserialize CardDrawn', json);
  }

  @override
  String get type => 'cardDrawn';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'game': game.toJson(),
      };
}

/// A player, [Game.lastPlayer], has placed or discarded their drawn card. If
/// this won the game, [game] has a [Game.winnerIndex].
final class CardPlayed extends ServerMessage {
  /// The game after the play.
  final Game game;

  /// The card that was played.
  final Card card;

  /// Whether it was placed or discarded.
  final DrawnCardPlay play;

  const CardPlayed({
    required this.game,
    required this.card,
    required this.play,
  });

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory CardPlayed.fromJson(Map<String, Object?> json) {
    if (json
        case {
          'game': final Map<String, Object?> game,
          'card': final Map<String, Object?> card,
          'play': final String play,
        }) {
      return CardPlayed(
        game: GameController.fromJson(game),
        card: Card.fromJson(card),
        play: DrawnCardPlay.fromJson(play),
      );
    }

    throw FormatException('Could not deserialize CardPlayed', json);
  }

  @override
  String get type => 'cardPlayed';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'game': game.toJson(),
        'card': card.toJson(),
        'play': play.toJson(),
      };
}

/// The server rejected a message.
final class MessageRejected extends ServerMessage {
  /// Why it was rejected, or `null` if this version doesn't recognise the
  /// code that was sent.
  final RejectionCode? code;

  /// What was wrong, for a person to read. Use [code] to decide what to do,
  /// and don't parse this.
  final String detail;

  const MessageRejected({required this.code, required this.detail});

  /// Reads the object that [toJson] returns.
  ///
  /// Throws a [FormatException] if [json] isn't valid.
  factory MessageRejected.fromJson(Map<String, Object?> json) {
    // Read outside the pattern, which would need the key to be present.
    final code = json['code'];

    if (json case {'detail': final String detail} when code is String?) {
      return MessageRejected(
        code: RejectionCode.fromJson(code),
        detail: detail,
      );
    }

    throw FormatException('Could not deserialize MessageRejected', json);
  }

  @override
  String get type => 'messageRejected';

  @override
  Map<String, Object?> toJson() => {
        ...super.toJson(),
        'code': code?.toJson(),
        'detail': detail,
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
