import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

import 'category_color.dart';
import 'category_label.dart';
import 'game_scope.dart';
import 'plate.dart';

/// Shows a compact, read-only summary of the plate of each player, in the
/// game in the closest [GameScope], other than the current player, whose
/// plate the table shows: a row with the player's name, how many food
/// cards are on the plate, and an icon for each slot, in the plate's order.
///
/// The rows line up on their right edges, so that each slot's icons line
/// up in a column, e.g. to see at a glance who needs a drink.
///
/// The rows are in turn order, starting with the next player, whose needs
/// matter most when deciding whether to discard.
///
/// A slot with a food card is shown ticked, and an empty slot, or one with
/// a Spoilt card, unticked, so that a slot is filled exactly when it
/// counts towards a full plate.
///
/// Each row is read by a screen reader as one sentence, e.g. "Sam, 3 of 5,
/// needs a vegetable and a drink". It isn't a live region, since whoever
/// shows whose turn it is announces each card played.
class PlateSummaries extends StatelessWidget {
  /// The smallest height of each row, in logical pixels.
  static const rowHeight = 28.0;

  /// Shows the summary of each other player's plate.
  const PlateSummaries({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).game;
    final players = game.players;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 1; i < players.length; i++)
          _PlateSummary(
            player: players[(game.currentPlayerIndex + i) % players.length],
          ),
      ],
    );
  }
}

/// The summary of [player]'s plate.
class _PlateSummary extends StatelessWidget {
  final engine.Player player;

  const _PlateSummary({required this.player});

  @override
  Widget build(BuildContext context) {
    final plate = GameScope.of(context).game.plateOf(player);
    final textStyle = Theme.of(context).textTheme.bodyMedium;

    // Counts a slot as filled as [engine.Plate.isFull] does, so that the
    // summary and the win condition can't disagree.
    bool isFilled(engine.Category category) =>
        plate[category]?.type == engine.CardType.standard;

    final needed = [
      for (final category in Plate.categories)
        if (!isFilled(category)) 'a ${category.label.toLowerCase()}',
    ];
    final count = Plate.categories.length - needed.length;
    final total = Plate.categories.length;

    return Semantics(
      container: true,
      label: [
        '${player.name}, $count of $total',
        if (needed.isNotEmpty) 'needs ${_join(needed)}',
      ].join(', '),
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: PlateSummaries.rowHeight,
          ),
          // Only as wide as its content, with a long name cut short when
          // the row doesn't fit.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Flexible(
                child: Text(
                  player.name,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('$count/$total', style: textStyle),
              for (final category in Plate.categories)
                Icon(
                  isFilled(category)
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  size: 20,
                  // The category's dark shade, as on a placeholder card's
                  // text, which stands out against the surface, unlike the
                  // category's own colour, e.g. yellow.
                  color: HSLColor.fromColor(category.color)
                      .withLightness(0.2)
                      .toColor(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Joins [items] with commas and a final "and", e.g. `a, b and c`.
  static String _join(List<String> items) {
    if (items.length == 1) {
      return items.single;
    }

    return '${items.take(items.length - 1).join(', ')} and ${items.last}';
  }
}
