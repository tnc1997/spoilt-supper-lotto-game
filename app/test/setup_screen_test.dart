import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/card_images_button.dart';
import 'package:spoilt_supper_lotto_game/player_count_selector.dart';
import 'package:spoilt_supper_lotto_game/player_name_field.dart';
import 'package:spoilt_supper_lotto_game/setup_screen.dart';

void main() {
  group(
    'SetupScreen',
    () {
      /// Returns the number of players chosen on the selector on screen.
      int playerCountOf(WidgetTester tester) {
        return tester
            .widget<PlayerCountSelector>(find.byType(PlayerCountSelector))
            .playerCount;
      }

      /// Returns the numbers of the players whose name fields are on screen.
      List<int> numbersOfNameFields(WidgetTester tester) {
        return tester
            .widgetList<PlayerNameField>(find.byType(PlayerNameField))
            .map((field) => field.number)
            .toList();
      }

      /// Finds the start button.
      final startButton = find.widgetWithText(FilledButton, 'Start');

      /// Whether the start button on screen is enabled.
      bool isStartEnabledOf(WidgetTester tester) {
        return tester.widget<FilledButton>(startButton).enabled;
      }

      /// The players the setup screen shown by [pumpSetupScreen] has been
      /// started with, each time the start button was pressed.
      final startedPlayers = <List<engine.Player>>[];

      setUp(startedPlayers.clear);

      /// Shows the setup screen, returning the names it's started with each
      /// time the start button is pressed, and adding the players themselves
      /// to [startedPlayers].
      Future<List<List<String>>> pumpSetupScreen(WidgetTester tester) async {
        final starts = <List<String>>[];

        await tester.pumpWidget(
          MaterialApp(
            home: SetupScreen(
              onStart: (players) {
                startedPlayers.add(players);
                starts.add([for (final player in players) player.name]);
              },
            ),
          ),
        );

        return starts;
      }

      /// Turns the computer switch of the player numbered [number] on or off.
      Future<void> tapAiSwitch(WidgetTester tester, int number) async {
        final aiSwitch = find.byType(SwitchListTile).at(number - 2);

        await tester.ensureVisible(aiSwitch);
        await tester.pumpAndSettle();
        await tester.tap(aiSwitch);
        await tester.pump();
      }

      /// Presses the start button, scrolling it into view first.
      Future<void> tapStart(WidgetTester tester) async {
        // Lets a field just typed into finish scrolling into view first.
        await tester.pumpAndSettle();
        await tester.ensureVisible(startButton);
        await tester.pumpAndSettle();
        await tester.tap(startButton);
        await tester.pump();
      }

      /// Returns the errors shown on the name fields on screen, in turn
      /// order.
      List<String?> nameErrorsOf(WidgetTester tester) {
        return tester
            .widgetList<PlayerNameField>(find.byType(PlayerNameField))
            .map((field) => field.errorText)
            .toList();
      }

      /// Finds the name field of the player numbered [number].
      Finder nameFieldOf(int number) {
        return find.byWidgetPredicate(
          (widget) => widget is PlayerNameField && widget.number == number,
        );
      }

      testWidgets(
        'shows that the game is a local game',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(find.text('Local game'), findsOneWidget);
        },
      );

      testWidgets(
        'asks how many players there are as a header',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(
            tester.getSemantics(find.text('How many players?')),
            matchesSemantics(label: 'How many players?', isHeader: true),
          );
        },
      );

      testWidgets(
        "labels each name field with the player's default name",
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          for (final number in [1, 2]) {
            expect(
              tester.getSemantics(
                find.descendant(
                  of: nameFieldOf(number),
                  matching: find.byType(EditableText),
                ),
              ),
              isSemantics(label: 'Player $number', isTextField: true),
            );
          }
        },
      );

      testWidgets(
        'reads the duplicate name error with each field showing it',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'Sam');
          await tester.pumpAndSettle();

          for (final number in [1, 2]) {
            expect(
              tester.getSemantics(
                find.descendant(
                  of: nameFieldOf(number),
                  matching: find.byType(EditableText),
                ),
              ),
              isSemantics(
                hint: 'Another player is called Sam. '
                    'Add an initial to tell them apart.',
              ),
            );
          }
        },
      );

      testWidgets(
        'marks the card images and start buttons as labelled buttons',
        (tester) async {
          await pumpSetupScreen(tester);

          for (final (finder, label) in [
            (find.byType(OutlinedButton), 'Choose card images'),
            (startButton, 'Start'),
          ]) {
            expect(
              tester.getSemantics(finder),
              isSemantics(
                label: label,
                isButton: true,
                isEnabled: true,
                hasTapAction: true,
              ),
            );
          }
        },
      );

      testWidgets(
        'chooses 2 players to start with',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(playerCountOf(tester), 2);
        },
      );

      testWidgets(
        'chooses the number of players tapped',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('3'));
          await tester.pump();

          expect(playerCountOf(tester), 3);
        },
      );

      testWidgets(
        "asks for the players' names as a header",
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(
            tester.getSemantics(find.text("What are the players' names?")),
            matchesSemantics(
              label: "What are the players' names?",
              isHeader: true,
            ),
          );
        },
      );

      testWidgets(
        'shows a name field for each player',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(numbersOfNameFields(tester), [1, 2]);

          await tester.tap(find.text('4'));
          await tester.pump();

          expect(numbersOfNameFields(tester), [1, 2, 3, 4]);
        },
      );

      testWidgets(
        'keeps the names typed when the number of players changes',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('3'));
          await tester.pump();
          await tester.enterText(nameFieldOf(3), 'Sam');
          await tester.tap(find.text('2'));
          await tester.pump();

          expect(numbersOfNameFields(tester), [1, 2]);

          await tester.tap(find.text('3'));
          await tester.pump();

          expect(
            find.descendant(of: nameFieldOf(3), matching: find.text('Sam')),
            findsOneWidget,
          );
        },
      );

      testWidgets(
        'starts with each player playing, with the default name if none is typed',
        (tester) async {
          final starts = await pumpSetupScreen(tester);
          await tester.tap(find.text('3'));
          await tester.pump();
          await tester.enterText(nameFieldOf(1), 'Alex');
          await tapStart(tester);

          expect(starts, [
            ['Alex', 'Player 2', 'Player 3'],
          ]);
        },
      );

      testWidgets(
        'starts without the players no longer playing',
        (tester) async {
          final starts = await pumpSetupScreen(tester);
          await tester.tap(find.text('3'));
          await tester.pump();
          await tester.enterText(nameFieldOf(3), 'Sam');
          await tester.tap(find.text('2'));
          await tester.pump();
          await tapStart(tester);

          expect(starts, [
            ['Player 1', 'Player 2'],
          ]);
        },
      );

      testWidgets(
        'shows no errors when every name is different',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'Alex');
          await tester.pump();

          expect(nameErrorsOf(tester), [null, null]);
        },
      );

      testWidgets(
        'asks both players with the same typed name to tell them apart',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'sam');
          await tester.pump();

          expect(nameErrorsOf(tester), [
            'Another player is called sam. Add an initial to tell them apart.',
            'Another player is called Sam. Add an initial to tell them apart.',
          ]);
        },
      );

      testWidgets(
        "asks only the player who typed another player's default name",
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(1), 'Player 2');
          await tester.pump();

          expect(nameErrorsOf(tester), [
            'Another player is called Player 2. '
                'Add an initial to tell them apart.',
            null,
          ]);
        },
      );

      testWidgets(
        'clears the errors once the names are told apart',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'Sam');
          await tester.pump();
          await tester.enterText(nameFieldOf(2), 'Sam B');
          await tester.pump();

          expect(nameErrorsOf(tester), [null, null]);
        },
      );

      testWidgets(
        'ignores the names of players no longer playing',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('3'));
          await tester.pump();
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(3), 'Sam');
          await tester.tap(find.text('2'));
          await tester.pump();

          expect(nameErrorsOf(tester), [null, null]);
        },
      );

      testWidgets(
        'enables the start button when every name is different',
        (tester) async {
          await pumpSetupScreen(tester);

          expect(isStartEnabledOf(tester), isTrue);
        },
      );

      testWidgets(
        'disables the start button while two players have the same name',
        (tester) async {
          final starts = await pumpSetupScreen(tester);
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'sam');
          await tester.pump();

          expect(isStartEnabledOf(tester), isFalse);

          await tapStart(tester);

          expect(starts, isEmpty);
        },
      );

      testWidgets(
        "disables the start button while a player types another's default name",
        (tester) async {
          await pumpSetupScreen(tester);
          await tester.enterText(nameFieldOf(1), 'player 2');
          await tester.pump();

          expect(isStartEnabledOf(tester), isFalse);
        },
      );

      testWidgets(
        'enables the start button once the names are told apart',
        (tester) async {
          await pumpSetupScreen(tester);
          await tester.enterText(nameFieldOf(1), 'Sam');
          await tester.enterText(nameFieldOf(2), 'Sam');
          await tester.pump();
          await tester.enterText(nameFieldOf(2), 'Sam B');
          await tester.pump();

          expect(isStartEnabledOf(tester), isTrue);
        },
      );

      testWidgets(
        'disables the start button without a callback',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(isStartEnabledOf(tester), isFalse);
        },
      );

      testWidgets(
        'shows a computer switch, off, for every seat but the first',
        (tester) async {
          final semantics = tester.ensureSemantics();

          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('4'));
          await tester.pump();

          expect(
            tester
                .widgetList<SwitchListTile>(find.byType(SwitchListTile))
                .map((tile) => tile.value),
            [false, false, false],
          );
          expect(find.bySemanticsLabel('Computer for Player 1'), findsNothing);
          expect(
            find.bySemanticsLabel('Computer for Player 2'),
            findsOneWidget,
          );

          semantics.dispose();
        },
      );

      testWidgets(
        'starts a computer with its typed name, or else the default name',
        (tester) async {
          final starts = await pumpSetupScreen(tester);
          await tester.tap(find.text('3'));
          await tester.pump();
          await tester.enterText(nameFieldOf(2), 'Robo');
          await tapAiSwitch(tester, 2);
          await tapAiSwitch(tester, 3);
          await tapStart(tester);

          expect(starts, [
            ['Player 1', 'Robo', 'Player 3'],
          ]);
        },
      );

      testWidgets(
        'keeps the computer switches when the number of players changes',
        (tester) async {
          await pumpSetupScreen(tester);
          await tester.tap(find.text('3'));
          await tester.pump();
          await tapAiSwitch(tester, 3);
          await tester.ensureVisible(find.text('2'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('2'));
          await tester.pump();
          await tester.tap(find.text('3'));
          await tester.pump();
          await tapStart(tester);

          expect(startedPlayers.single.map((player) => player.isAi), [
            false,
            false,
            true,
          ]);
        },
      );

      testWidgets(
        'starts a person once their computer switch is turned off again',
        (tester) async {
          await pumpSetupScreen(tester);
          await tapAiSwitch(tester, 2);
          await tapAiSwitch(tester, 2);
          await tapStart(tester);

          expect(startedPlayers.single.map((player) => player.isAi), [
            false,
            false,
          ]);
        },
      );

      testWidgets(
        'starts with new players each time, marking the computers',
        (tester) async {
          await pumpSetupScreen(tester);
          await tapAiSwitch(tester, 2);
          await tapStart(tester);
          await tapStart(tester);

          expect(startedPlayers.first.map((player) => player.isAi), [
            false,
            true,
          ]);
          expect(startedPlayers.last[0], isNot(same(startedPlayers.first[0])));
          expect(startedPlayers.last[1], isNot(same(startedPlayers.first[1])));
        },
      );

      testWidgets(
        'asks whether the players have their own card images as a header',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(
            tester.getSemantics(
              find.text('Do you have your own card images?'),
            ),
            matchesSemantics(
              label: 'Do you have your own card images?',
              isHeader: true,
            ),
          );
        },
      );

      testWidgets(
        'lets the players choose their own card images',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));

          expect(find.byType(CardImagesButton), findsOneWidget);
        },
      );

      testWidgets(
        'keeps its content clear of the system bars and display cutouts',
        (tester) async {
          // A window short enough to scroll, with insets on every side.
          tester.view
            ..physicalSize = const Size(480, 320)
            ..devicePixelRatio = 1
            ..padding = const FakeViewPadding(
              left: 48,
              top: 48,
              right: 48,
              bottom: 48,
            );
          addTearDown(tester.view.reset);

          await pumpSetupScreen(tester);

          final content = tester.getRect(find.byType(SingleChildScrollView));

          expect(content.left, greaterThanOrEqualTo(48));
          expect(content.top, greaterThanOrEqualTo(48));
          expect(content.right, lessThanOrEqualTo(480 - 48));
          expect(content.bottom, lessThanOrEqualTo(320 - 48));
        },
      );
    },
  );
}
