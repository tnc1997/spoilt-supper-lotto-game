import 'package:material_ui/material_ui.dart';

/// The width of [focusOutline], as Material 3's focus ring.
const _focusOutlineWidth = 3.0;

/// The gap between a control and its [focusOutline], as Material 3's focus
/// ring's outward offset.
const _focusOutlineGap = 2.0;

/// The outline that shows which control has keyboard focus, e.g. a button
/// or a pile: Material 3's focus ring, 3 logical pixels of
/// [ColorScheme.secondary], 2 logical pixels outside the control, so that
/// it lies on the surface around it.
///
/// Flutter draws Material 3's focus as a faint overlay rather than this
/// ring, with less than the 3:1 contrast that's needed against the
/// unfocused control. Drawn outside, the ring covers the surface around the
/// control rather than the control itself, so it has the contrast of
/// [ColorScheme.secondary] on the surface, whatever the control's colour,
/// e.g. a filled button or a card.
///
/// See https://github.com/material-components/material-web/blob/main/tokens/_md-comp-focus-ring.scss
/// for the focus ring's values.
BorderSide focusOutline(ColorScheme colorScheme) {
  return BorderSide(
    color: colorScheme.secondary,
    width: _focusOutlineWidth,
    // Beyond strokeAlignOutside (1), which draws the stroke just outside
    // the edge, each further 2 / width moves it 1 logical pixel further out.
    strokeAlign: BorderSide.strokeAlignOutside +
        2 * _focusOutlineGap / _focusOutlineWidth,
  );
}

/// A button's [ButtonStyle.side] that shows [focusOutline] while the button
/// has keyboard focus, and the button's default side otherwise.
WidgetStateProperty<BorderSide?> focusOutlineSide(ColorScheme colorScheme) {
  return WidgetStateProperty.resolveWith((states) {
    return states.contains(WidgetState.focused)
        ? focusOutline(colorScheme)
        : null;
  });
}
