import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/card_images.dart';
import 'package:spoilt_supper_lotto_game/card_images_data.dart';
import 'package:spoilt_supper_lotto_game/focus_outline.dart';
import 'package:spoilt_supper_lotto_game/game_scope.dart';
import 'package:spoilt_supper_lotto_game/game_screen.dart';
import 'package:spoilt_supper_lotto_game/home_screen.dart';
import 'package:spoilt_supper_lotto_game/main.dart';
import 'package:spoilt_supper_lotto_game/main.dart' as app;
import 'package:spoilt_supper_lotto_game/setup_screen.dart';

void main() {
  group(
    'MyApp',
    () {
      /// Returns the text theme of the app on screen.
      TextTheme textThemeOf(WidgetTester tester) {
        return Theme.of(tester.element(find.byType(HomeScreen))).textTheme;
      }

      /// Plays out the game on screen until a player has won, placing each
      /// card that can be placed, and returns the finished game.
      Future<engine.Game> playOut(WidgetTester tester) async {
        final notifier =
            tester.widget<GameScope>(find.byType(GameScope)).notifier!;
        final game = notifier.game;

        while (!game.isGameOver) {
          if (game.canDrawFromDrawPile) {
            notifier.drawFromDrawPile();
          } else {
            notifier.drawFromDiscardPile();
          }

          if (game.canPlaceDrawnCard) {
            notifier.placeDrawnCard();
          } else {
            notifier.discardDrawnCard();
          }
        }
        await tester.pumpAndSettle();

        return game;
      }

      testWidgets(
        'shows the home screen',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(find.byType(HomeScreen), findsOneWidget);
        },
      );

      testWidgets(
        'shows the setup screen when the play button is pressed',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
        },
      );

      testWidgets(
        'shows the game screen when the start button is pressed',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'Sam');
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            tester
                .widget<GameScreen>(find.byType(GameScreen))
                .players
                .map((player) => player.name),
            ['Sam', 'Player 2'],
          );
        },
      );

      testWidgets(
        'returns to the setup screen to start a new game when the play again '
        'button is pressed, keeping the names and computers',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'Sam');
          await tester.ensureVisible(find.byType(SwitchListTile));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(SwitchListTile));
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          final finishedGame = await playOut(tester);
          final playAgain = find.widgetWithText(FilledButton, 'Play again');
          await tester.ensureVisible(playAgain);
          await tester.tap(playAgain);
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
          expect(find.byType(GameScreen), findsNothing);

          // Starts a new game with the same players.
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            tester
                .widget<GameScreen>(find.byType(GameScreen))
                .players
                .map((player) => player.name),
            ['Sam', 'Player 2'],
          );

          final game =
              tester.widget<GameScope>(find.byType(GameScope)).notifier!.game;

          expect(game.players.map((player) => player.isAi), [false, true]);
          expect(game, isNot(same(finishedGame)));
          expect(game.isGameOver, isFalse);
        },
      );

      testWidgets(
        'returns to the setup screen when an unfinished game is left, keeping '
        'the names',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'Sam');
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(TextButton, 'Leave game'));
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
          expect(find.byType(GameScreen), findsNothing);
          expect(find.text('Sam'), findsOneWidget);
        },
      );

      testWidgets(
        'keeps the card images chosen for the whole session',
        (tester) async {
          final images =
              (await tester.runAsync(() => CardImagesData.load([])))!;
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();

          // Chooses the images as the setup screen does, without opening the
          // platform's file picker.
          CardImages.of(tester.element(find.byType(SetupScreen))).images =
              images;

          // Goes back to the home screen, and then sets up and starts a game.
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            CardImages.of(tester.element(find.byType(GameScreen))).images,
            same(images),
          );
        },
      );

      testWidgets(
        'sets the displayLarge text style in Caprasimo',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(
            textThemeOf(tester).displayLarge?.fontFamily,
            'Caprasimo',
          );
        },
      );

      testWidgets(
        'sets the labelLarge text style in Fredoka',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(
            textThemeOf(tester).labelLarge?.fontFamily,
            'Fredoka',
          );
        },
      );

      testWidgets(
        'outlines a button while it has keyboard focus',
        (tester) async {
          /// Returns the side of the play button's outline.
          BorderSide playButtonSide() {
            final material = tester.widget<Material>(
              find.descendant(
                of: find.widgetWithText(FilledButton, 'Play'),
                matching: find.byType(Material),
              ),
            );
            return (material.shape! as OutlinedBorder).side;
          }

          await tester.pumpWidget(const MyApp());

          expect(playButtonSide(), BorderSide.none);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          final colorScheme =
              Theme.of(tester.element(find.byType(HomeScreen))).colorScheme;
          expect(playButtonSide(), focusOutline(colorScheme));
        },
      );

      testWidgets(
        'outlines a text button while it has keyboard focus',
        (tester) async {
          /// Returns the side of the licences button's outline.
          BorderSide licencesButtonSide() {
            final material = tester.widget<Material>(
              find.descendant(
                of: find.widgetWithText(TextButton, 'Licences'),
                matching: find.byType(Material),
              ),
            );
            return (material.shape! as OutlinedBorder).side;
          }

          await tester.pumpWidget(const MyApp());

          expect(licencesButtonSide(), BorderSide.none);

          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          final colorScheme =
              Theme.of(tester.element(find.byType(HomeScreen))).colorScheme;
          expect(licencesButtonSide(), focusOutline(colorScheme));
        },
      );

      testWidgets(
        'shows the licences page in British English',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(TextButton, 'Licences'));
          await tester.pumpAndSettle();

          expect(find.byType(LicensePage), findsOneWidget);
          expect(find.text('Licences'), findsOneWidget);
          expect(find.text('Licenses'), findsNothing);
        },
      );
    },
  );

  group(
    'main',
    () {
      testWidgets(
        "adds the fonts' licences to the license registry",
        (tester) async {
          LicenseRegistry.reset();
          app.main();

          final licenses =
              (await tester.runAsync(() => LicenseRegistry.licenses.toList()))!;

          for (final family in ['Caprasimo', 'Fredoka']) {
            final license = licenses.singleWhere(
              (license) => license.packages.contains(family),
            );

            expect(
              license.paragraphs.map((paragraph) => paragraph.text).join('\n'),
              contains('SIL Open Font License, Version 1.1'),
            );
          }
        },
      );
    },
  );
}
