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
      Future<void> tapComputerSwitch(WidgetTester tester, int number) async {
        final computerSwitch = find.byType(SwitchListTile).at(number - 2);

        await tester.ensureVisible(computerSwitch);
        await tester.pumpAndSettle();
        await tester.tap(computerSwitch);
        await tester.pump();
      }

      /// Finds [text] in the name field of the player numbered [number].
      Finder textInNameFieldOf(int number, String text) {
        return find.descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is PlayerNameField && widget.number == number,
          ),
          matching: find.text(text),
        );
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
        'moves to the next field from every name field but the last',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('3'));
          await tester.pump();

          expect(
            tester
                .widgetList<PlayerNameField>(find.byType(PlayerNameField))
                .map((field) => field.textInputAction),
            [
              TextInputAction.next,
              TextInputAction.next,
              TextInputAction.done,
            ],
          );
        },
      );

      testWidgets(
        "moves from a name field to the next person's, past the switches",
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.tap(find.text('4'));
          await tester.pump();
          await tapComputerSwitch(tester, 3);
          await tester.showKeyboard(nameFieldOf(2));
          await tester.testTextInput.receiveAction(TextInputAction.next);
          await tester.pumpAndSettle();

          expect(
            tester
                .widget<EditableText>(
                  find.descendant(
                    of: nameFieldOf(4),
                    matching: find.byType(EditableText),
                  ),
                )
                .focusNode
                .hasFocus,
            isTrue,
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
        'numbers the computers in seat order among themselves',
        (tester) async {
          final starts = await pumpSetupScreen(tester);
          await tester.tap(find.text('4'));
          await tester.pump();
          await tapComputerSwitch(tester, 4);

          expect(textInNameFieldOf(4, 'Computer 1'), findsOneWidget);

          await tapComputerSwitch(tester, 2);

          expect(textInNameFieldOf(2, 'Computer 1'), findsOneWidget);
          expect(textInNameFieldOf(4, 'Computer 2'), findsOneWidget);

          await tapStart(tester);

          expect(starts, [
            ['Player 1', 'Computer 1', 'Player 3', 'Computer 2'],
          ]);
        },
      );

      testWidgets(
        'brings back the typed name when the computer switch is turned off',
        (tester) async {
          await tester.pumpWidget(const MaterialApp(home: SetupScreen()));
          await tester.enterText(nameFieldOf(2), 'Sam');
          await tapComputerSwitch(tester, 2);

          expect(textInNameFieldOf(2, 'Sam'), findsNothing);

          await tapComputerSwitch(tester, 2);

          expect(textInNameFieldOf(2, 'Sam'), findsOneWidget);
        },
      );

      testWidgets(
        "asks only the person who types a computer's name to change it",
        (tester) async {
          await pumpSetupScreen(tester);
          await tapComputerSwitch(tester, 2);
          await tester.enterText(nameFieldOf(1), 'computer 1');
          await tester.pump();

          expect(nameErrorsOf(tester), [
            'Another player is called Computer 1. '
                'Add an initial to tell them apart.',
            null,
          ]);
          expect(isStartEnabledOf(tester), isFalse);
        },
      );

      testWidgets(
        'starts with new players each time, marking the computers',
        (tester) async {
          await pumpSetupScreen(tester);
          await tapComputerSwitch(tester, 2);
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
    },
  );
}
