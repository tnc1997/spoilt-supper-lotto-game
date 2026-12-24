import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;

import 'action_log.dart';
import 'drawn_card_actions.dart';
import 'game_notifier.dart';
import 'game_scope.dart';
import 'heading.dart';
import 'plate_summaries.dart';
import 'table.dart';

/// The screen for playing a new game between the players given,
/// which sets up the game and exposes it through a [GameScope]
/// to the widgets below it.
///
/// Once a player has won, it shows who has won with their completed plate,
/// as the table was left, and offers to play again.
///
/// Until then, going back, e.g. with the app bar's back button or Android's
/// back gesture, asks "Leave this game?" first, since a game that has been
/// left can't be resumed. Computer players carry on playing behind the
/// dialog. Calling [Navigator.pop], as [onPlayAgain] may, doesn't ask.
class GameScreen extends StatefulWidget {
  /// How long a computer player waits before each draw, and each choice of
  /// how to play the drawn card, so that people can follow its turn.
  static const aiDelay = Duration(seconds: 1);

  /// The players, in turn order.
  final List<engine.Player> players;

  /// The source of randomness for shuffling the deck, or `null` for a
  /// different game each time.
  final Random? random;

  /// Called when the play again button, shown once a player has won, is
  /// pressed, or `null` to disable it.
  final VoidCallback? onPlayAgain;

