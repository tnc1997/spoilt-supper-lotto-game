import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:protocol/protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// The most players a room can have.
const _maxPlayers = 4;

/// The most characters a player's name can have.
const _maxPlayerNameLength = 20;

/// The letters that room codes are made of.
const _roomCodeLetters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

/// The number of letters in a room code.
const _roomCodeLength = 4;

/// Starts an HTTP server that upgrades requests to WebSocket connections.
///
/// A request that doesn't ask for the protocol's [subprotocol], or that isn't a
/// WebSocket upgrade, gets a `404 Not Found` response.
///
/// A [CreateRoom] with the [password] creates a room and puts the connection in
/// it, and a [JoinRoom] puts it in an existing one whose first game hasn't
/// started. A [StartGame] starts the room's game. Moves are made in that game
/// on the sender's turn, and everyone in the room is sent the result. A message
/// that can't be decoded, or has an unrecognised type, is rejected.
Future<HttpServer> startServer(
  Object address,
  int port, {
  required String password,
}) {
  // The rooms, by room code.
  final rooms = <String, _Room>{};
  final random = Random.secure();

  final upgrade = webSocketHandler((webSocket, _) {
    // The room that the sender is in.
    _Room? joinedRoom;

    void reject(RejectionCode code, String detail) {
      _send(webSocket, MessageRejected(code: code, detail: detail));
    }

    // Seats the sender in the room and tells everyone in it.
    void joinRoom(String roomCode, _Room room, String playerName) {
      room.players.add(Player(
          name: playerName.isEmpty
              ? 'Player ${room.players.length + 1}'
              : playerName));
      room.webSockets.add(webSocket);
      joinedRoom = room;

      for (final (playerIndex, webSocket) in room.webSockets.indexed) {
        _send(
            webSocket,
            PlayerJoined(
                roomCode: roomCode,
                players: room.players,
                playerIndex: playerIndex));
      }
    }

    // Rejects the name if it's too long, returning whether it did.
    bool rejectLongPlayerName(String playerName) {
      if (playerName.runes.length <= _maxPlayerNameLength) {
        return false;
      }

      reject(RejectionCode.invalidMessage,
          'The player name is over $_maxPlayerNameLength characters.');
      return true;
    }

    webSocket.stream.listen((data) {
      final ClientMessage message;
      try {
        final json = data is String ? jsonDecode(data) : null;
        if (json is! Map<String, Object?>) {
          throw const FormatException();
        }

        message = ClientMessage.fromJson(json);
      } on FormatException {
        reject(RejectionCode.invalidMessage, "Couldn't decode the message.");
        return;
      }

      switch (message) {
        case CreateRoom():
          final playerName = message.playerName?.trim() ?? '';
          if (joinedRoom != null) {
            reject(RejectionCode.actionNotAllowed, 'Already in a room.');
          } else if (message.password != password) {
            reject(RejectionCode.incorrectPassword, 'Incorrect password.');
          } else if (rooms.length >=
              pow(_roomCodeLetters.length, _roomCodeLength)) {
            // Rooms are never removed, and finding an unused code would loop
            // forever once they were all taken.
            reject(RejectionCode.actionNotAllowed, 'The server is full.');
          } else if (!rejectLongPlayerName(playerName)) {
            String roomCode;
            do {
              roomCode = [
                for (var i = 0; i < _roomCodeLength; i++)
                  _roomCodeLetters[random.nextInt(_roomCodeLetters.length)],
              ].join();
            } while (rooms.containsKey(roomCode));

            joinRoom(roomCode, rooms[roomCode] = _Room(), playerName);
          }
        case JoinRoom():
          final playerName = message.playerName?.trim() ?? '';
          final roomCode = message.roomCode.toUpperCase();
          final room = rooms[roomCode];
          if (joinedRoom != null) {
            reject(RejectionCode.actionNotAllowed, 'Already in a room.');
          } else if (room == null) {
            reject(RejectionCode.roomNotFound, 'No room has that code.');
          } else if (room.game != null) {
            reject(RejectionCode.actionNotAllowed,
                'The game has already started.');
          } else if (room.players.length >= _maxPlayers) {
            reject(RejectionCode.roomFull, 'The room is full.');
          } else if (!rejectLongPlayerName(playerName)) {
            joinRoom(roomCode, room, playerName);
          }
        case StartGame():
          final room = joinedRoom;
          if (room == null) {
            reject(RejectionCode.actionNotAllowed, 'Not in a room.');
          } else if (room.players.length < GameController.minPlayers) {
            reject(RejectionCode.actionNotAllowed, 'Not enough players.');
          } else if (room.game?.isGameOver == false) {
            reject(RejectionCode.actionNotAllowed,
                'The game has already started.');
          } else {
            final game = room.game = GameController.start(room.players);

            for (final (playerIndex, webSocket) in room.webSockets.indexed) {
              _send(
                  webSocket, GameStarted(game: game, playerIndex: playerIndex));
            }
          }
        case DrawFromDrawPile() ||
              DrawFromDiscardPile() ||
              PlaceDrawnCard() ||
              DiscardDrawnCard():
          final room = joinedRoom;
          final game = room?.game;
          if (room == null || game == null || game.isGameOver) {
            reject(RejectionCode.actionNotAllowed, 'No game is being played.');
          } else if (room.webSockets.indexOf(webSocket) !=
              game.currentPlayerIndex) {
            reject(RejectionCode.notYourTurn, "It's not your turn.");
          } else {
            final result = _makeMove(game, message);
            if (result is MessageRejected) {
              _send(webSocket, result);
            } else {
              for (final webSocket in room.webSockets) {
                _send(webSocket, result);
              }
            }
          }
        case UnknownClientMessage():
          reject(RejectionCode.invalidMessage, 'Unrecognised message type.');
      }
    });
  }, protocols: [subprotocol]);

  // webSocketHandler upgrades a request even if no subprotocol matches, so
  // refuse it before it gets that far.
  return serve(
    (request) {
      final header = request.headers['Sec-WebSocket-Protocol'];
      if (header != null) {
        final protocols = header.split(',').map((protocol) => protocol.trim());
        if (protocols.contains(subprotocol)) {
          return upgrade(request);
        }
      }

      return Response.notFound(null);
    },
    address,
    port,
  );
}

