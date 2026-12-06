import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/player_count_selector.dart';

void main() {
  group(
    'PlayerCountSelector',
    () {
      /// Shows a [PlayerCountSelector] with [playerCount] chosen, calling
      /// [onChanged].
      Future<void> pumpSelector(
        WidgetTester tester, {
        int playerCount = 2,
        ValueChanged<int>? onChanged,
      }) {
        return tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PlayerCountSelector(
                playerCount: playerCount,
                onChanged: onChanged,
              ),
            ),
          ),
        );
      }

      /// Returns the segmented button of the selector on screen.
      SegmentedButton<int> segmentedButtonOf(WidgetTester tester) {
        return tester.widget<SegmentedButton<int>>(
          find.byType(SegmentedButton<int>),
        );
      }

      testWidgets(
        'offers 2, 3, and 4 players',
        (tester) async {
          await pumpSelector(tester);

          expect(
            segmentedButtonOf(tester).segments.map((segment) => segment.value),
            [2, 3, 4],
          );
        },
      );

      testWidgets(
        'shows the chosen number of players as selected',
        (tester) async {
          await pumpSelector(tester, playerCount: 3);

          expect(segmentedButtonOf(tester).selected, {3});
        },
      );

      testWidgets(
        'fills the chosen number of players with at least 3:1 contrast',
        (tester) async {
          await pumpSelector(tester, playerCount: 3, onChanged: (_) {});

          /// Returns the fill of the option labelled [label], or the colour
          /// of the surface behind it if it has no fill of its own.
          Color fillOf(String label) {
            final material = tester.widget<Material>(
              find
                  .ancestor(
                      of: find.text(label), matching: find.byType(Material))
                  .first,
            );
            final color = material.color;

            return color == null || color.a == 0
                ? Theme.of(tester.element(find.text(label))).colorScheme.surface
                : color;
          }

          /// Returns the contrast ratio between [a] and [b].
          double contrast(Color a, Color b) {
            final luminances = [a.computeLuminance(), b.computeLuminance()]
              ..sort();

            return (luminances.last + 0.05) / (luminances.first + 0.05);
          }

          final selected = fillOf('3 players');

          for (final label in ['2 players', '4 players']) {
            expect(contrast(selected, fillOf(label)), greaterThanOrEqualTo(3));
          }
        },
      );

      testWidgets(
        'calls onChanged with the number of players chosen',
        (tester) async {
          int? chosen;

          await pumpSelector(tester, onChanged: (count) => chosen = count);
          await tester.tap(find.text('4 players'));

          expect(chosen, 4);
        },
      );

      testWidgets(
        'disables every option without onChanged',
        (tester) async {
          await pumpSelector(tester);

          for (final count in [2, 3, 4]) {
            expect(
              tester.getSemantics(find.text('$count players')),
              isSemantics(isEnabled: false),
            );
          }
        },
      );

      testWidgets(
        'keeps every option the same height when one is selected',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await pumpSelector(tester);

          final heights = [2, 3, 4].map(
            (count) => tester.getSize(find.text('$count players')).height,
          );

          expect(heights.toSet(), hasLength(1));
        },
      );
    },
  );
}
