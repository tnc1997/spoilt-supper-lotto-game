import 'dart:io';

import 'package:shelf/shelf_io.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';

/// Starts an HTTP server that upgrades requests to WebSocket connections.
///
/// A request that isn't a WebSocket upgrade gets a `404 Not Found` response.
/// Messages received on a connection are ignored.
Future<HttpServer> startServer(Object address, int port) {
  final handler = webSocketHandler((webSocket, _) {
    webSocket.stream.listen((_) {});
  });

  return serve(handler, address, port);
}
