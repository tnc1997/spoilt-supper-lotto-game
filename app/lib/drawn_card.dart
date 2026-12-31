import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Card;

import 'card_aspect_ratio.dart';
import 'card_semantic_label.dart';
import 'flipping_card.dart';
import 'game_notifier.dart';
import 'game_scope.dart';
import 'moving_card.dart';
import 'plate.dart';
import 'spoilt_reveal.dart';

/// Shows the card the current player has drawn, from the closest
/// [GameScope], turning it over from face down to face up as it's drawn,
/// over [flipDuration]. A card drawn from the discard pile is shown face up
/// straight away, since it was already face up on the pile.
///
/// If the card can only be played one way, it's then held face up for
/// [holdDuration] before it's placed or discarded for the player. Otherwise
/// the player chooses with the `DrawnCardActions`.
///
/// Once the card is chosen to be played, with
/// [GameNotifier.startPlayingDrawnCard], it goes as a [MovingCard], over
/// [moveDuration], to its slot on the plate with [plateKey] or to the
/// discard pile with [discardPileKey], and is then placed or discarded, so
/// that the player sees where it went before their turn ends. If it's placed
/// for the player, the plate is scrolled into view as it goes.
///
/// A Spoilt card drawn from the draw pile is revealed with a
/// [SpoiltReveal] once it's face up. One from the discard pile isn't,
/// since it was already face up.
///
/// While no card has been drawn, it keeps its space on the table, empty,
/// so that nothing around it moves when a card is drawn.
class DrawnCard extends StatelessWidget {
  /// How long the card takes to turn face up.
  static const flipDuration = Duration(milliseconds: 400);

  /// How long the card stays face up before it's played for the player,
  /// when they have no choice.
  static const holdDuration = Duration(milliseconds: 600);

  /// How long the card takes to go to its slot on the plate or to the
  /// discard pile, once it's chosen to be played.
  static const moveDuration = Duration(milliseconds: 400);

  /// The width of the card, in logical pixels.
  final double cardWidth;

  /// The key of the [Plate] that the card is placed on, for finding the
  /// card's slot, or `null` to place the card where it is.
  ///
  /// The plate's slots should be [cardWidth] wide, so that the card fills
  /// its slot when it lands.
  final GlobalKey? plateKey;

  /// The key of the area that the discard pile's top card is shown in,
  /// which the card goes to when it's discarded, or `null` to discard the
  /// card where it is.
  ///
  /// The area should be [cardWidth] wide, so that the card covers the
  /// pile's top card when it lands.
  final GlobalKey? discardPileKey;

  /// Shows the drawn card, [cardWidth] logical pixels wide, placing it on
  /// the [Plate] with [plateKey], or discarding it to the discard pile with
  /// [discardPileKey].
  const DrawnCard({
    super.key,
    this.cardWidth = 120,
    this.plateKey,
    this.discardPileKey,
  });

