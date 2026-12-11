import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/category_color.dart';

void main() {
  group(
    'CategoryColor',
    () {
      test(
        'gives every category a different colour',
        () {
          final colors = {
            for (final category in engine.Category.values) category.color,
          };

          expect(colors, hasLength(engine.Category.values.length));
        },
      );

      /// Expects [shade] to be [category]'s colour at [lightness], with
      /// [saturation] times its saturation.
      void expectShade(
        Color shade,
        engine.Category category, {
        required double lightness,
        double saturation = 1,
      }) {
        final base = HSLColor.fromColor(category.color);
        final actual = HSLColor.fromColor(shade);

        // Allows for rounding each channel to a whole number.
        expect(actual.hue, closeTo(base.hue, 2));
        expect(actual.saturation, closeTo(base.saturation * saturation, 0.02));
        expect(actual.lightness, closeTo(lightness, 0.01));
      }

      for (final category in engine.Category.values) {
        test(
          'gives $category a light shade of its colour',
          () {
            expectShade(category.lightColor, category, lightness: 0.8);
          },
        );

        test(
          'gives $category a dark shade of its colour',
          () {
            expectShade(category.darkColor, category, lightness: 0.2);
          },
        );

        test(
          'gives $category a light shade of its colour for Spoilt cards',
          () {
            expectShade(
              category.spoiltLightColor,
              category,
              lightness: 0.8,
              saturation: 0.6,
            );
          },
        );

        test(
          'gives $category a dark shade of its colour for Spoilt cards',
          () {
            expectShade(
              category.spoiltDarkColor,
              category,
              lightness: 0.2,
              saturation: 0.6,
            );
          },
        );
      }
    },
  );
}
