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
    const source =
        '{"type":"createRoom","playerName":"Alice","password":"secret"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(
      message,
      isA<CreateRoom>()
          .having((m) => m.playerName, 'playerName', 'Alice')
          .having((m) => m.password, 'password', 'secret'),
    );
    expect(jsonEncode(message), source);
  });

  test('createRoom keeps a null playerName', () {
    const source =
        '{"type":"createRoom","playerName":null,"password":"secret"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(message,
        isA<CreateRoom>().having((m) => m.playerName, 'playerName', isNull));
    expect(jsonEncode(message), source);
  });

  test('createRoom reads an omitted playerName as null', () {
    expect(
      ClientMessage.fromJson(
          jsonDecode('{"type":"createRoom","password":"secret"}')),
      isA<CreateRoom>().having((m) => m.playerName, 'playerName', isNull),
    );
  });

  test('joinRoom survives encoding and decoding', () {
    const source = '{"type":"joinRoom","roomCode":"ABCD","playerName":"Bob"}';

    final message = ClientMessage.fromJson(jsonDecode(source));

    expect(
      message,
      isA<JoinRoom>()
          .having((m) => m.roomCode, 'roomCode', 'ABCD')
          .having((m) => m.playerName, 'playerName', 'Bob'),
    );
    expect(jsonEncode(message), source);
  });

  test('joinRoom reads an omitted playerName as null', () {
    expect(
      ClientMessage.fromJson(
          jsonDecode('{"type":"joinRoom","roomCode":"ABCD"}')),
      isA<JoinRoom>().having((m) => m.playerName, 'playerName', isNull),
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
    '{"type":"createRoom","playerName":1,"password":"secret"}',
    '{"type":"createRoom","playerName":"Alice"}',
    '{"type":"joinRoom","playerName":"Bob"}',
    '{"type":"joinRoom","roomCode":"ABCD","playerName":1}',
  ]) {
    test('throws a FormatException for $source', () {
      expect(() => ClientMessage.fromJson(jsonDecode(source)),
          throwsFormatException);
    });
  }
}
