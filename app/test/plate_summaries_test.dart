import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/category_color.dart';
import 'package:spoilt_supper_lotto_game/game_notifier.dart';
import 'package:spoilt_supper_lotto_game/game_scope.dart';
import 'package:spoilt_supper_lotto_game/plate_summaries.dart';

void main() {
  group(
    'PlateSummaries',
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
      const jelly = engine.Card(
        id: '3',
        type: engine.CardType.standard,
        category: engine.Category.dessert,
        name: 'Jelly',
      );
      const peas = engine.Card(
        id: '4',
        type: engine.CardType.standard,
        category: engine.Category.vegetable,
        name: 'Peas',
      );

      /// Shows the summaries for a game between [names], with [plates]
      /// keyed by name, on [names]' [currentPlayerIndex] player's turn.
      Future<void> pumpSummaries(
        WidgetTester tester, {
        List<String> names = const ['Sam', 'Alex'],
        Map<String, List<engine.Card>> plates = const {},
        int currentPlayerIndex = 0,
      }) {
        final players = [for (final name in names) engine.Player(name: name)];
        final notifier = GameNotifier(
          engine.GameController(
            players: players,
            plates: {
              for (final player in players)
                if (plates[player.name] case final cards?) player: cards,
            },
            drawPile: const [
              engine.Card(
                id: '5',
                type: engine.CardType.standard,
                category: engine.Category.carbohydrate,
                name: 'Chips',
              ),
            ],
            currentPlayerIndex: currentPlayerIndex,
          ),
        );
        addTearDown(notifier.dispose);

        return tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: GameScope(
                notifier: notifier,
                child: const Center(child: PlateSummaries()),
              ),
            ),
          ),
        );
      }

      /// Returns the icon of each slot shown, row by row.
      List<IconData?> iconsOf(WidgetTester tester) {
        return [
          for (final icon in tester.widgetList<Icon>(find.byType(Icon)))
            icon.icon,
        ];
      }

      for (final (names, currentPlayerIndex, expected) in [
        (['Sam', 'Alex'], 0, ['Alex']),
        (['Sam', 'Alex'], 1, ['Sam']),
        (['Sam', 'Alex', 'Jo'], 0, ['Alex', 'Jo']),
        (['Sam', 'Alex', 'Jo', 'Kim'], 2, ['Kim', 'Sam', 'Alex']),
      ]) {
        testWidgets(
          'shows the other players of ${names.length} in turn order from '
          "the next, on ${names[currentPlayerIndex]}'s turn",
          (tester) async {
            await pumpSummaries(
              tester,
              names: names,
              currentPlayerIndex: currentPlayerIndex,
            );

            final shown = [
              for (final text in tester.widgetList<Text>(find.byType(Text)))
                text.data,
            ].where(names.contains).toList();

            expect(shown, expected);
          },
        );
      }

      testWidgets(
        'ticks only the slots with food cards, in plate order, and counts '
        'them',
        (tester) async {
          await pumpSummaries(
            tester,
            plates: {
              'Alex': [sausages, pondWater, jelly],
            },
          );

          expect(iconsOf(tester), [
            Icons.check_box, // Dessert: Jelly.
            Icons.check_box_outline_blank, // Vegetable: empty.
            Icons.check_box, // Main: Sausages.
            Icons.check_box_outline_blank, // Carbohydrate: empty.
            Icons.check_box_outline_blank, // Drink: Spoilt.
          ]);
          expect(find.text('2/5'), findsOneWidget);
        },
      );

      testWidgets(
        "lines up each slot's icons between rows with different names",
        (tester) async {
          await pumpSummaries(
            tester,
            names: ['Sam', 'Alexandra', 'Jo'],
            plates: {
              'Jo': [sausages],
            },
          );

          final icons = find.byType(Icon);
          final lefts = [
            for (var i = 0; i < 10; i++) tester.getRect(icons.at(i)).left,
          ];

          expect(lefts.sublist(5), lefts.sublist(0, 5));
        },
      );

      testWidgets(
        'colours each slot with its category, in contrast with the surface',
        (tester) async {
          await pumpSummaries(tester);

          final surface = Theme.of(
            tester.element(find.byType(PlateSummaries)),
          ).colorScheme.surface;
          final colors = [
            for (final icon in tester.widgetList<Icon>(find.byType(Icon)))
              icon.color!,
          ];

          double contrast(Color a, Color b) {
            final [darker, lighter] = [
              a.computeLuminance(),
              b.computeLuminance(),
            ]..sort();

            return (lighter + 0.05) / (darker + 0.05);
          }

          expect(colors, [
            for (final category in [
              engine.Category.dessert,
              engine.Category.vegetable,
              engine.Category.main,
              engine.Category.carbohydrate,
              engine.Category.drink,
            ])
              HSLColor.fromColor(category.color).withLightness(0.2).toColor(),
          ]);
          for (final color in colors) {
            expect(contrast(color, surface), greaterThanOrEqualTo(3));
          }
        },
      );

      testWidgets(
        'has no ink, hover or focus effects',
        (tester) async {
          await pumpSummaries(tester);

          for (final type in [InkResponse, Focus, MouseRegion, Checkbox]) {
            expect(
              find.descendant(
                of: find.byType(PlateSummaries),
                matching: find.byType(type),
              ),
              findsNothing,
            );
          }
        },
      );

      for (final (cards, label) in [
        (
          const <engine.Card>[],
          'Alex, 0 of 5, needs a dessert, a vegetable, a main, a '
              'carbohydrate and a drink',
        ),
        (
          [sausages, pondWater, jelly],
          'Alex, 2 of 5, needs a vegetable, a carbohydrate and a drink',
        ),
        (
          [sausages, jelly, peas],
          'Alex, 3 of 5, needs a carbohydrate and a drink',
        ),
      ]) {
        testWidgets(
          'reads each row as one sentence: "$label"',
          (tester) async {
            final semantics = tester.ensureSemantics();

            await pumpSummaries(tester, plates: {'Alex': cards});

            expect(
              tester.getSemantics(find.bySemanticsLabel(label)),
              isSemantics(label: label, isLiveRegion: false),
            );
            // The name and count aren't read again on their own.
            expect(find.bySemanticsLabel('Alex'), findsNothing);
            expect(find.bySemanticsLabel(RegExp(r'^\d/5$')), findsNothing);

            semantics.dispose();
          },
        );
      }

      testWidgets(
        'keeps each row to one line, with long names cut short, in a narrow '
        'window',
        (tester) async {
          tester.view
            ..physicalSize = const Size(320 - 48, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final names = ['W' * 20, 'M' * 20, 'Q' * 20, 'Sam'];
          await pumpSummaries(tester, names: names, currentPlayerIndex: 3);

          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(PlateSummaries)).height,
            moreOrLessEquals(3 * PlateSummaries.rowHeight),
          );
          for (final name in names.take(3)) {
            expect(
              tester.widget<Text>(find.text(name)).overflow,
              TextOverflow.ellipsis,
            );
          }
        },
      );
    },
  );
}
