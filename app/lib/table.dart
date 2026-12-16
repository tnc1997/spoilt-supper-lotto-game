import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;

import 'discard_pile.dart';
import 'draw_pile.dart';
import 'drawn_card.dart';
import 'game_scope.dart';
import 'plate.dart';

/// Shows the table of the game in the closest [GameScope]: [player]'s
/// plate, with the draw pile, the discard pile and the drawn card in a row
/// below it, or above it on a narrow screen.
class Table extends StatelessWidget {
  /// The player whose plate is shown.
  final engine.Player player;

  /// The key of the plate, so that the drawn card can find its slot on it.
  final GlobalKey plateKey;

  /// The key of the discard pile's top card, so that the drawn card can
  /// find where to go when it's discarded.
  final GlobalKey discardPileKey;

  /// Whether the plate is laid out like a place setting, in two rows, to
  /// fit a narrow screen, with the piles and the drawn card above it, so
  /// that they're in view without scrolling.
  final bool isCompact;

  /// Shows [player]'s plate, with [plateKey], above the piles and the drawn
  /// card, with the discard pile's top card shown with [discardPileKey], or
  /// below them, laid out like a place setting, if [isCompact].
  const Table({
    super.key,
    required this.player,
    required this.plateKey,
    required this.discardPileKey,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 24,
      // Flips the column, rather than reordering its children, so that the
      // drawn card is still painted over the plate as it moves to its slot.
      verticalDirection:
          isCompact ? VerticalDirection.up : VerticalDirection.down,
      children: [
        Plate(key: plateKey, player: player, isCompact: isCompact),
        // Lines up the cards' tops, rather than centring them, so that the
        // piles' count labels hang below and don't push the drawn card down.
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            const DrawPile(),
            DiscardPile(cardKey: discardPileKey),
            DrawnCard(plateKey: plateKey, discardPileKey: discardPileKey),
          ],
        ),
      ],
    );
  }
}
