import 'package:material_ui/material_ui.dart';

import 'game_notifier.dart';
import 'game_scope.dart';

/// Offers the current player, from the closest [GameScope], a choice of how
/// to play the card they have drawn: to place it, replacing the card in its
/// slot on their plate, or to discard it.
///
/// The player only has a choice for a standard card whose slot is already
/// filled, until they choose to place or discard it, which starts it on its
/// way to their plate or the discard pile. The rest of the time, the
/// actions keep their space, hidden and disabled, so that nothing around
/// them moves when they show.
///
/// When they show, they're scrolled into view, if they're in a scrollable
/// that has scrolled them out of it, e.g. in a short window, so that the
/// player can see that the game is waiting for their choice.
class DrawnCardActions extends StatefulWidget {
  /// How long the actions take to scroll into view when they show.
  static const scrollDuration = Duration(milliseconds: 300);

  /// Shows the actions for the drawn card.
  const DrawnCardActions({super.key});

  @override
  State<DrawnCardActions> createState() => _DrawnCardActionsState();
}

/// The state of a [DrawnCardActions], remembering whether the player had a
/// choice, so that the actions are scrolled into view only when they show.
class _DrawnCardActionsState extends State<DrawnCardActions> {
  bool _hadChoice = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final hasChoice = _hasChoice(GameScope.of(context));

    if (hasChoice && !_hadChoice) {
      // Waits for the actions to be laid out, as they show.
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollIntoView());
    }

    _hadChoice = hasChoice;
  }

  @override
  Widget build(BuildContext context) {
    final notifier = GameScope.of(context);
    final hasChoice = _hasChoice(notifier);

    return Visibility(
      visible: hasChoice,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16,
        runSpacing: 8,
        children: [
          // Disabled while hidden, so that they can't be focused.
          FilledButton(
            onPressed: hasChoice
                ? () => notifier.startPlayingDrawnCard(DrawnCardPlay.place)
                : null,
            child: const Text('Place'),
          ),
          OutlinedButton(
            onPressed: hasChoice
                ? () => notifier.startPlayingDrawnCard(DrawnCardPlay.discard)
                : null,
            child: const Text('Discard'),
          ),
        ],
      ),
    );
  }

  /// Scrolls the actions into view, as little as is needed, so that as
  /// much as possible of the table above them stays in view.
  void _scrollIntoView() {
    if (!mounted) {
      return;
    }

    Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : DrawnCardActions.scrollDuration,
      curve: Curves.easeInOut,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  /// Whether the current player, in the game of [notifier], has a choice of
  /// how to play the card they have drawn.
  static bool _hasChoice(GameNotifier notifier) {
    final game = notifier.game;

    return game.canPlaceDrawnCard &&
        game.canDiscardDrawnCard &&
        notifier.drawnCardPlay == null;
  }
}
