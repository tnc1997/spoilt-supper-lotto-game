import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/home_screen.dart';

void main() {
  group(
    'HomeScreen',
    () {
      const displayLarge = TextStyle(fontFamily: 'Caprasimo');

      /// Shows a [HomeScreen] calling [onPlay], with a text theme whose
      /// `displayLarge` style is [displayLarge].
      Future<void> pumpHomeScreen(
        WidgetTester tester, {
        VoidCallback? onPlay,
      }) {
        return tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              textTheme: const TextTheme(displayLarge: displayLarge),
            ),
            home: HomeScreen(onPlay: onPlay),
          ),
        );
      }

      testWidgets(
        'shows the title of the game',
        (tester) async {
          await pumpHomeScreen(tester);

          expect(find.text('Spoilt Supper'), findsOneWidget);
        },
      );

      testWidgets(
        'shows the title in the displayLarge text style',
        (tester) async {
          await pumpHomeScreen(tester);

          final title = tester.widget<Text>(find.text('Spoilt Supper'));

          expect(title.style?.fontFamily, displayLarge.fontFamily);
        },
      );

      testWidgets(
        'marks the title as a header',
        (tester) async {
          await pumpHomeScreen(tester);

          expect(
            tester.getSemantics(find.text('Spoilt Supper')),
            matchesSemantics(label: 'Spoilt Supper', isHeader: true),
          );
        },
      );

      testWidgets(
        'marks the play button as a button labelled Play',
        (tester) async {
          await pumpHomeScreen(tester, onPlay: () {});

          expect(
            tester.getSemantics(find.widgetWithText(FilledButton, 'Play')),
            isSemantics(
              label: 'Play',
              isButton: true,
              isEnabled: true,
              hasTapAction: true,
            ),
          );
        },
      );

      testWidgets(
        'calls onPlay when the play button is pressed',
        (tester) async {
          var played = false;

          await pumpHomeScreen(tester, onPlay: () => played = true);
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));

          expect(played, isTrue);
        },
      );

      testWidgets(
        'disables the play button without onPlay',
        (tester) async {
          await pumpHomeScreen(tester);

          final button = tester.widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Play'),
          );

          expect(button.enabled, isFalse);
        },
      );

      testWidgets(
        'opens the licences page when the licences button is pressed',
        (tester) async {
          await pumpHomeScreen(tester);
          await tester.tap(find.widgetWithText(TextButton, 'Licences'));
          await tester.pumpAndSettle();

          expect(find.byType(LicensePage), findsOneWidget);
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

          await pumpHomeScreen(tester);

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
