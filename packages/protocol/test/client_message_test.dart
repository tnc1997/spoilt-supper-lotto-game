import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

void main() {
  const messages = <String, ClientMessage>{
    'startGame': StartGame(),
    'drawFromDrawPile': DrawFromDrawPile(),
    'drawFromDiscardPile': DrawFromDiscardPile(),
    'placeDrawnCard': PlaceDrawnCard(),
    'discardDrawnCard': DiscardDrawnCard(),
  };

  for (final MapEntry(key: type, value: message) in messages.entries) {
    test('$type survives encoding and decoding', () {
      expect(message.encode(), '{"type":"$type"}');
      expect(
        ClientMessage.decode(message.encode()).runtimeType,
        message.runtimeType,
      );
    });
  }

  test('ignores an unrecognised field', () {
    expect(
      ClientMessage.decode('{"type":"startGame","extra":1}'),
      isA<StartGame>(),
    );
  });

  test('decodes an unrecognised type without throwing', () {
    expect(
      ClientMessage.decode('{"type":"wave"}'),
      isA<UnknownClientMessage>().having((m) => m.type, 'type', 'wave'),
    );
  });

  for (final source in ['nonsense', '[]', '{}', '{"type":1}']) {
    test('throws a FormatException for $source', () {
      expect(() => ClientMessage.decode(source), throwsFormatException);
    });
  }
}
