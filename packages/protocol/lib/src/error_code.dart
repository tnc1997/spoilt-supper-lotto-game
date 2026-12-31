/// Why the server rejected a message.
enum ErrorCode {
  /// A player acted during someone else's turn.
  notYourTurn,

  /// The rules or the game's status don't allow the action.
  moveNotAllowed,

  /// The server couldn't decode the message, or doesn't recognise its type.
  invalidMessage,
}
