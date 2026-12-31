/// Why the server rejected a message.
enum ErrorCode {
  /// A player acted during someone else's turn.
  notYourTurn,

  /// The rules or the game's status don't allow the action.
  moveNotAllowed,

  /// The server couldn't decode the message, or doesn't recognise its type.
  invalidMessage;

  /// The code that [toJson] returns, or `null` if this version doesn't
  /// recognise it, e.g. a code from a newer server.
  static ErrorCode? fromJson(String? json) => values.asNameMap()[json];

  /// This code as JSON, which is its name.
  String toJson() => name;
}
