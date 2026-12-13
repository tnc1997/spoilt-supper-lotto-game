import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spoilt_supper_lotto_game/card.dart';
import 'package:spoilt_supper_lotto_game/card_aspect_ratio.dart';
import 'package:spoilt_supper_lotto_game/category_label.dart';
import 'package:spoilt_supper_lotto_game/game_notifier.dart';
import 'package:spoilt_supper_lotto_game/game_scope.dart';
import 'package:spoilt_supper_lotto_game/plate.dart';
import 'package:spoilt_supper_lotto_game/plate_aspect_ratio.dart';

void main() {
  group(
    'Plate',
    () {
      const sausages = engine.Card(
        id: '1',
        type: engine.CardType.standard,
        category: engine.Category.main,
        name: 'Sausages',
      );
      const pondWater = engine.Card(
        id: '2',
        type: engine.CardType.spoilt,
        category: engine.Category.drink,
        name: 'Pond Water',
      );
      const peas = engine.Card(
        id: '3',
        type: engine.CardType.standard,
        category: engine.Category.vegetable,
        name: 'Peas',
      );

      late engine.Player alice;
      late engine.Player bob;
      late GameNotifier notifier;

      setUp(
        () {
          alice = engine.Player(name: 'Alice');
          bob = engine.Player(name: 'Bob');
          notifier = GameNotifier(
            engine.GameController(
              players: [alice, bob],
              plates: {
                alice: [sausages, pondWater],
              },
              drawPile: [peas],
            ),
          );
          addTearDown(notifier.dispose);
        },
      );

      /// Shows [player]'s plate in the game of [notifier], on a screen
      /// narrower than [Plate.compactWidth] if [compact].
      Future<void> pumpPlate(
        WidgetTester tester,
        engine.Player player, {
        bool compact = false,
      }) {
        if (compact) {
          tester.view
            ..physicalSize = const Size(Plate.compactWidth - 1, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
        }

        return tester.pumpWidget(
          MaterialApp(
            home: GameScope(
              notifier: notifier,
              child: Center(child: Plate(player: player)),
            ),
          ),
        );
      }

      testWidgets(
        'shows each card on the plate',
        (tester) async {
          await pumpPlate(tester, alice);

          expect(
            [
              for (final card in tester.widgetList<Card>(find.byType(Card)))
                card.card,
            ],
            unorderedEquals([sausages, pondWater]),
          );
        },
      );

      testWidgets(
        'casts no shadow between neighbouring cards',
        (tester) async {
          await pumpPlate(tester, alice);

          expect(
            [
              for (final box in tester.widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(Plate),
                  matching: find.byType(DecoratedBox),
                ),
              ))
                (box.decoration as BoxDecoration).boxShadow,
            ],
            everyElement(isNull),
          );
        },
      );

      testWidgets(
        'shows each empty slot with its category',
        (tester) async {
          await pumpPlate(tester, alice);

          expect(find.bySemanticsLabel('Vegetable, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Carbohydrate, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Dessert, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Main, empty'), findsNothing);
          expect(find.bySemanticsLabel('Drink, empty'), findsNothing);
          expect(find.text('Vegetable'), findsOneWidget);
        },
      );

      testWidgets(
        'shows an empty plate for a player with no cards',
        (tester) async {
          await pumpPlate(tester, bob);

          expect(find.byType(Card), findsNothing);
          for (final category in [
            'Drink',
            'Dessert',
            'Vegetable',
            'Main',
            'Carbohydrate',
          ]) {
            expect(find.bySemanticsLabel('$category, empty'), findsOneWidget);
          }
        },
      );

      testWidgets(
        'lays out the slots edge to edge in one row, like the physical board',
        (tester) async {
          await pumpPlate(tester, bob);

          final slots = [
            for (final category in [
              'Dessert',
              'Vegetable',
              'Main',
              'Carbohydrate',
              'Drink',
            ])
              tester.getRect(find.bySemanticsLabel('$category, empty')),
          ];

          for (var i = 1; i < slots.length; i++) {
            expect(slots[i].top, slots[0].top);
            // Split only by a hairline divider.
            expect(slots[i].left - slots[i - 1].right, 1);
          }
        },
      );

      testWidgets(
        'runs the slots across the full width of a 3:2 board, centred from '
        'top to bottom',
        (tester) async {
          await pumpPlate(tester, bob);

          final board = tester.getRect(find.byType(Plate));
          final dessert = tester.getRect(
            find.bySemanticsLabel('Dessert, empty'),
          );
          final drink = tester.getRect(find.bySemanticsLabel('Drink, empty'));

          expect(
            board.width / board.height,
            moreOrLessEquals(plateAspectRatio),
          );
          expect(dessert.left, board.left);
          expect(drink.right, board.right);
          expect(
            dessert.top - board.top,
            moreOrLessEquals(board.bottom - dessert.bottom),
          );
          expect(dessert.top, greaterThan(board.top));
        },
      );

      testWidgets(
        'lays out the slots like a place setting on a narrow screen, filling '
        'the board edge to edge',
        (tester) async {
          await pumpPlate(tester, bob, compact: true);

          Rect slot(String category) {
            return tester.getRect(find.bySemanticsLabel('$category, empty'));
          }

          final board = tester.getRect(find.byType(Plate));
          final dessert = slot('Dessert');
          final vegetable = slot('Vegetable');
          final main = slot('Main');
          final carbohydrate = slot('Carbohydrate');
          final drink = slot('Drink');

          // The main in the middle of a row, with its two sides either side
          // of it, split only by a hairline divider.
          expect(vegetable.left, board.left);
          expect(main.left - vegetable.right, 1);
          expect(carbohydrate.left - main.right, 1);
          expect(carbohydrate.right, board.right);
          expect(main.top, vegetable.top);
          expect(carbohydrate.top, vegetable.top);
          expect(vegetable.bottom, board.bottom);

          // The dessert and the drink above the vegetable and the
          // carbohydrate, at the board's top corners.
          expect(dessert.topLeft, board.topLeft);
          expect(drink.topRight, board.topRight);
          expect(dessert.left, vegetable.left);
          expect(drink.left, carbohydrate.left);
          expect(vegetable.top - dessert.bottom, 1);
        },
      );

      for (final compact in [false, true]) {
        testWidgets(
          'gives where each slot is on the plate (compact: $compact)',
          (tester) async {
            await pumpPlate(tester, bob, compact: compact);

            final plate = tester.widget<Plate>(find.byType(Plate));
            final board = tester.getRect(find.byType(Plate));

            for (final category in engine.Category.values) {
              expect(
                board.topLeft +
                    plate.slotOffsetOf(
                      tester.element(find.byType(Plate)),
                      category,
                    ),
                tester
                    .getRect(find.bySemanticsLabel('${category.label}, empty'))
                    .topLeft,
              );
            }
          },
        );
      }

      testWidgets(
        'sizes every slot to a card of the width given',
        (tester) async {
          await pumpPlate(tester, alice);

          const size = Size(120, 120 / cardAspectRatio);
          expect(tester.getSize(find.bySemanticsLabel('Dessert, empty')), size);
          for (final card in find.byType(Card).evaluate()) {
            expect(card.size, size);
          }
        },
      );

      testWidgets(
        "shows each empty slot plain, in the theme's lowest container colour",
        (tester) async {
          await pumpPlate(tester, bob);

          final colorScheme = Theme.of(
            tester.element(find.byType(Plate)),
          ).colorScheme;

          for (final category in [
            'Dessert',
            'Vegetable',
            'Main',
            'Carbohydrate',
            'Drink',
          ]) {
            final box = tester.widget<ColoredBox>(
              find.descendant(
                of: find.bySemanticsLabel('$category, empty'),
                matching: find.byType(ColoredBox),
              ),
            );

            expect(box.color, colorScheme.surfaceContainerLowest);
          }
        },
      );

      testWidgets(
        "is announced as the player's plate",
        (tester) async {
          await pumpPlate(tester, alice);

          expect(find.bySemanticsLabel("Alice's plate"), findsOneWidget);
        },
      );

      testWidgets(
        'shows a card once it is placed',
        (tester) async {
          await pumpPlate(tester, alice);

          notifier.drawFromDrawPile();
          notifier.placeDrawnCard();
          await tester.pump();

          expect(find.bySemanticsLabel('Vegetable, empty'), findsNothing);
          expect(find.bySemanticsLabel('Peas, Vegetable'), findsOneWidget);
        },
      );
    },
  );
}
