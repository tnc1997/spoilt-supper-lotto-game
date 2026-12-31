import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group(
    'DrawnCardPlay',
    () {
      test(
        'survives converting to and from JSON',
        () {
          for (final value in DrawnCardPlay.values) {
            expect(DrawnCardPlay.fromJson(value.toJson()), value);
          }
        },
      );

      test(
        'cannot be read from an unknown name',
        () {
          expect(() => DrawnCardPlay.fromJson('nope'), throwsFormatException);
        },
      );
    },
  );
}
