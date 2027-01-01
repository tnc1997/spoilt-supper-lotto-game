/// The JSON messages that the app and server exchange to play an online game.
///
/// The server is authoritative: the app sends the player's actions as
/// [ClientMessage]s, the server alone runs the rules, and it answers with
/// [ServerMessage]s carrying everything the players may see. The app displays
/// that, and uses the rules only to work out which moves to offer.
///
/// Each message is sent as a text message holding a JSON object, whose `type`
/// says which message it is. Keys, types and enum values are in camelCase, and
/// cards are told apart by their `Card.id`. The two ends agree on this
/// protocol by using the WebSocket [subprotocol].
///
/// ## Compatibility
///
/// Additions mustn't need a new [subprotocol] name, since a newer app may
/// connect to an older server, and an older app to a newer server.
///
/// **Rules.** The app works out the allowed moves from the game it's sent,
/// with its own copy of `game_engine`, so a change to the rules needs a new
/// [subprotocol] name. The server still checks every move.
///
/// **Fields.** Decoding ignores any field it doesn't recognise. Any nullable
/// field may be omitted, which means `null`. A field added after the first
/// release must be optional, with a default for when it's missing, because an
/// older sender won't include it.
///
/// **Values.** An unrecognised [RejectionCode] is read as `null`. Any other new
/// value in an existing field, such as another `DrawnCardPlay`, fails to decode,
/// so needs a new [subprotocol] name.
///
/// **Message types.** An unrecognised `type` decodes to
/// [UnknownClientMessage] or [UnknownServerMessage], rather than failing like
/// an invalid message. The app ignores an [UnknownServerMessage], so a new
/// server message must only carry something that an older app can safely
/// miss. The server answers an [UnknownClientMessage] with
/// [RejectionCode.invalidMessage], leaving the connection and game as they
/// were, so a new app message is only compatible if the app can carry on after
/// that reply. A new message that either side depends on to continue the game
/// is an incompatible change.
library;

export 'src/client_message.dart';
export 'src/rejection_code.dart';
export 'src/server_message.dart';
export 'src/subprotocol.dart';
