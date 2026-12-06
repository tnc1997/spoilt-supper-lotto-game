import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/focus_outline.dart';

void main() {
  group(
    'focusOutline',
    () {
      final colorScheme = ColorScheme.fromSeed(seedColor: Colors.red);

      test(
        "is Material 3's focus ring: 3 pixels of the secondary colour",
        () {
          final side = focusOutline(colorScheme);

          expect(side.color, colorScheme.secondary);
          expect(side.width, 3);
        },
      );

      test(
        'lies 2 pixels outside the control',
        () {
          final side = focusOutline(colorScheme);

          // A negative inset is a gap between the control and the stroke.
          expect(side.strokeInset, moreOrLessEquals(-2));
          expect(side.strokeOutset, moreOrLessEquals(5));
        },
      );
    },
  );

  group(
    'focusOutlineSide',
    () {
      final colorScheme = ColorScheme.fromSeed(seedColor: Colors.red);

      test(
        'is focusOutline while focused, and the default side otherwise',
        () {
          final side = focusOutlineSide(colorScheme);

          expect(
              side.resolve({WidgetState.focused}), focusOutline(colorScheme));
          expect(side.resolve({}), isNull);
          expect(side.resolve({WidgetState.hovered}), isNull);
        },
      );
    },
  );
}