/// Makes the move that [message] asks for in [game], and returns what to send
/// the room. If [message] isn't a move that [game] allows, returns a
/// [MessageRejected] for the sender instead.
ServerMessage _makeMove(GameController game, ClientMessage message) {
  switch (message) {
    case DrawFromDrawPile() when game.canDrawFromDrawPile:
      game.drawFromDrawPile();
      return CardDrawn(game: game);
    case DrawFromDiscardPile() when game.canDrawFromDiscardPile:
      game.drawFromDiscardPile();
      return CardDrawn(game: game);
    case PlaceDrawnCard() when game.canPlaceDrawnCard:
      final card = game.drawnCard!;
      game.placeDrawnCard();
      return CardPlayed(game: game, card: card, play: DrawnCardPlay.place);
    case DiscardDrawnCard() when game.canDiscardDrawnCard:
      final card = game.drawnCard!;
      game.discardDrawnCard();
      return CardPlayed(game: game, card: card, play: DrawnCardPlay.discard);
    default:
      return const MessageRejected(
          code: RejectionCode.actionNotAllowed,
          detail: "The rules don't allow that.");
  }
}

void _send(WebSocketChannel webSocket, ServerMessage message) {
  webSocket.sink.add(jsonEncode(message));
}

class _Room {
  /// The players in the room, in seat order.
  final players = <Player>[];

  /// Each player's WebSocket, in the same order as [players].
  final webSockets = <WebSocketChannel>[];

  /// The room's game, which may have been won, or `null` if none has been
  /// started.
  GameController? game;
}