  @override
  Widget build(BuildContext context) {
    final notifier = GameScope.of(context);
    final game = notifier.game;
    final card = game.drawnCard;
    // A card from the discard pile is already face up, so there's nothing
    // to turn over.
    final shouldFlip = !MediaQuery.disableAnimationsOf(context) &&
        game.drawnFrom != engine.Pile.discard;
    final isSpoiltReveal = card?.type == engine.CardType.spoilt &&
        game.drawnFrom == engine.Pile.draw;

    final size = Size(cardWidth, cardWidth / cardAspectRatio);

    return SizedBox.fromSize(
      size: size,
      child: card == null
          ? null
          // Starts again for each card drawn.
          : _FullLengthAnimationBuilder(
              key: ObjectKey(card),
              // Turns the card over, then holds it face up, or only holds
              // it if it's already face up or animations are disabled.
              duration: shouldFlip ? flipDuration + holdDuration : holdDuration,
              curve: Interval(
                0,
                flipDuration.inMicroseconds /
                    (flipDuration + holdDuration).inMicroseconds,
                curve: Curves.easeInOut,
              ),
              onEnd: () => _playIfNoChoice(context, notifier),
              builder: (context, value, child) {
                final progress = shouldFlip ? value : 1.0;
                final play = notifier.drawnCardPlay;

                if (play != null) {
                  final isPlacing = play == engine.DrawnCardPlay.place;
                  final plate = plateKey?.currentWidget;
                  final flippingCard =
                      FlippingCard(card: card, progress: progress);

                  return MovingCard(
                    // Leaves the card where it is if the plate isn't shown.
                    targetKey: isPlacing
                        ? (plate is Plate ? plateKey : null)
                        : discardPileKey,
                    targetOffset: isPlacing && plate is Plate
                        ? plate.slotOffsetOf(card.category)
                        : Offset.zero,
                    duration: moveDuration,
                    onEnd: isPlacing
                        ? notifier.placeDrawnCard
                        : notifier.discardDrawnCard,
                    // Isn't a live region, so that the card, already
                    // announced as it turned face up, isn't announced again
                    // as it starts to move.
                    child: Semantics(
                      container: true,
                      label: progress == 1
                          ? 'Drawn card, ${card.semanticLabel}'
                          : 'Drawn card',
                      // Keeps turning the card over on the way, if it was
                      // chosen to be played before it was face up, and
                      // keeps a revealed Spoilt card's callout, without
                      // shaking it again.
                      child: isSpoiltReveal && progress == 1
                          ? SpoiltReveal(
                              duration: Duration.zero,
                              child: flippingCard,
                            )
                          : flippingCard,
                    ),
                  );
                }

                final drawnCard = _drawnCard(card, progress);

                return isSpoiltReveal && progress == 1
                    ? SpoiltReveal(duration: holdDuration, child: drawnCard)
                    : drawnCard;
              },
            ),
    );
  }

  /// Shows [card], [progress] of the way through turning face up.
  ///
  /// Announces the card once it's face up, as a screen reader can't see it
  /// turn over.
  static Widget _drawnCard(engine.Card card, double progress) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: progress == 1 ? 'Drawn card, ${card.semanticLabel}' : 'Drawn card',
      child: FlippingCard(card: card, progress: progress),
    );
  }

  /// Starts placing, or discarding, the drawn card for the player, if it
  /// can only be played one way.
  ///
  /// Does nothing once the card has been played, since no card is drawn
  /// again until [DrawnCard] has rebuilt, which ends this card's animation.
  void _playIfNoChoice(BuildContext context, GameNotifier notifier) {
    final game = notifier.game;

    if (game.canPlaceDrawnCard && !game.canDiscardDrawnCard) {
      final plateContext = plateKey?.currentContext;

      // Scrolls as little as is needed for the player to see the card land,
      // e.g. on a short phone, where the plate is below the piles.
      if (plateContext != null) {
        Scrollable.ensureVisible(
          plateContext,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : moveDuration,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }

      notifier.startPlayingDrawnCard(engine.DrawnCardPlay.place);
    } else if (game.canDiscardDrawnCard && !game.canPlaceDrawnCard) {
      notifier.startPlayingDrawnCard(engine.DrawnCardPlay.discard);
    }
  }
}

/// Builds with [builder] as an animation runs once from 0 to 1, over
/// [duration] with [curve], then calls [onEnd], like a
/// [TweenAnimationBuilder] that's never changed.
///
/// Unlike a [TweenAnimationBuilder], it runs for the whole of [duration]
/// even when the platform asks for reduced motion, as it also times how
/// long the drawn card is held face up.
class _FullLengthAnimationBuilder extends StatefulWidget {
  final Duration duration;
  final Curve curve;
  final VoidCallback onEnd;
  final ValueWidgetBuilder<double> builder;

  const _FullLengthAnimationBuilder({
    super.key,
    required this.duration,
    required this.curve,
    required this.onEnd,
    required this.builder,
  });

  @override
  State<_FullLengthAnimationBuilder> createState() =>
      _FullLengthAnimationBuilderState();
}

class _FullLengthAnimationBuilderState
    extends State<_FullLengthAnimationBuilder>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    duration: widget.duration,
    // Keeps the whole of the duration when the platform asks for reduced
    // motion, which would otherwise shorten it to 5%, since it also times
    // how long the card is held.
    animationBehavior: AnimationBehavior.preserve,
    vsync: this,
  );
  late final _animation = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  @override
  void initState() {
    super.initState();
    // Only completes if the animation finishes, not if the widget is
    // removed first, e.g. once the card has been played.
    _controller.forward().whenComplete(() => widget.onEnd());
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) =>
          widget.builder(context, _animation.value, null),
    );
  }
}
