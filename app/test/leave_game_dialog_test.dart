import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spoilt_supper_lotto_game/leave_game_dialog.dart';

void main() {
  group(
    'LeaveGameDialog',
    () {
      for (final (button, result) in [
        ('Leave game', true),
        ('Keep playing', false),
      ]) {
        testWidgets(
          'closes with $result when $button is pressed',
          (tester) async {
            await tester.pumpWidget(const MaterialApp(home: Scaffold()));
            final closed = showDialog<bool>(
              context: tester.element(find.byType(Scaffold)),
              builder: (context) => const LeaveGameDialog(),
            );
            await tester.pumpAndSettle();

            await tester.tap(find.text(button));
            await tester.pumpAndSettle();

            expect(find.byType(LeaveGameDialog), findsNothing);
            expect(await closed, result);
          },
        );
      }
    },
  );
}
