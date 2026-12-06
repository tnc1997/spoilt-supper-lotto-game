import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'card_images.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'setup_screen.dart';

void main() {
  addFontLicenses();
  runApp(const MyApp());
}

/// Adds the licences of the bundled fonts to the [LicenseRegistry], so that
/// they're shown on the licences page.
void addFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      ['Caprasimo'],
      await rootBundle.loadString('assets/fonts/caprasimo/OFL.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      ['Fredoka'],
      await rootBundle.loadString('assets/fonts/fredoka/OFL.txt'),
    );
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return CardImages(
      child: MaterialApp(
        title: 'Spoilt Supper',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.red,
            dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
          ),
          textTheme: TextTheme(
            displayLarge: TextStyle(fontFamily: 'Caprasimo'),
            displayMedium: TextStyle(fontFamily: 'Caprasimo'),
            displaySmall: TextStyle(fontFamily: 'Caprasimo'),
            headlineLarge: TextStyle(fontFamily: 'Fredoka'),
            headlineMedium: TextStyle(fontFamily: 'Fredoka'),
            headlineSmall: TextStyle(fontFamily: 'Fredoka'),
            titleLarge: TextStyle(fontFamily: 'Fredoka'),
            titleMedium: TextStyle(fontFamily: 'Fredoka'),
            titleSmall: TextStyle(fontFamily: 'Fredoka'),
            bodyLarge: TextStyle(fontFamily: 'Fredoka'),
            bodyMedium: TextStyle(fontFamily: 'Fredoka'),
            bodySmall: TextStyle(fontFamily: 'Fredoka'),
            labelLarge: TextStyle(fontFamily: 'Fredoka'),
            labelMedium: TextStyle(fontFamily: 'Fredoka'),
            labelSmall: TextStyle(fontFamily: 'Fredoka'),
          ),
        ),
        home: Builder(
          builder: (context) {
            return HomeScreen(
              onPlay: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) {
                      return SetupScreen(
                        onStart: (playerNames) {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) {
                                return GameScreen(
                                  playerNames: playerNames,
                                  // Returns to the setup screen, which
                                  // keeps the players' names, to start a
                                  // new game.
                                  onPlayAgain: () {
                                    Navigator.of(context).pop();
                                  },
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
