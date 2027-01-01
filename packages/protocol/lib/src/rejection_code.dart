/// Why the server rejected a message.
enum RejectionCode {
  /// A player acted during someone else's turn.
  notYourTurn,

  /// The room, the rules or the game's status don't allow the action.
  actionNotAllowed,

  /// The server couldn't decode the message, or doesn't recognise its type.
  invalidMessage;

  /// The code that [toJson] returns, or `null` if this version doesn't
  /// recognise it, e.g. a code from a newer server.
  static RejectionCode? fromJson(String? json) => values.asNameMap()[json];

  /// This code as JSON, which is its name.
  String toJson() => name;
}
