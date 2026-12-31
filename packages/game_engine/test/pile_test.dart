import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group(
    'Pile',
    () {
      test(
        'survives converting to and from JSON',
        () {
          for (final value in Pile.values) {
            expect(Pile.fromJson(value.toJson()), value);
          }
        },
      );

      test(
        'cannot be read from an unknown name',
        () {
          expect(() => Pile.fromJson('nope'), throwsFormatException);
        },
      );
    },
  );
}
