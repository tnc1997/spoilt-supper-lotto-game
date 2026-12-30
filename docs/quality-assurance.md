# Quality Assurance

A manual checklist for testing the web app in a desktop browser, including its
device toolbar for phones, and the Android, Windows and Linux builds, before a
release. The automated tests cover the rules and the widgets thoroughly, so
this checklist only covers what they don't, mostly what needs a real browser
or device: real input, real file pickers, fonts, layout at real window sizes,
and assistive technology.

## Running the checklist

1. Open the release milestone's `Quality assurance` issue
   ([find it here](https://github.com/tnc1997/spoilt-supper-lotto-game/issues?q=is%3Aissue+in%3Atitle+%22Quality+assurance%22)),
   and paste in everything from [Setup](#setup) to the end of this file,
   below its description.
2. Work through it against builds of `main`, ticking each item as it passes.
   Download them from a run of the
   [Build workflow](https://github.com/tnc1997/spoilt-supper-lotto-game/actions/workflows/build.yml)
   on `main`. Note the Build run's ID on the issue, as its builds have the
   same names as the last release's until the version changes. Download
   everything with `gh run download <run id>`, or only some of it with a
   pattern, e.g. `gh run download <run id> -p '*.deb'`. If more than one
   artifact is downloaded, each goes in a folder of the same name:
   - `spoilt-supper-<version>-web`, the web build's folder.
   - `spoilt-supper-<version>-android-<abi>.apk`, where `<abi>` is
     `arm64-v8a` for most phones, `armeabi-v7a` or `x86_64`. These are debug
     builds, so you may need to uninstall an earlier one before installing.
     If you have the upload key, prefer a local release build on Android.
   - `spoilt-supper-<version>-linux-x86_64.tar.gz` and `.deb`.
   - `spoilt-supper-<version>-windows-x64.zip` and `.exe`.

   Alternatively, make local release builds of `main`. Everything before
   [Native Builds](#native-builds) is for the web app (the downloaded folder,
   or `flutter build web --wasm` in `app/` and `app/build/web`), which needs
   serving. Don't use the deployed app at
   [spoiltsupper.thomasclark.app](https://spoiltsupper.thomasclark.app): it
   runs the last release, not what's about to be released.
3. For each item that fails, open an issue describing what you did and what
   you saw, and link it from the run's issue.
4. Close the run's issue once every item has passed or has a linked issue.
   Add each linked issue that blocks the release to the release milestone,
   so the milestone, not the run's issue, tracks it.

Unless an item says otherwise, before [Native Builds](#native-builds), use
Chrome at 1920×1080 with the browser zoom at 100%.

Keep this file up to date: a pull request that adds or changes something a
player can see or do, which the automated tests can't check, should update
the checklist to match.

---

## Setup

### Home screen

- [ ] While the app loads, a splash screen shows the app icon, a white knife
      and fork, on a red background. From the moment the page appears until
      the home screen replaces the splash, the background is red, with no
      blank white page in between.
- [ ] The browser tab shows the title "Spoilt Supper" and the app icon as
      its favicon.
- [ ] Installing the app from the browser's address bar opens it in its own
      window, named "Spoilt Supper", with the app icon and no address bar.
      The window's title bar is red, and stays red on the setup and game
      screens.
- [ ] After opening the app once in a new browser profile, then stopping the
      server and turning off the network, reloading the page still opens the
      app, with its fonts and icons, and a game can be played. The installed
      app also opens.

### Players

- [ ] Each **Computer** switch, on seats 2–4, can be reached and toggled with
      the keyboard, showing focus.
- [ ] A computer's name can be typed like anyone else's, and is "Player *n*"
      if left empty. Turning a switch on or off leaves the name as it is.
- [ ] Pressing Enter in a name field takes the focus off the field without
      starting the game.
- [ ] Pressing **Start** opens the game, titled **Local game**, with the
      first player's turn shown as "*name*'s turn".

## Leaving a Game

- [ ] During a game, the browser's back button shows the **Leave this game?**
      dialog.
- [ ] **Keep playing**, going back again, pressing Escape and clicking
      outside the dialog each close it and leave the game as it was.
- [ ] Pressing the app bar's back button during a computer's turn shows the
      **Leave this game?** dialog, with the computers carrying on behind it.
      **Leave game** returns to the setup screen, and a new game can be
      started and played as normal.

## Your Own Card Images

Prepare a folder of images as described in
[Using Your Own Card Images](https://github.com/tnc1997/spoilt-supper-lotto-game#using-your-own-card-images),
with images for some cards, not all, at least one image that isn't 5:8, and
an image that isn't named after a card, e.g. `holiday.png`.

- [ ] On the setup screen, **Choose card images** opens the browser's file
      picker, which only offers `.png`, `.jpg`, `.jpeg` and `.webp` files.
      Choosing every file in the folder shows "Using your images of *N*
      cards.", with *N* the number of cards with images. In a game, those
      cards show their image, and the rest show their placeholder. An image
      that isn't 5:8 is cropped from its centre, not stretched. Choosing
      images again replaces the old ones.
- [ ] Cancelling the file picker keeps the previous images, with no message.
- [ ] A damaged image, e.g. a text file renamed to `fish-fingers.png`, is
      shown as a placeholder, the other images still show, and the "Using
      your images of *N* cards." count leaves it out.
- [ ] After reloading the page, the images are gone and every card shows its
      placeholder.

## Desktop Screen Sizes

Play a few turns, including a **Place**/**Discard** choice and a Spoilt card,
at each size. Resize the browser window to each size, or use the developer
tools' device toolbar with a custom size.

- [ ] At 1280×720, 1366×768, 1920×1080 and 2560×1440, nothing overflows or is
      cut off on the game screen. The plate and piles grow to fill large
      windows, and their cards stay the same size as each other. In windows
      too short for the plate and piles at their smallest readable size, about
      900 pixels or less, e.g. at 1280×720 and 1366×768, the game screen
      scrolls instead of shrinking them further; at larger sizes, it doesn't
      scroll. The setup screen's fields stay a readable width, centred, and
      **Place**, **Discard** and **Play again** stay full size below the
      table.
- [ ] Resizing the window during a game, down to as narrow as the browser
      allows and back, reflows the layout without losing the game's state,
      including mid-animation.
- [ ] At 1920×1080 with the browser zoom at 200%, everything is still
      usable without horizontal scrolling, and the names on the cards are
      still readable: at least 12 pixels. The game screen may scroll.
- [ ] With the text size at 200%, e.g. Chrome's text scaling on Android, the
      cards on the game screen are no smaller than about 90 pixels wide and
      the piles are easy to tap. The game screen scrolls further instead.

## Phones and Touch

Open the developer tools' device toolbar, which also turns mouse clicks
into taps, and choose a custom size of 360×740, a phone held upright,
unless an item says otherwise. Reload the page after turning the toolbar
on, so that the app sees a touch screen.

- [ ] At 360×740, a phone held upright, the plate is laid out like a place
      setting: the vegetable, the main and the carbohydrate in a row, with the
      dessert and the drink above them at the corners. The draw and discard
      piles are above the plate. The names on the cards are at least 12
      pixels, and a card placed slides into its slot. From 600 pixels wide,
      the plate is back in one row. With a 20-character player name, the
      longest allowed, an action log entry such as "*name* discarded Potato
      Peelings" is cut off with "…" on one line, and the table doesn't move.
- [ ] A whole game, including a **Place**/**Discard** choice and **Play
      again**, can be played by tapping alone, dragging to scroll.
- [ ] Every button, the player count and the draw and discard piles are
      easy to tap first time, without hitting a neighbouring control.
- [ ] At 740×360, a phone held sideways, the game can still be played by
      scrolling, and the cards are at least 90 pixels wide.

## Browsers

Run [Setup](#setup) and one full game, including a win, in each browser.

- [ ] Chrome
- [ ] Firefox

## Look and Feel

- [ ] The theme is red: the **Play**, **Start**, **Place** and **Play again**
      buttons, the text of **Choose card images** and **Discard**, and the
      card back on the draw pile. Each category's placeholder cards have their
      own colour, none easily confused with the card back, and the
      duplicate-name error is clearly an error. The "Spoilt Supper" title and
      the "Spoilt!" callout use the Caprasimo font
      ([specimen](https://fonts.google.com/specimen/Caprasimo)), and
      everything else uses Fredoka
      ([specimen](https://fonts.google.com/specimen/Fredoka)).
- [ ] Cards turn over when drawn from the draw pile, then move smoothly to
      their slot or the discard pile. A Spoilt card drawn from the draw pile
      shakes, with a "Spoilt!" callout across it, once it's face up.

## Accessibility

### Keyboard

- [ ] A whole game can be played with the keyboard alone: Tab and
      Shift+Tab move between controls, and Enter or Space presses them.
- [ ] Every focused control, including the draw and discard piles, shows a
      visible focus highlight. The selected player count's highlight is faint,
      which is accepted
      ([#245](https://github.com/tnc1997/spoilt-supper-lotto-game/issues/245)).
- [ ] Before the accessibility tree is enabled, disabled controls, such as an
      empty pile or the hidden **Place** and **Discard** buttons, can't be
      focused. Once it's enabled, some can, which is accepted
      ([#244](https://github.com/tnc1997/spoilt-supper-lotto-game/issues/244)).

### Screen Reader

Use Orca on Linux, or NVDA on Windows, with Chrome or Firefox, and note on
the run's issue which you used. On Ubuntu, Super+Alt+S turns Orca on and off;
if it reads nothing from the page in Chrome, start Chrome with
`--force-renderer-accessibility`. Flutter only builds the page's
accessibility tree once it's enabled, so after the page has loaded, press
Tab, then Shift+Tab, then Enter to press "Enable accessibility". Orca may not
announce the button
([flutter/flutter#195585](https://github.com/flutter/flutter/issues/195585)
is a similar report).

The widget tests check the labels and announcements that the app gives a
screen reader, so this only checks that they're spoken.

- [ ] Setting up and playing a short game against a computer, the controls,
      cards, turns and win are all read out.

### Reduced Motion

Turn on the operating system's reduced motion setting, then reload the app.
On Ubuntu, turn **Settings** > **Accessibility** > **Seeing** > **Animation
Effects** off; on Windows, turn **Settings** > **Accessibility** > **Visual
effects** > **Animation effects** off.

- [ ] Drawn cards, including computer players', appear face up without turning
      over, a Spoilt card's "Spoilt!" callout doesn't shake, and played cards
      go straight to their slot or the discard pile without sliding.

## Native Builds

Run these on each of Android (real devices), Windows and Linux, using a
release build where possible, and note the devices and operating system
versions used. On Android, `flutter run --release` needs the upload key
described in `app/README.md`; `flutter run` doesn't.

### Android

- [ ] Full games with 2, 3 and 4 players, including computer players, each reach
      a winner.
- [ ] **Choose card images** opens the system file picker. Selecting several
      files matches names regardless of case, ignoring other files, and
      cancelling keeps the previous images.
- [ ] **Privacy policy** on the home screen opens the privacy policy in the
      browser.
- [ ] The app is named "Spoilt Supper", with the app icon, which isn't clipped
      by circle or squircle masks.
- [ ] On Android 13 or newer, the themed icon shows the knife and fork.
- [ ] On Android 12 or newer, launching goes from a red splash with the app
      icon to the app, with no white or black flash, in light and dark mode.
- [ ] On Android 7 to 11, using a device or emulator, the same is true of
      launching.
- [ ] During a game, the back gesture shows **Leave this game?**
- [ ] A whole game can be played by tapping and dragging alone, and stays
      usable with the text size at its largest.
- [ ] Edge to edge: in portrait and landscape, with both gesture and
      three-button navigation, on a screen with a display cutout, nothing on
      the home, setup and game screens is hidden behind the status bar,
      navigation bar or cutout, including after scrolling to either end and
      with the text size at its largest. The licences page is also clear of
      them.

### Windows

- [ ] Full games with 2, 3 and 4 players, including computer players, each reach
      a winner.
- [ ] **Choose card images** opens a file dialog. Selecting every file with
      Ctrl+A matches names regardless of case, ignoring other files, and
      cancelling keeps the previous images.
- [ ] **Privacy policy** on the home screen opens the privacy policy in the
      browser.
- [ ] The executable, taskbar and title bar show the app icon, and the window
      is titled "Spoilt Supper".
- [ ] The executable's **Properties** > **Details** show "Spoilt Supper" as
      the description and product name.
- [ ] The text uses the Caprasimo and Fredoka fonts.
- [ ] Clicking the app while the file dialog is open leaves the dialog in
      front.
- [ ] Resizing and maximising the window during a game keeps the table
      readable and every control reachable, down to a window 300px wide.
- [ ] A whole game can be played with the keyboard alone, with visible focus.
- [ ] Closing the window during a game quits without asking.
- [ ] The setup program, `spoilt-supper-<version>-windows-x64.exe` from a Build
      workflow run on `main`, installs for the current user without an
      administrator prompt and, when chosen, for all users with one.
- [ ] After installing, **Spoilt Supper** opens from the Start menu.
- [ ] Running it over an earlier install, such as the last release's, updates
      the game, leaving one **Spoilt Supper** entry in the installed apps.
- [ ] Uninstalling removes the game and its Start menu entry.

### Linux

- [ ] Full games with 2, 3 and 4 players, including computer players, each reach
      a winner.
- [ ] **Choose card images** opens a file dialog. Selecting every file with
      Ctrl+A matches names regardless of case, including a file such as
      `Fish-Fingers.PNG`, and cancelling keeps the previous images.
- [ ] **Privacy policy** on the home screen opens the privacy policy in the
      browser.
- [ ] The window is titled "Spoilt Supper", and under X11 it shows the app
      icon. On a Wayland session, run `GDK_BACKEND=x11 flutter run -d linux`
      in `app/` to check this through XWayland. No icon on native Wayland is
      expected unless the `.deb` package is installed.
- [ ] The text uses the Caprasimo and Fredoka fonts.
- [ ] Resizing and maximising the window during a game keeps the table
      readable and every control reachable, down to a window 300px wide.
- [ ] A whole game can be played with the keyboard alone, with visible focus.
- [ ] Closing the window during a game quits without asking.
- [ ] Installing the `.deb` package,
      `spoilt-supper-<version>-linux-x86_64.deb` from a Build workflow run on
      `main`, adds **Spoilt Supper**, with the app icon, to the app launcher,
      and the game starts from there.
- [ ] `sudo apt remove spoilt-supper` removes the game and its launcher entry.
