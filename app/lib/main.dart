import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'card_images.dart';
import 'focus_outline.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'setup_screen.dart';

void main() {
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
          textTheme: TextTheme(
            displayLarge: GoogleFonts.caprasimo(),
            displayMedium: GoogleFonts.caprasimo(),
            displaySmall: GoogleFonts.caprasimo(),
            headlineLarge: GoogleFonts.fredoka(),
            headlineMedium: GoogleFonts.fredoka(),
            headlineSmall: GoogleFonts.fredoka(),
            titleLarge: GoogleFonts.fredoka(),
            titleMedium: GoogleFonts.fredoka(),
            titleSmall: GoogleFonts.fredoka(),
            bodyLarge: GoogleFonts.fredoka(),
            bodyMedium: GoogleFonts.fredoka(),
            bodySmall: GoogleFonts.fredoka(),
            labelLarge: GoogleFonts.fredoka(),
            labelMedium: GoogleFonts.fredoka(),
            labelSmall: GoogleFonts.fredoka(),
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
