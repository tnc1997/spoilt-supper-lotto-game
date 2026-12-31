import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;
import 'package:spoilt_supper_lotto_game/action_log.dart';
import 'package:spoilt_supper_lotto_game/card_frame.dart';
import 'package:spoilt_supper_lotto_game/discard_pile.dart';
import 'package:spoilt_supper_lotto_game/draw_pile.dart';
import 'package:spoilt_supper_lotto_game/drawn_card.dart';
import 'package:spoilt_supper_lotto_game/drawn_card_actions.dart';
import 'package:spoilt_supper_lotto_game/empty_slot.dart';
import 'package:spoilt_supper_lotto_game/game_notifier.dart';
import 'package:spoilt_supper_lotto_game/game_scope.dart';
import 'package:spoilt_supper_lotto_game/game_screen.dart';
import 'package:spoilt_supper_lotto_game/heading.dart';
import 'package:spoilt_supper_lotto_game/plate.dart';
import 'package:spoilt_supper_lotto_game/plate_summaries.dart';
import 'package:spoilt_supper_lotto_game/table.dart';

void main() {
  group(
    'GameScreen',
    () {
      /// Returns a human player for each of [names], in order.
      List<engine.Player> playersNamed(List<String> names) {
        return [for (final name in names) engine.Player(name: name)];
      }

      /// Returns the notifier of the game on screen.
      GameNotifier notifierOf(WidgetTester tester) {
        return tester.widget<GameScope>(find.byType(GameScope)).notifier!;
      }

      /// Plays the game of [notifier] out, placing each card that can be
      /// placed, until a player has won.
      void playOut(GameNotifier notifier) {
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
      }

      /// Shows a game between Sam and Alex, pushed over another route so
      /// that the app bar has a back button.
      Future<GameNotifier> pushGame(WidgetTester tester) async {
        await tester.pumpWidget(const MaterialApp(home: SizedBox()));
        tester.state<NavigatorState>(find.byType(Navigator)).push(
              MaterialPageRoute<void>(
                builder: (context) => GameScreen(
                  players: playersNamed(['Sam', 'Alex']),
                  random: Random(1),
                  onPlayAgain: () {},
                ),
              ),
            );
        await tester.pumpAndSettle();

        return notifierOf(tester);
      }

      testWidgets(
        'starts a game between the players named, in turn order',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                  players: playersNamed(['Sam', 'Alex', 'Player 3'])),
            ),
          );

          expect(
            notifierOf(tester).game.players.map((player) => player.name),
            ['Sam', 'Alex', 'Player 3'],
          );
        },
      );

      testWidgets(
        'starts the game with the first player',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(notifierOf(tester).game.currentPlayerIndex, 0);
        },
      );

      testWidgets(
        'shuffles the deck with the random given',
        (tester) async {
          Future<List<String>> drawPileWith(int seed) async {
            await tester.pumpWidget(
              MaterialApp(
                home: GameScreen(
                  key: UniqueKey(),
                  players: playersNamed(['Sam', 'Alex']),
                  random: Random(seed),
                ),
              ),
            );

            return [
              for (final card in notifierOf(tester).game.drawPile) card.id,
            ];
          }

          final first = await drawPileWith(1);

          expect(await drawPileWith(1), first);
          expect(await drawPileWith(2), isNot(first));
        },
      );

      testWidgets(
        'announces whose turn it is as a header in a live region',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(
            tester.getSemantics(find.text("Sam's turn")),
            matchesSemantics(
              label: "Sam's turn",
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'announces the card played, then whose turn it is, in one live region',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );
          final notifier = notifierOf(tester);
          final card = notifier.game.drawPile.last;

          notifier
            ..drawFromDrawPile()
            ..placeDrawnCard();
          await tester.pump();

          expect(
            tester.getSemantics(find.text("Alex's turn")),
            matchesSemantics(
              label: "Sam placed ${card.name}.\nAlex's turn",
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'announces the winning card played, then who has won',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: playersNamed(['Sam', 'Alex']),
                random: Random(1),
              ),
            ),
          );
          final notifier = notifierOf(tester);
          final game = notifier.game;

          playOut(notifier);
          await tester.pump();
          final winner = game.winner!.name;

          expect(
            tester.getSemantics(find.text('$winner wins!')),
            matchesSemantics(
              label: '${notifier.playedCards.last.description}.\n'
                  '$winner wins!',
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'waits before drawing for a computer player',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: [
                  engine.Player(name: 'Computer', isAi: true),
                  engine.Player(name: 'Sam'),
                ],
              ),
            ),
          );
          final game = notifierOf(tester).game;

          await tester.pump(
            GameScreen.aiDelay - const Duration(milliseconds: 1),
          );

          expect(game.drawnCard, isNull);

          await tester.pump(const Duration(milliseconds: 1));

          expect(game.drawnCard, isNotNull);

          await tester.pumpAndSettle();
        },
      );

      testWidgets(
        "doesn't let people draw on a computer player's turn",
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: [
                  engine.Player(name: 'Computer', isAi: true),
                  engine.Player(name: 'Sam'),
                ],
              ),
            ),
          );

          await tester.ensureVisible(find.byType(DrawPile));
          await tester.tap(find.byType(DrawPile));

          expect(notifierOf(tester).game.drawnCard, isNull);

          await tester.pumpAndSettle(GameScreen.aiDelay);
        },
      );

      testWidgets(
        "doesn't let people take the discard on a computer player's turn",
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: [
                  engine.Player(name: 'Sam'),
                  engine.Player(name: 'Computer', isAi: true),
                ],
                random: Random(1),
              ),
            ),
          );
          final notifier = notifierOf(tester);
          final game = notifier.game;

          while (!(game.currentPlayer.isAi && game.canDrawFromDiscardPile)) {
            notifier.drawFromDrawPile();

            if (game.canDiscardDrawnCard) {
              notifier.discardDrawnCard();
            } else {
              notifier.placeDrawnCard();
            }
          }
          await tester.pump();

          await tester.ensureVisible(find.byType(DiscardPile));
          await tester.tap(find.byType(DiscardPile));

          expect(game.drawnCard, isNull);

          await tester.pumpAndSettle(GameScreen.aiDelay);
        },
      );

      /// Shows a game between Sam and a computer, then draws and places cards
      /// for them until [isWanted] on the computer's turn, and returns the
      /// game's notifier.
      Future<GameNotifier> pumpComputerTurn(
        WidgetTester tester,
        bool Function(engine.Game game) isWanted,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: GameScreen(
              players: [
                engine.Player(name: 'Sam'),
                engine.Player(name: 'Computer', isAi: true),
              ],
              random: Random(1),
            ),
          ),
        );
        final notifier = notifierOf(tester);
        final game = notifier.game;

        while (!(game.currentPlayer.isAi && isWanted(game))) {
          if (game.drawnCard == null) {
            if (game.canDrawFromDrawPile) {
              notifier.drawFromDrawPile();
            } else {
              notifier.drawFromDiscardPile();
            }
          } else if (game.canPlaceDrawnCard) {
            notifier.placeDrawnCard();
          } else {
            notifier.discardDrawnCard();
          }
        }

        return notifier;
      }

      /// Whether [card] is a food card for a slot of the current player of
      /// [game] that isn't filled.
      bool isNeeded(engine.Game game, engine.Card card) {
        return card.type == engine.CardType.standard &&
            !game.plateOf(game.currentPlayer).isFilled(card.category);
      }

      for (final isTopNeeded in [true, false]) {
        final pile = isTopNeeded ? 'discard' : 'draw';

        testWidgets(
          'draws from the $pile pile for a computer player that '
          "${isTopNeeded ? 'needs' : "doesn't need"} the top discard",
          (tester) async {
            final notifier = await pumpComputerTurn(
              tester,
              (game) =>
                  game.drawnCard == null &&
                  game.canDrawFromDrawPile &&
                  game.canDrawFromDiscardPile &&
                  isNeeded(game, game.discardPile.last) == isTopNeeded,
            );
            final game = notifier.game;
            final expected =
                isTopNeeded ? game.discardPile.last : game.drawPile.last;

            await tester.pump(GameScreen.aiDelay);

            expect(game.drawnCard, same(expected));

            await tester.pumpAndSettle(GameScreen.aiDelay);
          },
        );
      }

      for (final isDrawnNeeded in [true, false]) {
        final play = isDrawnNeeded
            ? engine.DrawnCardPlay.place
            : engine.DrawnCardPlay.discard;

        testWidgets(
          'waits, then chooses to ${play.name} a card that a computer player '
          "${isDrawnNeeded ? 'needs' : "doesn't need"}",
          (tester) async {
            final notifier = await pumpComputerTurn(
              tester,
              (game) =>
                  game.drawnCard != null &&
                  game.canPlaceDrawnCard &&
                  game.canDiscardDrawnCard &&
                  isNeeded(game, game.drawnCard!) == isDrawnNeeded,
            );

            await tester.pump(
              GameScreen.aiDelay - const Duration(milliseconds: 1),
            );

            expect(notifier.drawnCardPlay, isNull);

            await tester.pump(const Duration(milliseconds: 1));

            expect(notifier.drawnCardPlay, play);

            await tester.pumpAndSettle(GameScreen.aiDelay);
          },
        );
      }

      testWidgets(
        "makes no more moves once left on a computer player's turn",
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: [
                  engine.Player(name: 'Computer', isAi: true),
                  engine.Player(name: 'Sam'),
                ],
              ),
            ),
          );
          final game = notifierOf(tester).game;

          // If the timer weren't cancelled, it would fire here and throw, since
          // the notifier has been disposed.
          await tester.pumpWidget(const SizedBox());
          await tester.pump(GameScreen.aiDelay);

          expect(game.drawnCard, isNull);
        },
      );

      testWidgets(
        "plays computer players' turns until one of them wins, without "
        'offering people their choices',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                players: [
                  engine.Player(name: 'Computer 1', isAi: true),
                  engine.Player(name: 'Computer 2', isAi: true),
                ],
                random: Random(1),
              ),
            ),
          );
          final game = notifierOf(tester).game;

          for (var step = 0; step < 10000 && !game.isGameOver; step++) {
            await tester.pump(const Duration(milliseconds: 100));

            expect(find.text('Place').hitTestable(), findsNothing);
          }

          expect(game.isGameOver, isTrue);
          await tester.pumpAndSettle();
        },
      );

      /// Shows a game between Sam and Alex, calling [onPlayAgain] when the
      /// play again button is pressed, and plays it out until a player has
      /// won.
      Future<GameNotifier> pumpFinishedGame(
        WidgetTester tester, {
        VoidCallback? onPlayAgain,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: GameScreen(
              players: playersNamed(['Sam', 'Alex']),
              random: Random(1),
              onPlayAgain: onPlayAgain,
            ),
          ),
        );
        final notifier = notifierOf(tester);

        playOut(notifier);
        await tester.pump();

        return notifier;
      }

      testWidgets(
        "shows the winner's completed plate once a player has won",
        (tester) async {
          final notifier = await pumpFinishedGame(tester);
          final game = notifier.game;

          final plate = tester.widget<Plate>(find.byType(Plate));

          expect(plate.player, same(game.winner));
          expect(game.plateOf(game.winner!).isFull, isTrue);
          expect(find.bySemanticsLabel(RegExp(r', empty$')), findsNothing);
        },
      );

      testWidgets(
        'shows the play again button in place of the drawn card actions once '
        'a player has won',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(find.widgetWithText(FilledButton, 'Play again'), findsNothing);

          await pumpFinishedGame(tester);

          expect(
            find.widgetWithText(FilledButton, 'Play again'),
            findsOneWidget,
          );
          expect(find.byType(DrawnCardActions), findsNothing);
        },
      );

      testWidgets(
        'calls onPlayAgain when the play again button is pressed',
        (tester) async {
          var calls = 0;
          await pumpFinishedGame(tester, onPlayAgain: () => calls++);
          final button = find.widgetWithText(FilledButton, 'Play again');
          await tester.ensureVisible(button);
          await tester.tap(button);

          expect(calls, 1);
        },
      );

      testWidgets(
        'disables the play again button without onPlayAgain',
        (tester) async {
          await pumpFinishedGame(tester);

          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Play again'),
                )
                .onPressed,
            isNull,
          );
        },
      );

      testWidgets(
        'shows the action log',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(find.byType(ActionLog), findsOneWidget);
        },
      );

      testWidgets(
        'shows whose turn it is in the headlineSmall text style',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(
                textTheme: const TextTheme(
                  headlineSmall: TextStyle(fontFamily: 'Fredoka'),
                ),
              ),
              home: GameScreen(players: playersNamed(['Sam', 'Alex'])),
            ),
          );

          final text = tester.widget<Text>(find.text("Sam's turn"));

          expect(text.style?.fontFamily, 'Fredoka');
        },
      );

      testWidgets(
        "shows the current player's plate",
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );
          final game = notifierOf(tester).game;

          expect(
            tester.widget<Plate>(find.byType(Plate)).player,
            same(game.players[0]),
          );

          notifierOf(tester)
            ..drawFromDrawPile()
            ..placeDrawnCard();
          await tester.pump();

          expect(find.text("Alex's turn"), findsOneWidget);
          expect(
            tester.widget<Plate>(find.byType(Plate)).player,
            same(game.players[1]),
          );
        },
      );

      testWidgets(
        'shows the draw pile',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          final count = notifierOf(tester).game.drawPile.length;

          expect(find.byType(DrawPile), findsOneWidget);
          expect(find.text('$count cards'), findsOneWidget);
        },
      );

      testWidgets(
        'shows the drawn card and its actions',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(find.byType(DrawnCard), findsOneWidget);
          expect(find.byType(DrawnCardActions), findsOneWidget);
        },
      );

      testWidgets(
        'shows the discard pile, empty at the start of the game',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(find.byType(DiscardPile), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(DiscardPile),
              matching: find.text('0 cards'),
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'fits the plate on a narrow screen',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(tester.takeException(), isNull);
          expect(
            tester.getRect(find.byType(Plate)).width,
            lessThanOrEqualTo(360 - 2 * 24),
          );
        },
      );

      testWidgets(
        'lays out the plate like a place setting on a phone, keeping the '
        'cards readable',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          expect(tester.takeException(), isNull);
          expect(tester.widget<Plate>(find.byType(Plate)).isCompact, isTrue);
          // At least 90 pixels wide, at which a placeholder card's name, 14
          // pixels on a card 100 pixels wide, is 12.6 pixels.
          expect(slot.width, greaterThanOrEqualTo(90));
        },
      );

      testWidgets(
        'shows whose turn it is and the piles on a phone without scrolling, '
        'at the start of each turn',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                  players: playersNamed(['Sam', 'Alex', 'Jo', 'Kim'])),
            ),
          );

          void expectInView() {
            expect(
              tester.getRect(find.byType(Heading)).top,
              greaterThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
            );
            for (final pile in [DrawPile, DiscardPile]) {
              expect(
                tester.getRect(find.byType(pile)).bottom,
                lessThanOrEqualTo(740),
              );
            }
          }

          expectInView();

          // The first card drawn goes on Sam's empty plate, ending the turn.
          final notifier = notifierOf(tester)..drawFromDrawPile();
          await tester.pump();
          notifier.placeDrawnCard();
          await tester.pump();

          expect(notifier.game.currentPlayerIndex, 1);
          expectInView();
        },
      );

      for (final disableAnimations in [false, true]) {
        testWidgets(
          'scrolls the plate into view on a short phone as a card is placed '
          'for the player (animations disabled: $disableAnimations)',
          (tester) async {
            tester.view
              ..physicalSize = const Size(360, 640)
              ..devicePixelRatio = 1;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              MaterialApp(
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(disableAnimations: disableAnimations),
                  child: child!,
                ),
                home: GameScreen(
                  players: playersNamed(['Sam', 'Alex', 'Jo', 'Kim']),
                  random: Random(1),
                ),
              ),
            );

            final plate = find.byType(Plate);
            expect(tester.getRect(plate).bottom, greaterThan(640));

            // The first card drawn can only go on Sam's empty plate.
            final notifier = notifierOf(tester)..drawFromDrawPile();
            await tester.pump();
            await tester.pump(
              DrawnCard.flipDuration +
                  DrawnCard.holdDuration +
                  const Duration(milliseconds: 1),
            );
            expect(notifier.drawnCardPlay, engine.DrawnCardPlay.place);

            // Stops just before the card lands, which ends the turn.
            await tester.pump();
            await tester.pump(
              DrawnCard.moveDuration - const Duration(milliseconds: 1),
            );

            expect(notifier.game.currentPlayerIndex, 0);
            expect(tester.getRect(plate).bottom, lessThan(641));

            await tester.pumpAndSettle();
            expect(notifier.game.currentPlayerIndex, 1);
          },
        );
      }

      // The widest compact screen, rather than a phone's width, since the test
      // font's wide letters widen the piles' counts, shrinking the table.
      for (final size in const [Size(599, 740), Size(1280, 700)]) {
        testWidgets(
          'keeps the cards readable at 200% text, scrolling further instead '
          '(size: $size)',
          (tester) async {
            tester.view
              ..physicalSize = size
              ..devicePixelRatio = 1;
            tester.platformDispatcher.textScaleFactorTestValue = 2;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);

            await tester.pumpWidget(
              MaterialApp(
                home: GameScreen(
                    players: playersNamed(['Sam', 'Alex', 'Jo', 'Kim'])),
              ),
            );

            final pile = tester.getRect(
              find.descendant(
                of: find.byType(DrawPile),
                matching: find.byType(CardFrame),
              ),
            );

            expect(tester.takeException(), isNull);
            expect(pile.width, greaterThanOrEqualTo(90));
          },
        );
      }

      for (final (width, isCompact) in [(599.0, true), (600.0, false)]) {
        testWidgets(
          'lays out the plate in one row from 600 pixels wide '
          '(width: $width)',
          (tester) async {
            tester.view
              ..physicalSize = Size(width, 1024)
              ..devicePixelRatio = 1;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex'])),
              ),
            );

            expect(
              tester.widget<Plate>(find.byType(Plate)).isCompact,
              isCompact,
            );
          },
        );
      }

      testWidgets(
        'grows the plate and piles together to fill a large screen',
        (tester) async {
          tester.view
            ..physicalSize = const Size(1920, 1080)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          final plate = tester.getRect(find.byType(Plate));
          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          expect(tester.takeException(), isNull);
          expect(slot.width, greaterThan(120));
          expect(pile.width, moreOrLessEquals(slot.width));
          final heading = tester.getRect(find.text("Sam's turn"));
          final actions = tester.getRect(find.byType(FilledButton));

          expect(plate.top, greaterThanOrEqualTo(heading.bottom));
          expect(
            tester.getRect(find.byType(DrawPile)).bottom,
            lessThanOrEqualTo(actions.top),
          );

          // The table is centred in the window, and grows until it fills
          // the width or the height of the space left for it, between the
          // summary of the other players' plates and the drawn card's
          // actions.
          final table = tester.getRect(find.byType(Table));
          final log = tester.getRect(find.byType(ActionLog));
          final summaries = tester.getRect(find.byType(PlateSummaries));
          final drawnCardActions = tester.getRect(
            find.byType(DrawnCardActions),
          );
          final space = Rect.fromLTRB(
            24,
            summaries.bottom + 24,
            1920 - 24,
            drawnCardActions.top - 24,
          );

          expect(
            min(space.width / table.width, space.height / table.height),
            moreOrLessEquals(1),
          );
          for (final rect in [
            heading,
            log,
            summaries,
            table,
            drawnCardActions,
          ]) {
            expect(rect.center.dx, moreOrLessEquals(1920 / 2));
          }
        },
      );

      testWidgets(
        'keeps the cards readable in a short window, e.g. when zoomed in',
        (tester) async {
          // 1920×1080 at 200% browser zoom.
          tester.view
            ..physicalSize = const Size(960, 540)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            // With the most rows in the summary of the other players'
            // plates, leaving the least space for the table.
            MaterialApp(
              home: GameScreen(
                players: playersNamed(['Sam', 'Alex', 'Player 3', 'Player 4']),
              ),
            ),
          );

          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          // The table stops shrinking with cards 90 pixels wide, at which a
          // placeholder card's name, 14 pixels on a card 100 pixels wide, is
          // 12.6 pixels.
          expect(tester.takeException(), isNull);
          expect(slot.width, moreOrLessEquals(90));
          expect(pile.width, moreOrLessEquals(slot.width));
        },
      );

      testWidgets(
        "scrolls to what doesn't fit in a very short window",
        (tester) async {
          // 1920×1080 at 400% browser zoom.
          tester.view
            ..physicalSize = const Size(480, 270)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(tester.takeException(), isNull);

          final actions = find.byType(DrawnCardActions);
          expect(tester.getRect(actions).bottom, greaterThan(270));

          await tester.ensureVisible(actions);
          await tester.pumpAndSettle();

          expect(tester.getRect(actions).bottom, lessThanOrEqualTo(270));
        },
      );

      testWidgets(
        'scrolls back to the top at the start of each turn',
        (tester) async {
          // 1920×1080 at 400% browser zoom.
          tester.view
            ..physicalSize = const Size(480, 270)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          final notifier = notifierOf(tester);
          final heading = find.byType(Heading);

          await tester.ensureVisible(find.byType(DrawnCardActions));
          await tester.pumpAndSettle();

          expect(tester.getRect(heading).bottom, lessThan(0));

          // The first card drawn goes on Sam's empty plate, ending the turn.
          notifier.drawFromDrawPile();
          await tester.pump();
          notifier.placeDrawnCard();
          await tester.pump();

          expect(notifier.game.currentPlayerIndex, 1);
          expect(
            tester.getRect(heading).top,
            greaterThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
          );
        },
      );

      testWidgets(
        "keeps the drawn card's actions full size on a narrow screen",
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          // Measures the actions, which keep their space while hidden.
          for (final button in [FilledButton, OutlinedButton]) {
            expect(
              tester.getSize(find.byType(button)).height,
              greaterThanOrEqualTo(kMinInteractiveDimension),
            );
          }
        },
      );

      testWidgets(
        "shrinks the piles with the plate, keeping them the plate's card size",
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          // Measures them on screen, after the plate has been shrunk.
          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          final discardPile = tester.getRect(
            find.descendant(
              of: find.byType(DiscardPile),
              matching: find.byType(EmptySlot),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(slot.width, lessThan(120));
          expect(pile.width, moreOrLessEquals(slot.width));
          expect(discardPile.width, moreOrLessEquals(slot.width));
        },
      );

      testWidgets(
        "summarises the other players' plates on a phone, keeping the cards "
        "readable and scrolling to what doesn't fit",
        (tester) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final names = ['W' * 20, 'M' * 20, 'Q' * 20, 'B' * 20];
          await tester.pumpWidget(
            MaterialApp(home: GameScreen(players: playersNamed(names))),
          );

          expect(tester.takeException(), isNull);
          for (final name in names.skip(1)) {
            expect(find.text(name), findsOneWidget);
          }
          expect(
            tester.getRect(find.byType(DrawnCardActions)).bottom,
            greaterThan(640),
          );
        },
      );

      testWidgets(
        'gives the drawn card the keys of the plate and discard pile shown',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          final drawnCard = tester.widget<DrawnCard>(find.byType(DrawnCard));

          expect(
            drawnCard.plateKey,
            tester.widget<Plate>(find.byType(Plate)).key,
          );
          expect(
            drawnCard.discardPileKey,
            tester.widget<DiscardPile>(find.byType(DiscardPile)).cardKey,
          );
        },
      );

      group(
        'keyboard focus',
        () {
          /// Finds the widgets found by [finder] that have keyboard focus,
          /// or a descendant with it.
          Finder focused(Finder finder) {
            return find.ancestor(
              of: find.byElementPredicate(
                (element) =>
                    element == FocusManager.instance.primaryFocus?.context,
              ),
              matching: finder,
            );
          }

          /// Pumps frames until the drawn card has been played, checking on
          /// each that keyboard focus is on the game's route, on a control
          /// or on nothing, but not on the back button.
          Future<void> pumpAndSettleInGame(WidgetTester tester) async {
            final scope =
                FocusScope.of(tester.element(find.byType(GameScreen)));

            do {
              await tester.pump(const Duration(milliseconds: 50));

              expect(FocusManager.instance.primaryFocus?.nearestScope, scope);
              expect(focused(find.byType(BackButton)), findsNothing);
            } while (tester.binding.hasScheduledFrame);
          }

          /// Presses Tab [times] times.
          Future<void> tab(WidgetTester tester, int times) async {
            for (var i = 0; i < times; i++) {
              await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            }
            await tester.pump();
          }

          /// Finds the pile that the current player of [notifier]'s game
          /// draws from.
          Finder pileToDrawFrom(GameNotifier notifier) {
            return notifier.game.canDrawFromDrawPile
                ? find.byType(DrawPile)
                : find.byType(DiscardPile);
          }

          /// Draws cards for the players of [notifier]'s game, placing each
          /// that can be placed, until the current player has drawn a card
          /// that they have a choice of how to play.
          void drawUntilChoice(GameNotifier notifier) {
            final game = notifier.game;

            while (true) {
              if (game.canDrawFromDrawPile) {
                notifier.drawFromDrawPile();
              } else {
                notifier.drawFromDiscardPile();
              }

              if (game.canPlaceDrawnCard && game.canDiscardDrawnCard) {
                return;
              }

              if (game.canPlaceDrawnCard) {
                notifier.placeDrawnCard();
              } else {
                notifier.discardDrawnCard();
              }
            }
          }

          testWidgets(
            "stays on the back button through a computer player's turn",
            (tester) async {
              await tester.pumpWidget(const MaterialApp(home: SizedBox()));
              tester.state<NavigatorState>(find.byType(Navigator)).push(
                    MaterialPageRoute<void>(
                      builder: (context) => GameScreen(
                        players: [
                          engine.Player(name: 'Computer', isAi: true),
                          engine.Player(name: 'Sam'),
                        ],
                        random: Random(1),
                      ),
                    ),
                  );
              // Not pumpAndSettle, which could run into the computer's turn.
              await tester.pump();
              await tester.pump(const Duration(milliseconds: 500));
              final game = notifierOf(tester).game;
              await tab(tester, 1);

              expect(focused(find.byType(BackButton)), findsOneWidget);

              for (var step = 0; step < 100; step++) {
                await tester.pump(const Duration(milliseconds: 100));

                if (!game.currentPlayer.isAi) {
                  break;
                }
              }
              await tester.pump();

              expect(game.currentPlayer.name, 'Sam');
              expect(focused(find.byType(BackButton)), findsOneWidget);
            },
          );

          testWidgets(
            'stays off the back button after a draw, with the pile to draw '
            'from two Tabs away once the turn ends',
            (tester) async {
              final notifier = await pushGame(tester);
              await tab(tester, 2);

              expect(focused(find.byType(DrawPile)), findsOneWidget);

              await tester.sendKeyEvent(LogicalKeyboardKey.enter);

              expect(notifier.game.drawnCard, isNotNull);

              await pumpAndSettleInGame(tester);

              expect(find.text("Alex's turn"), findsOneWidget);

              await tab(tester, 2);

              expect(focused(pileToDrawFrom(notifier)), findsOneWidget);
            },
          );

          for (final action in ['Place', 'Discard']) {
            testWidgets(
              'stays off the back button after $action, with the pile to '
              'draw from two Tabs away',
              (tester) async {
                final notifier = await pushGame(tester);
                drawUntilChoice(notifier);
                await tester.pump();
                await tab(tester, action == 'Place' ? 2 : 3);

                expect(
                  focused(
                    find.widgetWithText(
                      action == 'Place' ? FilledButton : OutlinedButton,
                      action,
                    ),
                  ),
                  findsOneWidget,
                );

                await tester.sendKeyEvent(LogicalKeyboardKey.enter);

                expect(notifier.drawnCardPlay, isNotNull);

                await pumpAndSettleInGame(tester);

                expect(notifier.game.drawnCard, isNull);
                expect(
                  notifier.playedCards.last.play.name,
                  action.toLowerCase(),
                );

                await tab(tester, 2);

                expect(focused(pileToDrawFrom(notifier)), findsOneWidget);
              },
            );
          }
        },
      );

      group(
        'going back',
        () {
          /// Goes back as Android's back button and gesture, and the
          /// browser's back button, do.
          Future<void> systemBack(WidgetTester tester) async {
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
          }

          for (final (way, goBack) in [
            (
              "with the app bar's back button",
              (WidgetTester tester) async {
                await tester.pageBack();
                await tester.pumpAndSettle();
              },
            ),
            ('with the system back button', systemBack),
          ]) {
            testWidgets(
              'asks before leaving an unfinished game $way',
              (tester) async {
                await pushGame(tester);

                await goBack(tester);

                expect(find.text('Leave this game?'), findsOneWidget);
                expect(find.byType(GameScreen), findsOneWidget);
              },
            );
          }

          for (final (way, dismiss) in [
            (
              'when Keep playing is pressed',
              (WidgetTester tester) async {
                await tester.tap(find.text('Keep playing'));
                await tester.pumpAndSettle();
              },
            ),
            ('when going back again', systemBack),
            (
              'when tapping outside the dialog',
              (WidgetTester tester) async {
                await tester.tapAt(const Offset(10, 10));
                await tester.pumpAndSettle();
              },
            ),
          ]) {
            testWidgets(
              'keeps the same game $way',
              (tester) async {
                final notifier = await pushGame(tester);
                notifier
                  ..drawFromDrawPile()
                  ..placeDrawnCard();
                await tester.pump();
                await systemBack(tester);

                await dismiss(tester);

                expect(find.text('Leave this game?'), findsNothing);
                expect(notifierOf(tester), same(notifier));
                expect(find.text("Alex's turn"), findsOneWidget);
                expect(notifier.playedCards, hasLength(1));
              },
            );
          }

          testWidgets(
            'leaves the game when Leave is pressed',
            (tester) async {
              await pushGame(tester);
              await systemBack(tester);

              await tester.tap(find.text('Leave game'));
              await tester.pumpAndSettle();

              expect(find.text('Leave this game?'), findsNothing);
              expect(find.byType(GameScreen), findsNothing);
            },
          );

          testWidgets(
            "doesn't ask once a player has won",
            (tester) async {
              playOut(await pushGame(tester));
              await tester.pumpAndSettle();

              await systemBack(tester);

              expect(find.text('Leave this game?'), findsNothing);
              expect(find.byType(GameScreen), findsNothing);
            },
          );
        },
      );

      testWidgets(
        'disposes of the game when removed',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );
          final notifier = notifierOf(tester);
          await tester.pumpWidget(const SizedBox());

          expect(notifier.drawFromDrawPile, throwsStateError);
        },
      );

      testWidgets(
        'lays out the plate to fit between side display cutouts',
        (tester) async {
          // Wide enough for one row, but not once the insets are taken off.
          tester.view
            ..physicalSize = const Size(640, 1000)
            ..devicePixelRatio = 1
            ..padding = const FakeViewPadding(left: 48, right: 48);
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            MaterialApp(
                home: GameScreen(players: playersNamed(['Sam', 'Alex']))),
          );

          expect(tester.widget<Plate>(find.byType(Plate)).isCompact, isTrue);
        },
      );
    },
  );
}
