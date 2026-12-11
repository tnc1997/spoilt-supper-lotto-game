import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

/// The colour that represents each [engine.Category] throughout the UI, e.g. on
/// placeholder cards and plate slots.
extension CategoryColor on engine.Category {
  /// The base colour for this category, chosen to hint at the food.
  Color get color => switch (this) {
        engine.Category.dessert => Colors.pink,
        engine.Category.vegetable => Colors.green,
        engine.Category.main => Colors.purple,
        engine.Category.carbohydrate => Colors.yellow,
        engine.Category.drink => Colors.blue,
      };

  /// A light shade of [color], e.g. for the background of a standard
  /// placeholder card.
  Color get lightColor => _shade(lightness: 0.8);

  /// A dark shade of [color], e.g. for icons on a light surface, which
  /// stands out against it for every category, unlike [color] itself, e.g.
  /// yellow.
  Color get darkColor => _shade(lightness: 0.2);

  /// The version of [lightColor] for Spoilt cards, muted to 60% of its
  /// saturation, e.g. for the background of a Spoilt placeholder card.
  Color get spoiltLightColor => _shade(lightness: 0.8, muted: true);

  /// The version of [darkColor] for Spoilt cards, muted to 60% of its
  /// saturation, e.g. for the text on a Spoilt placeholder card.
  Color get spoiltDarkColor => _shade(lightness: 0.2, muted: true);

  /// The shade of [color] at [lightness], with 60% of its saturation if
  /// [muted].
  Color _shade({required double lightness, bool muted = false}) {
    var shade = HSLColor.fromColor(color);
    if (muted) {
      shade = shade.withSaturation(shade.saturation * 0.6);
    }

    return shade.withLightness(lightness).toColor();
  }
}
