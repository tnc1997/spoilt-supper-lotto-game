import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/player_name_field.dart';

void main() {
  group(
    'PlayerNameField',
    () {
      /// Shows a [PlayerNameField] for the player numbered [number],
      /// doing [textInputAction] and showing [errorText], and returns its
      /// controller.
      Future<TextEditingController> pumpField(
        WidgetTester tester, {
        int number = 1,
        TextInputAction textInputAction = TextInputAction.next,
        String? errorText,
        bool announceError = true,
      }) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayerNameField(
                number: number,
                controller: controller,
                textInputAction: textInputAction,
                errorText: errorText,
                announceError: announceError,
              ),
            ),
          ),
        );

        return controller;
      }

      /// Returns the text field of the name field on screen.
      TextField textFieldOf(WidgetTester tester) {
        return tester.widget<TextField>(find.byType(TextField));
      }

      group(
        'defaultNameOf',
        () {
          test(
            'names the player by their number',
            () {
              expect(PlayerNameField.defaultNameOf(1), 'Player 1');
              expect(PlayerNameField.defaultNameOf(4), 'Player 4');
            },
          );
        },
      );

      group(
        'nameOf',
        () {
          test(
            'returns the name typed',
            () {
              expect(PlayerNameField.nameOf(1, 'Alex'), 'Alex');
            },
          );

          test(
            'trims whitespace around the name typed',
            () {
              expect(PlayerNameField.nameOf(1, '  Alex  '), 'Alex');
            },
          );

          test(
            'returns the default name when nothing is typed',
            () {
              expect(PlayerNameField.nameOf(2, ''), 'Player 2');
            },
          );

          test(
            'returns the default name when only whitespace is typed',
            () {
              expect(PlayerNameField.nameOf(3, '   '), 'Player 3');
            },
          );
        },
      );

      group(
        'isSameName',
        () {
          test(
            'matches the same name',
            () {
              expect(PlayerNameField.isSameName('Sam', 'Sam'), isTrue);
            },
          );

          test(
            'ignores differences in case',
            () {
              expect(PlayerNameField.isSameName('Sam', 'sAM'), isTrue);
            },
          );

          test(
            'tells different names apart',
            () {
              expect(PlayerNameField.isSameName('Sam', 'Sam B'), isFalse);
            },
          );
        },
      );

      testWidgets(
        'labels the field with the default name',
        (tester) async {
          await pumpField(tester, number: 2);

          expect(find.text('Player 2'), findsOneWidget);
        },
      );

      testWidgets(
        'says the name is optional',
        (tester) async {
          await pumpField(tester);

          expect(find.text('Optional'), findsOneWidget);
        },
      );

      testWidgets(
        'puts the name typed in the controller',
        (tester) async {
          final controller = await pumpField(tester);
          await tester.enterText(find.byType(TextField), 'Alex');

          expect(controller.text, 'Alex');
        },
      );

      testWidgets(
        'limits the name to maxLength characters',
        (tester) async {
          final controller = await pumpField(tester);
          await tester.enterText(
            find.byType(TextField),
            'A' * (PlayerNameField.maxLength + 5),
          );

          expect(controller.text, hasLength(PlayerNameField.maxLength));
        },
      );

      testWidgets(
        'moves to the next field from the keyboard by default',
        (tester) async {
          await pumpField(tester);

          expect(textFieldOf(tester).textInputAction, TextInputAction.next);
        },
      );

      testWidgets(
        'does the keyboard action given',
        (tester) async {
          await pumpField(tester, textInputAction: TextInputAction.done);

          expect(textFieldOf(tester).textInputAction, TextInputAction.done);
        },
      );

      testWidgets(
        'shows the error given instead of saying the name is optional',
        (tester) async {
          await pumpField(tester, errorText: 'Another player is called Sam.');

          expect(find.text('Another player is called Sam.'), findsOneWidget);
          expect(find.text('Optional'), findsNothing);
        },
      );

      testWidgets(
        'announces the error as it appears',
        (tester) async {
          await pumpField(tester, errorText: 'Another player is called Sam.');

          expect(
            tester.getSemantics(find.text('Another player is called Sam.')),
            isSemantics(
              label: 'Another player is called Sam.',
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        "doesn't announce the error when told not to",
        (tester) async {
          await pumpField(
            tester,
            errorText: 'Another player is called Sam.',
            announceError: false,
          );

          expect(
            tester.getSemantics(find.text('Another player is called Sam.')),
            isSemantics(
              label: 'Another player is called Sam.',
              isLiveRegion: false,
            ),
          );
        },
      );

      testWidgets(
        'marks the field as invalid while it shows an error',
        (tester) async {
          await pumpField(tester, errorText: 'Another player is called Sam.');

          expect(
            tester.getSemantics(find.byType(EditableText)),
            isSemantics(
              isTextField: true,
              validationResult: SemanticsValidationResult.invalid,
            ),
          );
        },
      );

      testWidgets(
        'marks the field as valid without an error',
        (tester) async {
          await pumpField(tester);

          expect(
            tester.getSemantics(find.byType(EditableText)),
            isSemantics(
              isTextField: true,
              validationResult: SemanticsValidationResult.valid,
            ),
          );
        },
      );

      testWidgets(
        'reads the error once when the field is reached',
        (tester) async {
          await pumpField(tester, errorText: 'Another player is called Sam.');

          expect(
            find.bySemanticsLabel('Another player is called Sam.'),
            findsOneWidget,
          );
          expect(
            tester.getSemantics(find.byType(EditableText)),
            isSemantics(label: 'Player 1', hint: '', isTextField: true),
          );
        },
      );

      testWidgets(
        "doesn't announce the characters remaining while typing",
        (tester) async {
          await pumpField(tester);
          await tester.showKeyboard(find.byType(TextField));
          await tester.enterText(find.byType(TextField), 'Alex');
          await tester.pump();

          expect(
            find.bySemanticsLabel(RegExp('characters? remaining')),
            findsNothing,
          );
          expect(
            find.semantics.byPredicate(
              (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
            ),
            findsNothing,
          );
        },
      );
    },
  );
}
