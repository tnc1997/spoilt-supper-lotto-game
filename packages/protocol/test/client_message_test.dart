import 'dart:convert';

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
      expect(jsonEncode(message), '{"type":"$type"}');
      expect(
        ClientMessage.fromJson(jsonDecode(jsonEncode(message))).runtimeType,
        message.runtimeType,
      );
    });
  }

  test('createRoom survives encoding and decoding', () {
    const source = '{"type":"createRoom","name":"Alice","password":"secret"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(
      message,
      isA<CreateRoom>()
          .having((m) => m.name, 'name', 'Alice')
          .having((m) => m.password, 'password', 'secret'),
    );
    expect(jsonEncode(message), source);
  });

  test('createRoom keeps a null name', () {
    const source = '{"type":"createRoom","name":null,"password":"secret"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(message, isA<CreateRoom>().having((m) => m.name, 'name', isNull));
    expect(jsonEncode(message), source);
  });

  test('createRoom reads an omitted name as null', () {
    expect(
      ClientMessage.fromJson(
          jsonDecode('{"type":"createRoom","password":"secret"}')),
      isA<CreateRoom>().having((m) => m.name, 'name', isNull),
    );
  });

  test('joinRoom survives encoding and decoding', () {
    const source = '{"type":"joinRoom","code":"ABCD","name":"Bob"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(
      message,
      isA<JoinRoom>()
          .having((m) => m.code, 'code', 'ABCD')
          .having((m) => m.name, 'name', 'Bob'),
    );
    expect(jsonEncode(message), source);
  });

  test('joinRoom reads an omitted name as null', () {
    expect(
      ClientMessage.fromJson(jsonDecode('{"type":"joinRoom","code":"ABCD"}')),
      isA<JoinRoom>().having((m) => m.name, 'name', isNull),
    );
  });

  test('ignores an unrecognised field', () {
    expect(
      ClientMessage.fromJson(jsonDecode('{"type":"startGame","extra":1}')),
      isA<StartGame>(),
    );
  });

  test('decodes an unrecognised type without throwing', () {
    expect(
      ClientMessage.fromJson(jsonDecode('{"type":"wave"}')),
      isA<UnknownClientMessage>().having((m) => m.type, 'type', 'wave'),
    );
  });

  test('leaves the password out of a decoding error', () {
    expect(
      () =>
          ClientMessage.fromJson(jsonDecode('{"type":1,"password":"secret"}')),
      throwsA(isA<FormatException>()
          .having((e) => e.toString(), 'toString', isNot(contains('secret')))),
    );
  });

  for (final source in [
    '{}',
    '{"type":1}',
    '{"type":"createRoom","name":1,"password":"secret"}',
    '{"type":"createRoom","name":"Alice"}',
    '{"type":"joinRoom","name":"Bob"}',
    '{"type":"joinRoom","code":"ABCD","name":1}',
  ]) {
    test('throws a FormatException for $source', () {
      expect(() => ClientMessage.fromJson(jsonDecode(source)),
          throwsFormatException);
    });
  }
}
