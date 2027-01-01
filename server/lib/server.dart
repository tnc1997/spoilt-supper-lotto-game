import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:game_engine/game_engine.dart';
import 'package:protocol/protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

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
/// A [CreateRoom] creates a room and puts the connection in it. A message that
/// can't be decoded, or has an unrecognised type, is rejected. Other messages
/// are ignored.
Future<HttpServer> startServer(Object address, int port) {
  // The rooms, by room code.
  final rooms = <String, _Room>{};
  final random = Random.secure();

  final upgrade = webSocketHandler((webSocket, _) {
    var isInRoom = false;

    void send(ServerMessage message) {
      webSocket.sink.add(jsonEncode(message));
    }

    void reject(RejectionCode code, String detail) {
      send(MessageRejected(code: code, detail: detail));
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
          final name = message.name?.trim() ?? '';
          if (isInRoom) {
            reject(RejectionCode.actionNotAllowed, 'Already in a room.');
          } else if (rooms.length >=
              pow(_roomCodeLetters.length, _roomCodeLength)) {
            // Rooms are never removed, and finding an unused code would loop
            // forever once they were all taken.
            reject(RejectionCode.actionNotAllowed, 'The server is full.');
          } else if (name.runes.length > _maxPlayerNameLength) {
            reject(RejectionCode.invalidMessage,
                'The player name is over $_maxPlayerNameLength characters.');
          } else {
            String roomCode;
            do {
              roomCode = [
                for (var i = 0; i < _roomCodeLength; i++)
                  _roomCodeLetters[random.nextInt(_roomCodeLetters.length)],
              ].join();
            } while (rooms.containsKey(roomCode));

            final players = [Player(name: name.isEmpty ? 'Player 1' : name)];
            rooms[roomCode] = _Room(players);
            isInRoom = true;
            send(PlayerJoined(
                roomCode: roomCode, players: players, playerIndex: 0));
          }
        case UnknownClientMessage():
          reject(RejectionCode.invalidMessage, 'Unrecognised message type.');
        default:
          break;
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

class _Room {
  /// The players in the room, in seat order.
  final List<Player> players;

  _Room(this.players);
}
