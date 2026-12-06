import 'package:material_ui/material_ui.dart';

/// Material 3's focus ring, for a control with keyboard focus: 3 logical
/// pixels of [ColorScheme.secondary], 2 logical pixels outside the control.
///
/// Flutter draws focus as a faint overlay instead, with less than the 3:1
/// contrast that's needed. The ring lies on the surface around the control,
/// so it contrasts with the surface whatever the control's colour.
///
/// See https://github.com/material-components/material-web/blob/main/tokens/_md-comp-focus-ring.scss
BorderSide focusOutline(ColorScheme colorScheme) {
  return BorderSide(
    color: colorScheme.secondary,
    width: 3,
    // strokeAlignOutside puts the stroke against the control's edge, and
    // each further 2 / width moves it 1 logical pixel out, so this leaves a
    // 2 pixel gap.
    strokeAlign: BorderSide.strokeAlignOutside + 2 * 2 / 3,
  );
}

/// A button's [ButtonStyle.side] that shows [focusOutline] while the button
/// has keyboard focus, and the button's default side otherwise.
WidgetStateProperty<BorderSide?> focusOutlineSide(ColorScheme colorScheme) {
  return WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.focused) ? focusOutline(colorScheme) : null,
  );
}
