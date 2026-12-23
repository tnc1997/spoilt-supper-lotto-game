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
/// A computer player's name is followed by a robot icon.
///
/// Each row is read by a screen reader as one sentence, e.g. "Sam, 3 of 5,
/// needs a vegetable, a drink", with ", computer" after a computer player's
/// name. It isn't a live region, since whoever shows whose turn it is
/// announces each card played.
class PlateSummaries extends StatelessWidget {
  /// Shows the summary of each other player's plate.
  const PlateSummaries({super.key});

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context).game;
    final players = game.players;
    final textStyle = Theme.of(context).textTheme.bodyMedium;

    Widget summary(engine.Player player) {
      final plate = game.plateOf(player);
      final needed = [
        for (final category in Plate.categories)
          if (!plate.isFilled(category)) 'a ${category.label.toLowerCase()}',
      ];
      final count = Plate.categories.length - needed.length;
      final total = Plate.categories.length;

      return Semantics(
        container: true,
        label: [
          player.name,
          if (player.isAi) 'computer',
          '$count of $total',
          if (needed.isNotEmpty) 'needs ${needed.join(', ')}',
        ].join(', '),
        child: ExcludeSemantics(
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
              if (player.isAi) const Icon(Icons.smart_toy_outlined, size: 20),
              Text('$count/$total', style: textStyle),
              for (final category in Plate.categories)
                Icon(
                  plate.isFilled(category)
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  size: 20,
                  color: category.darkColor,
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        for (var i = 1; i < players.length; i++)
          summary(players[(game.currentPlayerIndex + i) % players.length]),
      ],
    );
  }
}
