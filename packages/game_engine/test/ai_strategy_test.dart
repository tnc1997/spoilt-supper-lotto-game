import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group(
    'AiStrategy',
    () {
      const strategy = AiStrategy();

      const sausages = Card(
        id: '1',
        type: CardType.standard,
        category: Category.main,
        name: 'Sausages',
      );
      const fishFingers = Card(
        id: '2',
        type: CardType.standard,
        category: Category.main,
        name: 'Fish Fingers',
      );
      const fishBone = Card(
        id: '3',
        type: CardType.spoilt,
        category: Category.main,
        name: 'Fish Bone',
      );
      const milk = Card(
        id: '4',
        type: CardType.standard,
        category: Category.drink,
        name: 'Milk',
      );

      GameController gameWith({
        List<Card> plate = const [],
        List<Card> discardPile = const [],
        Card? drawnCard,
      }) {
        final computer = Player(name: 'Computer', isAi: true);

        return GameController(
          players: [computer, Player(name: 'Alice')],
          plates: {computer: plate},
          drawPile: [milk],
          discardPile: discardPile,
          drawnCard: drawnCard,
          drawnFrom: drawnCard == null ? null : Pile.draw,
        );
      }

      group(
        'choosePile',
        () {
          test(
            'takes a food card for an empty slot',
            () {
              final game = gameWith(discardPile: [sausages]);

              expect(strategy.choosePile(game), Pile.discard);
            },
          );

          test(
            'takes a food card for a slot holding a spoilt card',
            () {
              final game = gameWith(
                plate: [fishBone],
                discardPile: [sausages],
              );

              expect(strategy.choosePile(game), Pile.discard);
            },
          );

          test(
            'draws blind if the slot already has a food card',
            () {
              final game = gameWith(
                plate: [fishFingers],
                discardPile: [sausages],
              );

              expect(strategy.choosePile(game), Pile.draw);
            },
          );

          test(
            'draws blind rather than take a spoilt card',
            () {
              final game = gameWith(discardPile: [fishBone]);

              expect(strategy.choosePile(game), Pile.draw);
            },
          );

          test(
            'only looks at the top of the discard pile',
            () {
              final game = gameWith(discardPile: [sausages, fishBone]);

              expect(strategy.choosePile(game), Pile.draw);
            },
          );
        },
      );

      group(
        'shouldPlaceDrawnCard',
        () {
          test(
            'replaces a spoilt card with a food card',
            () {
              final game = gameWith(plate: [fishBone], drawnCard: sausages);

              expect(strategy.shouldPlaceDrawnCard(game), isTrue);
            },
          );

          test(
            'keeps the food card already in the slot',
            () {
              final game = gameWith(plate: [fishFingers], drawnCard: sausages);

              expect(strategy.shouldPlaceDrawnCard(game), isFalse);
            },
          );
        },
      );
    },
  );
}
