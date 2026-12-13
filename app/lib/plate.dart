import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Card;

import 'card.dart';
import 'card_aspect_ratio.dart';
import 'category_label.dart';
import 'empty_slot.dart';
import 'game_scope.dart';
import 'plate_aspect_ratio.dart';

/// Shows a [player]'s place-setting board, from the closest [GameScope],
/// with a slot for each category that shows the card in it, or that the
/// slot is empty.
///
/// Like the physical board, the slots sit edge to edge in one row, split by
/// thin dividers: the dessert, the vegetable, the main, the carbohydrate and
/// the drink, so that the main is in the middle with its two sides either
/// side of it. The row runs the full width of a plain board, centred from
/// top to bottom, in the physical board's shape, [plateAspectRatio].
///
/// On a screen narrower than [compactWidth], e.g. a phone held upright, the
/// slots are instead laid out like a place setting, filling a board edge to
/// edge: the vegetable, the main and the carbohydrate in a row, with the
/// dessert above the vegetable and the drink above the carbohydrate, so
/// that the cards aren't shrunk until they're unreadable.
class Plate extends StatelessWidget {
  /// The width of the screen, Material's compact window width, below which
  /// the slots are laid out like a place setting, in logical pixels.
  static const compactWidth = 600.0;

  /// The width of the dividers between neighbouring slots, in logical
  /// pixels.
  static const _dividerWidth = 1.0;

  /// The categories of the slots, from left to right.
  static const categories = [
    engine.Category.dessert,
    engine.Category.vegetable,
    engine.Category.main,
    engine.Category.carbohydrate,
    engine.Category.drink,
  ];

  /// The player whose plate to show.
  final engine.Player player;

  /// The width of each slot, in logical pixels.
  final double cardWidth;

  /// Shows [player]'s plate, with each slot [cardWidth] logical pixels wide.
  const Plate({super.key, required this.player, this.cardWidth = 120});

  /// The height of each slot, in logical pixels.
  double get _cardHeight => cardWidth / cardAspectRatio;

  /// Returns whether the slots are laid out like a place setting, on a
  /// screen narrower than [compactWidth], in the [context] of the plate.
  static bool _isCompact(BuildContext context) {
    return MediaQuery.sizeOf(context).width < compactWidth;
  }

  /// The width of the plate, which the rows of slots run the full width
  /// of, laid out like a place setting if [compact], in logical pixels.
  double _width({required bool compact}) {
    final columns = compact ? 3 : categories.length;

    return columns * cardWidth + (columns - 1) * _dividerWidth;
  }

  /// The height of the plate, laid out like a place setting if [compact],
  /// in logical pixels.
  double _height({required bool compact}) {
    return compact
        ? 2 * _cardHeight + _dividerWidth
        : _width(compact: false) / plateAspectRatio;
  }

  /// Returns where the top left corner of the slot for [category] is, from
  /// the top left corner of the plate shown in [context], e.g. for a card to
  /// be moved into it.
  Offset slotOffsetOf(BuildContext context, engine.Category category) {
    if (!_isCompact(context)) {
      return Offset(
        categories.indexOf(category) * (cardWidth + _dividerWidth),
        (_height(compact: false) - _cardHeight) / 2,
      );
    }

    final column = switch (category) {
      engine.Category.dessert || engine.Category.vegetable => 0,
      engine.Category.main => 1,
      engine.Category.carbohydrate || engine.Category.drink => 2,
    };
    final isTop = category == engine.Category.dessert ||
        category == engine.Category.drink;

    return Offset(
      column * (cardWidth + _dividerWidth),
      isTop ? 0 : _cardHeight + _dividerWidth,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final plate = GameScope.of(context).game.plateOf(player);
    final compact = _isCompact(context);

    Widget slot(engine.Category category) {
      final card = plate[category];

      return SizedBox(
        width: cardWidth,
        child: card == null
            ? _EmptySlot(category: category)
            // Sits flat in its slot, like on the physical board, with no
            // shadow, so that neighbouring cards join up into one picture.
            : AspectRatio(
                aspectRatio: cardAspectRatio,
                child: Card(card: card),
              ),
      );
    }

    final divider = SizedBox(
      width: _dividerWidth,
      height: _cardHeight,
      child: ColoredBox(color: colorScheme.outlineVariant),
    );

    // Returns the slots for [rowCategories] in a row, split by dividers.
    Widget row(List<engine.Category> rowCategories) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, category) in rowCategories.indexed) ...[
            if (index > 0) divider,
            slot(category),
          ],
        ],
      );
    }

    return Semantics(
      container: true,
      label: "${player.name}'s plate",
      child: Container(
        width: _width(compact: compact),
        height: _height(compact: compact),
        color: colorScheme.surfaceContainer,
        alignment: Alignment.center,
        child: compact
            ? Column(
                spacing: _dividerWidth,
                children: [
                  // Puts the dessert and the drink at the corners, above
                  // the vegetable and the carbohydrate, leaving the board
                  // plain above the main.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      slot(engine.Category.dessert),
                      slot(engine.Category.drink),
                    ],
                  ),
                  row([
                    engine.Category.vegetable,
                    engine.Category.main,
                    engine.Category.carbohydrate,
                  ]),
                ],
              )
            : row(categories),
      ),
    );
  }
}

/// The empty slot for [category], labelled with the category.
class _EmptySlot extends StatelessWidget {
  final engine.Category category;

  const _EmptySlot({required this.category});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '${category.label}, empty',
      child: EmptySlot(label: category.label),
    );
  }
}
