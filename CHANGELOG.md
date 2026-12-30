## [0.4.2] - 2026-12-30

### ⚙️ Miscellaneous Tasks

- Attach a Linux .deb package to each release (#274)
- Attach a Windows setup program to each release (#275)
- Name Build workflow artifacts like release files (#277)
- *(app)* Depend on the graphics libraries in the .deb (#279)
## [0.4.1] - 2026-12-29

### ⚙️ Miscellaneous Tasks

- Attach a Linux archive to each release (#270)
- Attach a Windows archive to each release (#271)
## [0.4.0] - 2026-12-28

### 🚀 Features

- *(app)* Confirm before leaving an unfinished game (#250)
- *(app)* Add native app icons and splash screens (#258)
- *(app)* Add a privacy policy and link to it (#266)

### 🐛 Bug Fixes

- *(app)* Keep the screens clear of system bars and cutouts (#251)
- *(app)* Delete the file picker's cached copies of card images (#253)

### 📚 Documentation

- *(quality-assurance)* Add checks for the native builds (#259)
- *(quality-assurance)* Say how to check the icon on Wayland (#260)
- *(quality-assurance)* Drop checks that automated tests cover (#262)
- *(quality-assurance)* Give a smallest width for resizing (#264)
- *(quality-assurance)* Group native build checks by platform (#267)

### ⚙️ Miscellaneous Tasks

- Add a format check and a shared setup action (#257)
- Upload the built apps from the build workflow (#263)
- Build a signed Android AAB and APK when deploying (#265)

### 💼 Other

- *(app)* Add the Android platform (#249)
- *(app)* Add the Windows and Linux platforms (#255)
## [0.3.0] - 2026-12-23

### 🚀 Features

- *(game_engine)* Define the AiStrategy interface (#234)
- *(game_engine)* Add the baseline AI strategy (#235)
- *(app)* Play computer players' turns at a readable pace (#236)
- *(app)* Let computers take seats 2 to 4 (#237)
- *(app)* Show which players are computers (#238)

### 📚 Documentation

- *(quality-assurance)* Check how computer players take turns (#241)
- *(quality-assurance)* Apply lessons from the v0.3.0 run (#243)

### 🧪 Testing

- *(app)* Cover computer players' choices and setup switches (#239)
- *(game_engine)* Simulate full games between computer players (#240)
- *(app)* Cover the home and setup screen reader labels (#246)
## [0.2.0] - 2026-12-19

### 🚀 Features

- *(app)* Summarise the other players' plates on the game screen (#218)
- *(app)* Lay the plate out like a place setting on phones (#222)
- *(app)* Keep the installed app's theme colour and allow landscape (#226)
- *(app)* Let the web app open offline (#227)
- *(app)* Keep the table's cards readable at large text sizes (#228)
- *(app)* Show the piles above the plate on phones (#229)

### 🐛 Bug Fixes

- *(app)* Use card images that the browser is slow to hand over (#232)
- *(app)* Hold drawn cards for the whole moment with reduced motion (#233)

### 📚 Documentation

- Add phone and touch checks to the quality assurance checklist (#225)

### 🚜 Refactor

- *(app)* Centralise the category colour shades in CategoryColor (#220)

### ⚙️ Miscellaneous Tasks

- *(deploy)* Deploy only released versions of the web app (#217)
- Build the web app with WebAssembly (#221)
## [0.1.0] - 2026-12-08

### 🚀 Features

- Apply Fredoka and Caprasimo fonts to the app text theme (#118)
- [**breaking**] Define Category enum (#119)
- Define Card model (id, type, category, name) (#120)
- Define Player and Plate models (#121)
- Construct full 30-card deck from Appendix A data (#122)
- Implement Fisher-Yates shuffle utility (#123)
- *(game_engine)* Add GameController holding the game state (#125)
- *(game_engine)* Add drawing from the draw pile (#128)
- *(game_engine)* Add drawing from the discard pile (#129)
- *(game_engine)* Add placing or discarding the drawn card (#130)
- *(game_engine)* Play spoiled cards into empty plate slots (#131)
- *(game_engine)* Reshuffle the discard pile into the draw pile (#132)
- *(game_engine)* Detect a player winning with a full plate (#133)
- *(game_engine)* Pass the turn to the next player after a play (#134)
- *(app)* Expose the game engine state through GameScope (#135)
- *(game_engine)* Expose a read-only Game interface for the UI (#138)
- *(game_engine)* Make Plate immutable and move it off Player (#139)
- *(app)* Add the default placeholder card widget (#141)
- *(app)* Map each card to its image name (#143)
- *(app)* Load the player's own card images (#144)
- *(app)* Add the home screen with the game title (#146)
- *(app)* Add the player-count selector (#147)
- *(app)* Add optional player naming (#148)
- *(app)* Start the game from the setup screen (#149)
- *(app)* Choose card images from the setup screen (#151)
- *(app)* Show the current player's place-setting plate (#152)
- *(app)* Show the draw pile with the number of cards left (#153)
- *(app)* Show the discard pile with its top card face up (#154)
- *(app)* Show whose turn it is as a live headline (#157)
- *(app)* Turn the drawn card face up and let it be played (#158)
- *(app)* Shake a Spoiled card and call it out as it's revealed (#163)
- *(app)* Slide a placed card into its slot on the plate (#164)
- *(app)* Slide a discarded card onto the discard pile (#165)
- *(app)* Scale the game board to fill the screen (#166)
- *(app)* Log cards played and announce them with the turn (#169)
- *(app)* Show a win screen once a player has won (#170)
- *(app)* Add a play again button to the win screen (#172)
- *(app)* Show the winner on the game screen (#173)
- *(app)* Add an app icon and splash screen (#175)
- *(app)* Switch the theme to a red fidelity colour scheme (#179)
- *(app)* Open the licences page from the home screen (#208)

### 🐛 Bug Fixes

- Refill the draw pile as soon as it runs out (#156)
- *(app)* Line up the drawn card with the draw and discard piles (#161)
- Show a card drawn from the discard pile face up at once (#162)
- *(app)* Centre the game screen in wide windows (#196)
- *(app)* Show the red background from the first paint (#197)
- *(app)* Keep the game table readable when zoomed in (#198)
- *(app)* Mark the selected player count with a check mark (#200)
- *(app)* Show Material 3's focus ring on piles and buttons (#202)
- *(app)* Mark a name field with an error as invalid (#203)
- *(app)* Keep keyboard focus off the back button after a move (#204)
- *(app)* Use British English for Flutter's built-in text (#210)
- *(app)* Bring the game screen's actions and turn into view (#211)

### 📚 Documentation

- Add initial specification and issue backlog
- Remove issue backlog from specification
- Add comprehensive readme files
- Document using your own card images in the README (#145)
- Reserve Caprasimo for the title and Spoilt callout only (#184)
- Add a manual quality assurance checklist (#182)
- Run the quality assurance checklist in the milestone's issue (#195)

### ⚡ Performance

- *(app)* Bundle the Caprasimo and Fredoka fonts (#205)

### 🚜 Refactor

- *(app)* Split the plate and piles into a Table widget (#168)
- Rename Spoiled to Spoilt throughout (#177)

### 🧪 Testing

- Extend game_engine unit tests (#124)
- *(game_engine)* Cover every rule branch, one expect per test (#140)
- *(app)* Build the unreadable file's path with the platform separator (#181)

### ⚙️ Miscellaneous Tasks

- Add placeholder files to app and game_engine directories
- Scaffold initial web app project
- Add license
- Configure analysis options linter rules
- Add card scan cropping script (#116)
- Add build, test, and analyze workflows (#117)
- Fix failing Analyze and Test workflows (#127)
- Deploy the web app to GitHub Pages (#178)
- *(game_engine)* Remove the package's template leftovers (#214)
- *(release)* Add a workflow to release versions with git-cliff (#215)

### 💼 Other

- *(app)* Remove the unused cupertino_icons dependency (#201)
