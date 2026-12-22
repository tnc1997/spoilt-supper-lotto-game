import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

import 'card_images.dart';
import 'card_images_button.dart';
import 'heading.dart';
import 'player_count_selector.dart';
import 'player_name_field.dart';

/// The screen for setting up a game on this device: how many players are
/// playing, which of them are computers, and, optionally, the people's names
/// and their own card images.
class SetupScreen extends StatefulWidget {
  /// Called with new players for those playing, in turn order, when the
  /// start button is pressed, or `null` to disable it.
  final ValueChanged<List<engine.Player>>? onStart;

  /// Shows the setup screen, which must be below a [CardImages] for the
  /// players to choose their card images, calling [onStart] with the
  /// players when the start button is pressed.
  const SetupScreen({super.key, this.onStart});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

/// The state of a [SetupScreen], holding the players' choices.
class _SetupScreenState extends State<SetupScreen> {
  /// The names typed for every player the game allows, so a name is kept
  /// if the number of players goes down and then back up.
  ///
  /// Only the first [_playerCount] are playing, so read their names with
  /// [playerNames] rather than from here.
  final _nameControllers = List.generate(
    engine.GameController.maxPlayers,
    (_) => TextEditingController(),
  );

  /// Every seat's name field focus, so that the keyboard's action button can
  /// move from one person's name field to the next, past the switches.
  final _nameFocusNodes = List.generate(
    engine.GameController.maxPlayers,
    (_) => FocusNode(),
  );

  /// Whether each seat is played by a computer, kept for every seat, like
  /// the names. The first seat has no switch, so is always a person.
  final _isComputer = List.filled(engine.GameController.maxPlayers, false);

  int _playerCount = engine.GameController.minPlayers;

  /// The names of the players playing, in turn order, with the default
  /// name of any person who didn't type one. Computers are numbered in seat
  /// order among themselves.
  ///
  /// Two players may have the same name until it's changed, in which case
  /// their name fields show an error.
  List<String> get playerNames {
    var computerCount = 0;

    return [
      for (var index = 0; index < _playerCount; index++)
        if (_isComputer[index])
          'Computer ${++computerCount}'
        else
          PlayerNameField.nameOf(index + 1, _nameControllers[index].text),
    ];
  }

  /// The error to show on each playing player's name field, in turn order,
  /// or `null` for a field without one.
  ///
  /// A field shows an error if the name typed into it is the same as
  /// another player's. Default and computer names are all different, so every
  /// clash involves at least one typed name, and so shows an error somewhere.
  /// A computer, or a person left with their default name, isn't asked to
  /// change it.
  List<String?> get _nameErrors {
    final names = playerNames;

    return [
      for (var index = 0; index < names.length; index++)
        if (_isComputer[index] ||
            names[index] == PlayerNameField.defaultNameOf(index + 1))
          null
        else
          _duplicateErrorOf(names, index),
    ];
  }

  @override
  void dispose() {
    for (final controller in _nameControllers) {
      controller.dispose();
    }

    for (final focusNode in _nameFocusNodes) {
      focusNode.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local game')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Heading('How many players?'),
              const SizedBox(height: 16),
              PlayerCountSelector(
                playerCount: _playerCount,
                onChanged: (playerCount) {
                  setState(() => _playerCount = playerCount);
                },
              ),
              const SizedBox(height: 32),
              const Heading("What are the players' names?"),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: Listenable.merge(_nameControllers),
                builder: (context, child) {
                  final names = playerNames;
                  final errors = _nameErrors;
                  final onStart = widget.onStart;

                  // Two players with the same name can't start the game
                  // until one of them changes it.
                  final hasDuplicateNames =
                      errors.any((error) => error != null);

                  return Column(
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: Column(
                          spacing: 8,
                          children: [
                            for (var index = 0;
                                index < _playerCount;
                                index++) ...[
                              PlayerNameField(
                                number: index + 1,
                                controller: _nameControllers[index],
                                computerName:
                                    _isComputer[index] ? names[index] : null,
                                focusNode: _nameFocusNodes[index],
                                textInputAction: _nextPersonAfter(index) == null
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                onEditingComplete: switch (_nextPersonAfter(
                                  index,
                                )) {
                                  null => null,
                                  final next =>
                                    _nameFocusNodes[next].requestFocus,
                                },
                                errorText: errors[index],
                              ),
                              if (index > 0)
                                SwitchListTile(
                                  title: Text(
                                    'Computer',
                                    semanticsLabel:
                                        'Computer for Player ${index + 1}',
                                  ),
                                  value: _isComputer[index],
                                  onChanged: (isComputer) {
                                    setState(
                                      () => _isComputer[index] = isComputer,
                                    );
                                  },
                                ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      child!,
                      const SizedBox(height: 32),
                      FilledButton(
                        onPressed: onStart == null || hasDuplicateNames
                            ? null
                            : () => onStart([
                                  // New players each time, since a game tells
                                  // its players apart by identity.
                                  for (var index = 0;
                                      index < names.length;
                                      index++)
                                    engine.Player(
                                      name: names[index],
                                      isAi: _isComputer[index],
                                    ),
                                ]),
                        child: const Text('Start'),
                      ),
                    ],
                  );
                },
                // The card images section, shown by the builder between the
                // name fields and the start button. It doesn't depend on the
                // names, so it's passed in as the child rather than built
                // there, and isn't rebuilt as they're typed. Splitting the
                // builder in two instead would work out the name errors
                // twice, once for the fields and once for the start button.
                child: const Column(
                  children: [
                    Heading('Do you have your own card images?'),
                    SizedBox(height: 16),
                    CardImagesButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Returns the index of the first seat after [index] with a person playing,
  /// or `null` if there isn't one.
  int? _nextPersonAfter(int index) {
    for (var next = index + 1; next < _playerCount; next++) {
      if (!_isComputer[next]) {
        return next;
      }
    }

    return null;
  }

  /// Returns the error to show for the player at [index] in [names] if
  /// another player has the same name, or `null` if none does.
  static String? _duplicateErrorOf(List<String> names, int index) {
    for (var other = 0; other < names.length; other++) {
      if (other != index &&
          PlayerNameField.isSameName(names[index], names[other])) {
        return 'Another player is called ${names[other]}. '
            'Add an initial to tell them apart.';
      }
    }

    return null;
  }
}
