import 'package:material_ui/material_ui.dart';

/// The outline that shows which control has keyboard focus, e.g. a button
/// or a pile: 3 logical pixels of [ColorScheme.onSurface], drawn outside
/// the control, so that it lies on the surface around it.
///
/// Material's default focus overlays are too faint to see, with less than
/// the 3:1 contrast that's needed against the unfocused control. Drawn
/// outside, the outline covers the surface around the control rather than
/// the control itself, so it has the contrast of text on the surface,
/// whatever the control's colour, e.g. a filled button or a card.
BorderSide focusOutline(ColorScheme colorScheme) {
  return BorderSide(
    color: colorScheme.onSurface,
    width: 3,
    strokeAlign: BorderSide.strokeAlignOutside,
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