  /// Shows a new game between [players], in turn order, with the deck
  /// shuffled by [random], calling [onPlayAgain] when the play again button
  /// is pressed once a player has won.
  const GameScreen({
    super.key,
    required this.players,
    this.random,
    this.onPlayAgain,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// The state of a [GameScreen], owning the game being played.
class _GameScreenState extends State<GameScreen> {
  /// The smallest height of the body, below which it scrolls rather than
  /// shrinking the table further: the height at which, at 100% text size,
  /// in a wide window, with 4 players, the table's cards are 90 logical
  /// pixels wide, and a placeholder card's name, 14 logical pixels on a card
  /// 100 wide, 12.6.
  ///
  /// It includes the summary of the other players' plates with 4 players,
  /// 76 logical pixels, and the 24 between it and the action log, so that
  /// the cards are at least as big with fewer players.
  static const _minimumBodyHeight = 845.0;

  /// The smallest height of the table, without the count below the piles,
  /// [_pileCountHeight], which grows with the text size: together, the
  /// height at which its cards are 90 logical pixels wide, as at
  /// [_minimumBodyHeight].
  static const _minimumTableHeight = 465.0;

  /// The height of the count below the piles at 100% text size.
  static const _pileCountHeight = 20.0;

  /// The width of the body, Material's compact window width, below which
  /// the plate is laid out like a place setting, in two rows, rather than
  /// in one row, so that its cards aren't shrunk until they're unreadable.
  static const _compactWidth = 600.0;

  /// The padding around the body.
  static const _padding = EdgeInsets.all(24);

  late final GameNotifier _notifier;

  /// The key of the plate, so that the drawn card can find its slot on it.
  final _plateKey = GlobalKey();

  /// The key of the discard pile's top card, so that the drawn card can
  /// find where to go when it's discarded.
  final _discardPileKey = GlobalKey();

  /// Runs out when a computer player is due to make its next move.
  Timer? _aiTimer;

  /// Whether it was a computer player's turn after the last move, and so
  /// whether a computer player is making the next one.
  late bool _isAiTurn;

  @override
  void initState() {
    super.initState();

    _notifier = GameNotifier(
      engine.GameController.start(widget.players, random: widget.random),
    )
      ..addListener(_unfocus)
      ..addListener(_scheduleAiMove);

    _isAiTurn = _notifier.game.currentPlayer.isAi;
    _scheduleAiMove();
  }

  @override
  void dispose() {
    _aiTimer?.cancel();
    _notifier.dispose();
    super.dispose();
  }

  /// Takes keyboard focus off the screen's controls when a person makes a
  /// move, leaving nothing on the screen with it, so that the next Tab starts
  /// from the top of the screen.
  ///
  /// Otherwise, the control the player has just used would be disabled
  /// with focus on it, and focus would fall back to the app bar's back
  /// button, which a second press of Enter would then press.
  void _unfocus() {
    // A computer player uses no controls, so leaves focus where it is,
    // including on the move that hands the turn to a person.
    final wasAiMove = _isAiTurn;
    _isAiTurn = _notifier.game.currentPlayer.isAi;

    if (wasAiMove) {
      return;
    }

    // Unfocuses the screen's focused control, if any, rather than the
    // primary focus, which after an earlier move is the screen's scope,
    // and unfocusing that would move focus out of the screen.
    FocusScope.of(context).focusedChild?.unfocus();
  }

  /// Makes a computer player's next move after [GameScreen.aiDelay],
  /// if it's a computer player's turn.
  void _scheduleAiMove() {
    final game = _notifier.game;

    _aiTimer?.cancel();

    if (!game.isGameOver && game.currentPlayer.isAi) {
      _aiTimer = Timer(GameScreen.aiDelay, _makeAiMove);
    }
  }

  /// Asks whether to leave the game when going back has been blocked, leaving
  /// it only if the player chooses to.
  ///
  /// Does nothing if [didPop] is `true`, the screen already being left.
  ///
  /// The dialog closes by itself if a computer player wins behind it, so
  /// that it doesn't cover the winner.
  Future<void> _confirmLeave(bool didPop, Object? result) async {
    if (didPop) {
      return;
    }

    final navigator = Navigator.of(context);

    void closeOnceWon() {
      if (_notifier.game.isGameOver) {
        // Removed first, so that it can't pop the game screen too.
        _notifier.removeListener(closeOnceWon);
        navigator.pop();
      }
    }

    _notifier.addListener(closeOnceWon);

    // Completes with null if the dialog is dismissed, e.g. by going back.
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Leave this game?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep playing'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Leave'),
            ),
          ],
        );
      },
    );

    _notifier.removeListener(closeOnceWon);

    if (leave == true && mounted) {
      // Unlike going back, isn't blocked by the PopScope.
      Navigator.of(context).pop();
    }
  }

  /// Draws a card for the computer player, or chooses how to play the one it
  /// has drawn.
  ///
  /// A card that can only be played one way is left to the `DrawnCard`,
  /// which plays it for any player.
  void _makeAiMove() {
    const strategy = engine.AiStrategy();
    final game = _notifier.game;

    if (game.drawnCard == null) {
      // The strategy is only asked when there's a choice of pile.
      final pile = !game.canDrawFromDiscardPile
          ? engine.Pile.draw
          : !game.canDrawFromDrawPile
              ? engine.Pile.discard
              : strategy.choosePile(game);

      switch (pile) {
        case engine.Pile.draw:
          _notifier.drawFromDrawPile();
        case engine.Pile.discard:
          _notifier.drawFromDiscardPile();
      }
    } else if (game.canPlaceDrawnCard && game.canDiscardDrawnCard) {
      _notifier.startPlayingDrawnCard(
        strategy.shouldPlaceDrawnCard(game)
            ? DrawnCardPlay.place
            : DrawnCardPlay.discard,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScope(
      notifier: _notifier,
      // Rebuilds after each move, so that going back stops asking once a
      // player has won.
      child: ListenableBuilder(
        listenable: _notifier,
        builder: (context, child) {
          return PopScope(
            canPop: _notifier.game.isGameOver,
            onPopInvokedWithResult: _confirmLeave,
            child: child!,
          );
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Local game')),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final notifier = GameScope.of(context);
              final game = notifier.game;
              final player = game.currentPlayer;
              final lastPlayedCard = notifier.playedCards.lastOrNull;

              // Scrolls the body when it's shorter than its minimum height,
              // e.g. when the browser is zoomed in, or than its content, e.g.
              // when the text is large, rather than shrinking the table until
              // it's unreadable or overflowing.
              return SingleChildScrollView(
                // Starts a new scroll view, at the top, for each turn, so that
                // the heading saying whose turn it is is in view, rather than
                // the body staying where the last player left it.
                key: ValueKey(game.currentPlayerIndex),
                padding: _padding,
                // Takes the full width of the body, whose width is loose, so
                // that the column's children are centred in the window, rather
                // than the column shrinking to its widest child at the window's
                // left.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: double.infinity,
                    minHeight: max(constraints.maxHeight, _minimumBodyHeight) -
                        _padding.vertical,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      spacing: 24,
                      children: [
                        // Announces each card played, then whose turn it is, or
                        // who has won, to a screen reader, in one live region,
                        // since a screen reader may only hear the last of two live
                        // regions that change at once. The card played is part of
                        // the heading, for the same reason.
                        Semantics(
                          liveRegion: true,
                          label: lastPlayedCard == null
                              ? null
                              : '${lastPlayedCard.description}.',
                          child: Heading(
                            game.isGameOver
                                ? '${player.name} wins!'
                                : "${player.name}'s turn",
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        const ActionLog(),
                        // Keeps the summary full size, outside the table, so
                        // that it stays readable as the table shrinks. The plate
                        // shown changes in the same move as the turn, once the
                        // drawn card has landed, so a player's row only changes
                        // after their card is seen on their plate.
                        const PlateSummaries(),
                        // Scales the plate and piles together to fill the space
                        // left, growing them on large screens and shrinking them,
                        // rather than overflowing, on small ones, so that the
                        // piles' cards stay the size of the plate's.
                        Expanded(
                          // Only the least height that the table asks for, since
                          // it's expanded to fill the space left.
                          child: SizedBox(
                            height: _minimumTableHeight +
                                MediaQuery.textScalerOf(context)
                                    .scale(_pileCountHeight),
                            child: FittedBox(
                              child: Table(
                                player: player,
                                plateKey: _plateKey,
                                discardPileKey: _discardPileKey,
                                isCompact: constraints.maxWidth < _compactWidth,
                              ),
                            ),
                          ),
                        ),
                        // Keeps the drawn card's actions, or once a player has
                        // won the play again button, full size, below the table,
                        // so that they're easy to tap.
                        if (game.isGameOver)
                          FilledButton(
                            onPressed: widget.onPlayAgain,
                            child: const Text('Play again'),
                          )
                        else
                          const DrawnCardActions(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
