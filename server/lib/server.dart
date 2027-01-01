import 'dart:io';

import 'package:protocol/protocol.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

/// Starts an HTTP server that upgrades requests to WebSocket connections.
///
/// A request that doesn't ask for the protocol's [subprotocol], or that isn't a
/// WebSocket upgrade, gets a `404 Not Found` response. Messages received on a
/// connection are ignored.
Future<HttpServer> startServer(Object address, int port) {
  final upgrade = webSocketHandler((webSocket, _) {
    webSocket.stream.listen((_) {});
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
