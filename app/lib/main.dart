import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

import 'card_images.dart';
import 'focus_outline.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'setup_screen.dart';

void main() {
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

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: Colors.red,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );

    return CardImages(
      child: MaterialApp(
        title: 'Spoilt Supper',
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en', 'GB')],
        theme: ThemeData(
          colorScheme: colorScheme,
          // Shows Material 3's focus ring around the buttons while they have
          // keyboard focus, since Flutter only draws a faint overlay. Not
          // for the segmented button, whose side is shared by every segment
          // and the dividers between them, so it can't ring one segment.
          filledButtonTheme: FilledButtonThemeData(
            style: ButtonStyle(side: focusOutlineSide(colorScheme)),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: ButtonStyle(side: focusOutlineSide(colorScheme)),
          ),
          textButtonTheme: TextButtonThemeData(
            style: ButtonStyle(side: focusOutlineSide(colorScheme)),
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
                                  players: [
                                    for (final name in playerNames)
                                      engine.Player(name: name),
                                  ],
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
