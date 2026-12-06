import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;

import 'discard_pile.dart';
import 'draw_pile.dart';
import 'drawn_card.dart';
import 'game_scope.dart';
import 'plate.dart';

/// Shows the table of the game in the closest [GameScope]: [player]'s
/// plate, with the draw pile, the discard pile and the drawn card in a row
/// below it.
class Table extends StatelessWidget {
  /// The player whose plate is shown.
  final engine.Player player;

  /// The key of the plate, so that the drawn card can find its slot on it.
  final GlobalKey plateKey;

  /// The key of the discard pile's top card, so that the drawn card can
  /// find where to go when it's discarded.
  final GlobalKey discardPileKey;

  /// The focus node of the draw pile, or `null` for it to have its own.
  final FocusNode? drawPileFocusNode;

  /// The focus node of the discard pile, or `null` for it to have its own.
  final FocusNode? discardPileFocusNode;

  /// Shows [player]'s plate, with [plateKey], above the piles and the drawn
  /// card, with the discard pile's top card shown with [discardPileKey],
  /// and the piles focused with [drawPileFocusNode] and
  /// [discardPileFocusNode].
  const Table({
    super.key,
    required this.player,
    required this.plateKey,
    required this.discardPileKey,
    this.drawPileFocusNode,
    this.discardPileFocusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 24,
      children: [
        Plate(key: plateKey, player: player),
        // Lines up the cards' tops, rather than centring them, so that the
        // piles' count labels hang below and don't push the drawn card down.
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            DrawPile(focusNode: drawPileFocusNode),
            DiscardPile(
              cardKey: discardPileKey,
              focusNode: discardPileFocusNode,
            ),
            DrawnCard(plateKey: plateKey, discardPileKey: discardPileKey),
          ],
        ),
      ],
    );
  }
}
