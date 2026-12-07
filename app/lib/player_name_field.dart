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

  /// The action of the keyboard's action button, such as moving to the
  /// next player's field.
  final TextInputAction textInputAction;

  /// The error to show under the field, such as that another player has
  /// the same name, or `null` if there isn't one.
  final String? errorText;

  /// Whether to announce [errorText] to screen readers as it appears,
  /// rather than only show it, such as `false` when another field shows
  /// an error at the same time and announces it instead.
  final bool announceError;

  /// Shows a field for the name of the player numbered [number], counting
  /// from 1, with the name typed into it held by [controller], the
  /// keyboard's action button doing [textInputAction], and [errorText]
  /// shown under it, announced as it appears if [announceError] is true.
  const PlayerNameField({
    super.key,
    required this.number,
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.errorText,
    this.announceError = true,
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
    // Marks the field as invalid while it shows an error, as a FormField
    // does, so screen readers say so when the field is reached, such as
    // with aria-invalid on the web.
    return Semantics(
      validationResult: errorText == null
          ? SemanticsValidationResult.valid
          : SemanticsValidationResult.invalid,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: defaultNameOf(number),
          helperText: 'Optional',
          // Shown as a live region, rather than with errorText, so screen
          // readers announce it once as it appears, and read it once
          // rather than also as the field's hint.
          error: errorText == null
              ? null
              : Semantics(
                  liveRegion: announceError,
                  child: Text(
                    errorText!,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
          // Hides the counter, which screen readers would otherwise
          // announce on every keystroke, while maxLength still limits the
          // name.
          counterText: '',
        ),
        maxLength: maxLength,
        textCapitalization: TextCapitalization.words,
        textInputAction: textInputAction,
      ),
    );
  }
}
