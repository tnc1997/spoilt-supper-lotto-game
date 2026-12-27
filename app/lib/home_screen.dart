import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'heading.dart';

/// The first screen of the game: its title, a button to start playing,
/// and buttons to see the licences of the software and fonts it uses, and
/// the privacy policy.
///
/// The title is set in the `displayLarge` text style, which is reserved
/// for it, and everything else in the theme's other styles.
class HomeScreen extends StatelessWidget {
  /// Called when the play button is pressed, or `null` to disable it.
  final VoidCallback? onPlay;

  /// Shows the home screen, calling [onPlay] when the play button is
  /// pressed.
  const HomeScreen({super.key, this.onPlay});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Heading('Spoilt Supper', style: textTheme.displayLarge),
                const SizedBox(height: 48),
                FilledButton(
                  onPressed: onPlay,
                  child: const Text('Play'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => showLicensePage(context: context),
                  child: const Text('Licences'),
                ),
                const SizedBox(height: 16),
                TextButton(
                  // Opens web/privacy.html, as deployed with the web app.
                  onPressed: () => launchUrl(
                    Uri.https('spoiltsupper.thomasclark.app', 'privacy.html'),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: const Text('Privacy policy'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
