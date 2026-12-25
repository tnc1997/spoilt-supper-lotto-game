# Quality Assurance

A manual checklist for testing the web app in a desktop browser, including
its device toolbar for phones, and the Android, Windows and Linux builds,
before a release. The automated tests cover the rules and the widgets
thoroughly, so this checklist focuses on what only a real browser or device
shows: real input, real file pickers, fonts, layout at real window sizes, and
assistive technology. It still walks every rule path once, end to end, as a
player would.

## Running the checklist

1. Open the release milestone's `Quality assurance` issue
   ([find it here](https://github.com/tnc1997/spoilt-supper-lotto-game/issues?q=is%3Aissue+in%3Atitle+%22Quality+assurance%22)),
   and paste in everything from [Setup](#setup) to the end of this file,
   below its description.
2. Work through it against local release builds of `main`, ticking each item
   as it passes. Everything before [Native Builds](#native-builds) is for the
   web app (`flutter build web --wasm` in `app/`, then serve
   `app/build/web`). Don't use the deployed app at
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
player can see or do should update the checklist to match.

---

## Setup

### Home screen

- [ ] While the app loads, a splash screen shows the app icon, a white knife
      and fork, on a red background. From the moment the page appears until
      the home screen replaces the splash, the background is red, with no
      blank white page in between.
- [ ] The browser tab shows the title "Spoilt Supper" and the app icon as
      its favicon.
- [ ] The home screen shows the "Spoilt Supper" title and a **Play** button.
- [ ] Pressing **Play** opens the **Local game** setup screen.
- [ ] Installing the app from the browser's address bar opens it in its own
      window, named "Spoilt Supper", with the app icon and no address bar.
      The window's title bar is red, and stays red on the setup and game
      screens.
- [ ] After opening the app once in a new browser profile, then stopping the
      server and turning off the network, reloading the page still opens the
      app, with its fonts and icons, and a game can be played. The installed
      app also opens.

### Players

- [ ] The setup screen asks "How many players?", with 2 players chosen by
      default.
- [ ] Choosing 3, then 4, players adds a name field for each; choosing 2
      again removes them.
- [ ] Names typed before changing the player count are kept.
- [ ] Each name field is marked "Optional". Leaving one empty starts the
      game with the default name, e.g. "Player 2".
- [ ] Seats 2–4, but not seat 1, have a **Computer** switch, off by
      default, which can be reached and toggled with the keyboard, showing
      focus.
- [ ] A computer's name can be typed like anyone else's, and is "Player *n*"
      if left empty. Turning a switch on or off leaves the name as it is.
- [ ] A computer player has a robot icon beside its name in the summary of the
      other players' plates, where a screen reader reads "computer" after its
      name.
- [ ] Pressing Enter in a name field takes the focus off the field without
      starting the game.
- [ ] Giving two players the same name, ignoring case, shows "Another
      player is called *name*. Add an initial to tell them apart." under
      both fields, each naming the other player, and disables **Start**. Changing either name clears the error and
      enables **Start** again.
- [ ] Pressing **Start** opens the game, titled **Local game**, with the
      first player's turn shown as "*name*'s turn".
- [ ] Start a game with 2, 3 and 4 players. Each time, the turns go through
      the players in the order they were entered, then back to the first.

## Rule Paths

Each game is shuffled, so some of these only come up during play. Play as
many games as it takes to tick every item, using 2 players to get through
the deck quickly.

You play every seat, so you can steer a game towards an item you still
need. For example, choose **Discard** whenever it's offered to make a game
last longer, or discard a card the next player needs so that they can take
it from the discard pile.

### Drawing

- [ ] At the start of a game, the draw pile shows "30 cards", and the
      discard pile is marked "Empty", shows "0 cards" and can't be pressed.
- [ ] Pressing the draw pile turns its top card face up as the drawn card,
      and the draw pile's count goes down by 1.
- [ ] Pressing the discard pile takes its top card, already face up, as the
      drawn card, without turning it over.
- [ ] While a card is drawn, neither pile can be pressed.

### Playing a Standard Card

- [ ] A standard card whose slot on the player's plate is empty moves to
      that slot by itself, and the turn passes to the next player.
- [ ] A standard card whose slot already has a standard card shows
      **Place** and **Discard**.
  - [ ] **Place** moves it into the slot, the replaced card goes on top of
        the discard pile, and the turn passes.
  - [ ] **Discard** moves it on top of the discard pile, the slot keeps its
        card, and the turn passes.
- [ ] A standard card whose slot has a Spoilt card shows **Place** and
      **Discard**, and **Place** replaces the Spoilt card, which goes on
      top of the discard pile.

### Playing a Spoilt Card

- [ ] A Spoilt card drawn from the draw pile shakes, with a "Spoilt!"
      callout across it, once it's face up.
- [ ] A Spoilt card whose slot is empty moves to that slot by itself.
- [ ] A Spoilt card whose slot already has a card moves to the discard pile
      by itself, and the slot keeps its card.
- [ ] A Spoilt card drawn from the discard pile is played the same way,
      without the shake or callout.
- [ ] The placeholder for a Spoilt card is marked "SPOILT".

### Action Log

- [ ] Each card played is added to the action log above the table, e.g.
      "*name* placed Fish Fingers" or "*name* discarded Leather Boot".
- [ ] With a 20-character player name, the longest allowed, and the
      developer tools' device toolbar set to 360px wide, an entry such as
      "*name* discarded Potato Peelings" is cut off with "…" on one line,
      and the table doesn't move.

### Refilling the Draw Pile

- [ ] While the last card drawn from the draw pile is being played, the
      draw pile is marked "Empty", shows "0 cards" and can't be pressed.
- [ ] Once that card has been played, every card under the discard pile's
      top card moves to the draw pile: the draw pile's count goes up by
      that many, the discard pile shows "1 card", and its top card stays
      face up. The draw pile's order can't be seen, so this doesn't check
      that the moved cards are shuffled.

### Winning

- [ ] A plate with a standard card in every slot (Main, Drink, Vegetable,
      Carbohydrate and Dessert) wins: the heading changes to "*name* wins!",
      and the winner's full plate is shown.
- [ ] A plate with a Spoilt card in any slot doesn't win, even with every
      slot filled.
- [ ] Win once with a card drawn from the draw pile, once with a card from
      the discard pile, and once by placing a standard card over a Spoilt
      one.
- [ ] Once the game is won, **Play again** replaces **Place** and
      **Discard**, and neither pile can be pressed.
- [ ] Pressing **Play again** returns to the setup screen with the same
      players and names, and **Start** begins a new, differently shuffled
      game.
- [ ] During a game, the app bar's back button and the browser's back
      button each show a **Leave this game?** dialog, with **Keep playing**
      and **Leave game** buttons.
- [ ] **Keep playing**, going back again, pressing Escape and clicking
      outside the dialog each close it and leave the game as it was.
- [ ] **Leave game** returns to the setup screen with the same players and
      names.
- [ ] Once a player has won, the back button returns to the setup screen
      without asking.
- [ ] The app bar's back button returns from the setup screen to the home
      screen without asking.

## Computer Players

Play with 4 players, seats 2–4 set to **Computer**, unless an item says
otherwise.

- [ ] The computers play their turns by themselves, one after another, pausing
      about a second before each draw and each **Place**/**Discard** choice,
      slow enough to follow. Then it's the first player's turn again.
- [ ] During a computer's turn, neither pile can be pressed, and **Place** and
      **Discard** never show.
- [ ] A computer takes the discard pile's top card if it's a standard card
      whose slot on its plate is empty or has a Spoilt card. Otherwise it
      draws from the draw pile, if it can.
- [ ] A computer that draws a standard card places it if its slot has a Spoilt
      card, and discards it if its slot has a standard card.
- [ ] A computer can win: the heading changes to "*name* wins!" and no more
      turns are played. **Play again** returns to the setup screen with the
      same players, names and **Computer** switches.
- [ ] Pressing the app bar's back button during a computer's turn shows the
      **Leave this game?** dialog, with the computers carrying on behind it.
      **Leave game** returns to the setup screen, and a new game can be
      started and played as normal.
- [ ] With the keyboard, focus moved to the back button during a computer's
      turn stays there while the computers play.
- [ ] With reduced motion on, the computers' cards appear and move without
      animation, and their turns can still be followed.

## Your Own Card Images

Prepare a folder of images as described in
[Using Your Own Card Images](https://github.com/tnc1997/spoilt-supper-lotto-game#using-your-own-card-images),
with images for some cards, not all, at least one image that isn't 5:8, and
an image that isn't named after a card, e.g. `holiday.png`.

- [ ] The setup screen asks "Do you have your own card images?", with a
      **Choose card images** button.
- [ ] Pressing it opens the browser's file picker. Choosing every file in
      the folder shows "Using your images of *N* cards.", with *N* the
      number of cards with images.
- [ ] Choosing a single matching file shows "Using your image of 1 card."
- [ ] In a game, cards with an image show it, and the rest show their
      placeholder. An image that isn't 5:8 is cropped from its centre, not
      stretched.
- [ ] Choosing images again replaces the old ones.
- [ ] Choosing only images that aren't named after a card, e.g.
      `holiday.png`, shows "None of the files you chose are named after a
      card, so your card images are unchanged.", and the previous images are
      kept. The file picker only offers `.png`, `.jpg`, `.jpeg` and `.webp`
      files.
- [ ] Cancelling the file picker keeps the previous images, with no message.
- [ ] A damaged image, e.g. a text file renamed to `fish-fingers.png`, is
      shown as a placeholder, the other images still show, and the "Using
      your images of *N* cards." count leaves it out.
- [ ] After reloading the page, the images are gone and every card shows its
      placeholder.

## Desktop Screen Sizes

Play a few turns, including a **Place**/**Discard** choice and a Spoilt
card, at each size. Resize the browser window to each size, or use the
developer tools' device toolbar with a custom size.

- [ ] 1280×720
- [ ] 1366×768
- [ ] 1920×1080
- [ ] 2560×1440

At every size:

- [ ] Nothing overflows or is cut off on the game screen. The plate and
      piles grow to fill large windows, and their cards stay the same size
      as each other. In windows too short for the plate and piles at their
      smallest readable size, about 900 pixels or less, e.g. at 1280×720
      and 1366×768, the game screen scrolls instead of shrinking them
      further; at larger sizes, it doesn't scroll.
- [ ] The setup screen's fields stay a readable width, centred, rather than
      stretching across a wide window.
- [ ] **Place**, **Discard** and **Play again** stay full size below the
      table.

And also:

- [ ] Resizing the window during a game, down to as narrow as the browser
      allows and back, reflows the layout without losing the game's state,
      including mid-animation.
- [ ] At 360×740, a phone held upright, the plate is laid out like a place
      setting: the vegetable, the main and the carbohydrate in a row, with
      the dessert and the drink above them at the corners. The draw and
      discard piles are above the plate. The names on the
      cards are at least 12 pixels, and a card placed slides into its slot.
      From 600 pixels wide, the plate is back in one row.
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

- [ ] A whole game, including a **Place**/**Discard** choice and **Play
      again**, can be played by tapping alone, dragging to scroll.
- [ ] Every button, the player count and the draw and discard piles are
      easy to tap first time, without hitting a neighbouring control.
- [ ] Tapping a pile draws one card; tapping it again while that card is
      in play does nothing.
- [ ] Each turn starts at the top of the game screen, showing whose turn it
      is, with the draw and discard piles, above the plate, fully in view.
- [ ] When **Place** and **Discard** appear, they're scrolled into view.
- [ ] At 360×640, a short phone held upright, the plate is scrolled into view
      as a card that can only be placed slides into its slot.
- [ ] At 740×360, a phone held sideways, the game can still be played by
      scrolling, and the cards are at least 90 pixels wide.

## Browsers

Run [Setup](#setup) and one full game, including a win, in each browser.

- [ ] Chrome
- [ ] Firefox

## Look and Feel

- [ ] The theme is red: the **Play**, **Start**, **Place** and **Play
      again** buttons, the text of **Choose card images** and **Discard**,
      and the card back on the draw pile.
- [ ] Each category's placeholder cards have their own colour, and none is
      easily confused with the red card back.
- [ ] The duplicate-name error is clearly an error, despite its red being
      close to the theme's.
- [ ] The "Spoilt Supper" title on the home screen and the "Spoilt!"
      callout use the Caprasimo font, a heavy, chunky display serif
      ([specimen](https://fonts.google.com/specimen/Caprasimo)). Everything
      else, including the turn heading and "*name* wins!", uses Fredoka, a
      rounded sans-serif
      ([specimen](https://fonts.google.com/specimen/Fredoka)).
- [ ] Cards turn over when drawn from the draw pile, then move smoothly to
      their slot or the discard pile.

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

- [ ] Drawn cards appear face up without turning over.
- [ ] A Spoilt card shows its "Spoilt!" callout without shaking.
- [ ] Played cards go straight to their slot or the discard pile without
      sliding, and the game can be played as normal.

## Native Builds

Run these on each of Android (real devices), Windows and Linux, using a
release build where possible, and note the devices and operating system
versions used. On Android, `flutter run --release` needs the upload key
described in `app/README.md`; `flutter run` doesn't.

- [ ] **Android:** full games with 2, 3 and 4 players, including computer
      players, each reach a winner.
- [ ] **Windows:** full games with 2, 3 and 4 players, including computer
      players, each reach a winner.
- [ ] **Linux:** full games with 2, 3 and 4 players, including computer
      players, each reach a winner.
- [ ] **Android:** **Choose card images** opens the system file picker.
      Selecting several files matches names regardless of case, ignoring other
      files, and cancelling keeps the previous images.
- [ ] **Windows:** **Choose card images** opens a file dialog. Selecting every
      file with Ctrl+A matches names regardless of case, ignoring other files,
      and cancelling keeps the previous images.
- [ ] **Linux:** **Choose card images** opens a file dialog. Selecting every
      file with Ctrl+A matches names regardless of case, including a file such
      as `Fish-Fingers.PNG`, and cancelling keeps the previous images.

### Android

- [ ] The app is named "Spoilt Supper", with the app icon, which isn't clipped
      by circle or squircle masks.
- [ ] On Android 13 or newer, the themed icon shows the knife and fork.
- [ ] On Android 12 or newer, launching goes from a red splash with the app
      icon to the app, with no white or black flash, in light and dark mode.
- [ ] On Android 7 to 11, using a device or emulator, the same is true of
      launching.
- [ ] During a game, the back button and the back gesture each show **Leave
      this game?**, and **Keep playing** and **Leave game** work.
- [ ] A whole game can be played by tapping and dragging alone, and stays
      usable with the text size at its largest.
- [ ] After choosing card images, the images show, and the app's
      `cache/file_picker` folder holds no copies (check with Android Studio's
      Device Explorer on a debug build).
- [ ] Edge to edge: in portrait and landscape, with both gesture and
      three-button navigation, on a screen with a display cutout, nothing on
      the home, setup and game screens is hidden behind the status bar,
      navigation bar or cutout, including after scrolling to either end and
      with the text size at its largest. The licences page is also clear of
      them.

### Windows

- [ ] The executable, taskbar and title bar show the app icon, and the window
      is titled "Spoilt Supper".
- [ ] The executable's **Properties** > **Details** show "Spoilt Supper" as
      the description and product name.
- [ ] The text uses the Caprasimo and Fredoka fonts.
- [ ] Clicking the app while the file dialog is open leaves the dialog in
      front.
- [ ] Resizing and maximising the window during a game keeps the table
      readable and every control reachable, including in a very small window.
- [ ] A whole game can be played with the keyboard alone, with visible focus.
- [ ] The app bar's back button during a game asks **Leave this game?**, and
      closing the window quits without asking.

### Linux

- [ ] The window is titled "Spoilt Supper", and under X11 it shows the app
      icon. On a Wayland session, run `GDK_BACKEND=x11 flutter run -d linux`
      in `app/` to check this through XWayland. No icon on native Wayland is
      expected.
- [ ] The text uses the Caprasimo and Fredoka fonts.
- [ ] Resizing and maximising the window during a game keeps the table
      readable and every control reachable, including in a very small window.
- [ ] A whole game can be played with the keyboard alone, with visible focus.
- [ ] The app bar's back button during a game asks **Leave this game?**, and
      closing the window quits without asking.
