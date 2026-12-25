import 'package:material_ui/material_ui.dart';

/// A dialog asking whether to leave the game being played.
///
/// It closes its route with `true` when **Leave game** is pressed, or `false`
/// when **Keep playing** is.
class LeaveGameDialog extends StatelessWidget {
  /// Asks whether to leave the game.
  const LeaveGameDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Leave this game?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Keep playing'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Leave game'),
        ),
      ],
    );
  }
}
