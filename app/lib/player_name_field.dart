import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a player optionally type their name, falling back to a default
/// name, such as "Player 1", when they leave it empty.
///
/// Read the name to play under with [nameOf], which applies the default.
class PlayerNameField extends StatelessWidget {
  /// The most characters a name can have, so it fits wherever it's shown.
  static const maxLength = 20;

  /// The player's number, counting from 1.
  final int number;

  /// Controls the name typed into the field, so it can be read with
  /// [nameOf].
  final TextEditingController controller;

  /// The name of the computer playing in this seat, shown in place of the
  /// typed name in a disabled field, or `null` if a person is playing.
  final String? computerName;

  /// The focus of the field, so that another field can move focus to it.
  final FocusNode? focusNode;

  /// Called in place of the default handling of [textInputAction] when the
  /// keyboard's action button is pressed, if not `null`.
  final VoidCallback? onEditingComplete;

  /// The action of the keyboard's action button, such as moving to the
  /// next player's field.
  final TextInputAction textInputAction;

  /// The error to show under the field, such as that another player has
  /// the same name, or `null` if there isn't one.
  final String? errorText;

  /// Shows a field for the name of the player numbered [number], counting
  /// from 1, with the name typed into it held by [controller], the
  /// keyboard's action button doing [textInputAction], and [errorText]
  /// shown under it. If [computerName] is given, it's shown instead, and
  /// can't be changed.
  const PlayerNameField({
    super.key,
    required this.number,
    required this.controller,
    this.computerName,
    this.focusNode,
    this.onEditingComplete,
    this.textInputAction = TextInputAction.next,
    this.errorText,
  }) : assert(number >= 1);

  /// Returns the default name of the player numbered [number], counting
  /// from 1, such as "Player 1".
  static String defaultNameOf(int number) => 'Player $number';

  /// Returns the name of the player numbered [number], counting from 1,
  /// who typed [text]: the text without surrounding whitespace, or their
  /// default name if that leaves it empty.
  static String nameOf(int number, String text) {
    final name = text.trim();

    return name.isEmpty ? defaultNameOf(number) : name;
  }

  /// Whether [name] and [other] would look like the same player, ignoring
  /// differences in case.
  static bool isSameName(String name, String other) {
    return name.toLowerCase() == other.toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final computerName = this.computerName;

    if (computerName != null) {
      // Leaves the controller alone, so the typed name is kept for when a
      // person takes the seat back.
      return TextFormField(
        // Shows the new name when the computer is renumbered.
        key: ValueKey(computerName),
        initialValue: computerName,
        enabled: false,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: defaultNameOf(number),
          // Keeps the height of a person's field, so that nothing below
          // moves when the seat's switch is turned on.
          helperText: ' ',
        ),
      );
    }

    // Marks the field as invalid while it shows an error, as a FormField
    // does, so screen readers say so when the field is reached, such as
    // with aria-invalid on the web.
    return Semantics(
      validationResult: errorText == null
          ? SemanticsValidationResult.valid
          : SemanticsValidationResult.invalid,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onEditingComplete: onEditingComplete,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: defaultNameOf(number),
          helperText: 'Optional',
          errorText: errorText,
          errorMaxLines: 2,
        ),
        maxLength: maxLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: textInputAction,
      ),
    );
  }
}
