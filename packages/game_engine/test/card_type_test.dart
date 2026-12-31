import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group(
    'CardType',
    () {
      group(
        'values',
        () {
          test(
            'has one value per card type',
            () {
              expect(
                CardType.values,
                [
                  CardType.standard,
                  CardType.spoilt,
                ],
              );
            },
          );
        },
      );

      test(
        'survives converting to and from JSON',
        () {
          for (final value in CardType.values) {
            expect(CardType.fromJson(value.toJson()), value);
          }
        },
      );
    },
  );
}
