# Spoilt Supper — App

This is the Flutter client for **Spoilt Supper**, a from-scratch recreation
of the 1983 Orchard Toys / Macdonald 345 card game *Tummy Ache*. For the
project overview, roadmap, repository layout, and full design rationale, see
the [top-level README](../README.md) and
[`SPECIFICATION.md`](../SPECIFICATION.md).

This app is **not affiliated with, endorsed by, or sponsored by** Orchard
Toys or Macdonald 345 — see the top-level
[Assets & Copyright Policy](../README.md#assets--copyright-policy).

---

## Table of Contents

- [Current Status](#current-status)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
- [Web](#web)
- [Android](#android)
- [Windows](#windows)
- [Linux](#linux)
- [Icons](#icons)
- [Project Structure](#project-structure)
- [Client-Specific Design Notes](#client-specific-design-notes)

---

## Current Status

The app offers Pass & Play (2–4 players, one device) with computer
opponents, and builds for the web (as an installable PWA), Android, Windows
and Linux. Online multiplayer (v0.5.0) is tracked in the
[top-level README's roadmap](../README.md#roadmap).

The game logic (cards, categories, players, turn rules) lives in the
sibling [`packages/game_engine`](../packages/game_engine) package, kept
independent of Flutter/UI code so it can be reused by a future server
(v0.5.0) without a rewrite.

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK
  `^3.0.0`, bundled with Flutter)
- A web browser (Chrome recommended), to run the web app
- For Android, the Android toolchain — see [Android](#android)
- For Windows or Linux, the desktop toolchain — see [Windows](#windows) or
  [Linux](#linux)

Check your setup with:

```bash
flutter doctor
```

---

## Getting Started

From this `app/` directory:

```bash
# Fetch dependencies (including the local game_engine package)
flutter pub get

# Run tests
flutter test

# Analyze the code
flutter analyze
```

---

## Web

From this `app/` directory:

```bash
# Run in a browser
flutter run -d chrome

# Build a release web bundle
flutter build web
```

---

## Android

The Android app's ID is `app.thomasclark.spoiltsupper`.

### Set up the toolchain

Install [Android Studio](https://developer.android.com/studio), which
provides the Android SDK and can create emulators, and JDK 17 or newer. Then
accept the SDK licences and check the setup:

```bash
flutter doctor --android-licenses
flutter doctor
```

### Run on a device or emulator

Either connect a device with
[USB debugging](https://developer.android.com/studio/debug/dev-options)
turned on, or start an emulator:

```bash
flutter emulators
flutter emulators --launch <emulator id>
```

Then run the app:

```bash
flutter devices
flutter run -d <device id>
```

### Create the upload key

Release builds are signed with an upload key, and Google holds the app signing
key through
[Play App Signing](https://support.google.com/googleplay/android-developer/answer/9842756).
Debug builds don't need it.

Create the key once, outside the repository:

```bash
keytool -genkeypair -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` asks for one password, which protects both the keystore and the key,
as the keystore uses the default PKCS12 format. Then create
`app/android/key.properties`, with that password on both password lines:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=/home/<you>/upload-keystore.jks
```

Never commit this file or the keystore; `app/android/.gitignore` excludes
them. Back up the keystore and its passwords somewhere safe outside the
repository.

### Build the app bundle

From `app/`:

```bash
flutter build appbundle
```

The bundle is written to `build/app/outputs/bundle/release/app-release.aab`.
The build fails if `key.properties` is missing or incomplete.

The version name and version code come from `version:` in `pubspec.yaml`,
which the Release workflow sets. Google Play rejects a version code it has
already received, so uploading again needs a new patch release.

### Download the Android builds from a release

The Deploy workflow, which each release starts, builds a signed bundle and APKs
from the release tag and attaches them to the
[GitHub release](https://github.com/tnc1997/spoilt-supper-lotto-game/releases).
Upload `spoilt-supper-<version>-android.aab` to Google Play, and use the APKs
to install the app directly or for stores that need them. There's one APK for
each processor type:

- `spoilt-supper-<version>-android-arm64-v8a.apk`: most phones and tablets.
- `spoilt-supper-<version>-android-armeabi-v7a.apk`: older 32-bit devices.
- `spoilt-supper-<version>-android-x86_64.apk`: x86 devices and most emulators.

Running Deploy again on a tag replaces that release's files. On an older tag, it
also rolls the live web app back to that version, so run it on the latest tag
afterwards.

It needs two repository secrets, set once from the upload key:

```bash
base64 ~/upload-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD
```

The second command prompts for the password. The key's alias must be `upload`,
and its password must be the same as the keystore's.

---

## Windows

### Set up the toolchain

Install [Visual Studio](https://visualstudio.microsoft.com/) with the
**Desktop development with C++** workload, then check the setup:

```bash
flutter doctor
```

See [Flutter's Windows setup](https://docs.flutter.dev/platform-integration/windows/setup).

### Run

From `app/`:

```bash
flutter run -d windows
```

### Build

Flutter can't cross-compile desktop apps, so build the Windows app on Windows.
From `app/`:

```bash
flutter build windows
```

The app is written to `build/windows/x64/runner/Release/`, with
`spoilt_supper.exe` as its executable. On an Arm machine, `x64` is `arm64`.

The executable needs the libraries and `data` directory beside it, so copy the
whole folder to move the app.

The version comes from `version:` in `pubspec.yaml`, which the Release
workflow sets.

### Download the Windows build from a release

The Deploy workflow attaches a setup program,
`spoilt-supper-<version>-windows-x64.exe`, and an archive,
`spoilt-supper-<version>-windows-x64.zip`, to the
[GitHub release](https://github.com/tnc1997/spoilt-supper-lotto-game/releases).
Neither is code-signed, so Windows may warn that it's from an unknown
publisher; to run it anyway, choose **More info** > **Run anyway**.

To install the app, run the setup program. It asks whether to install for you
only, which is the default and needs no administrator rights, or for all
users, which does. Then open **Spoilt Supper** from the Start menu. To update
it, run a newer version's setup program.

To uninstall it, open **Settings** > **Apps** > **Installed apps** (**Apps &
features** on Windows 10), then choose **Uninstall** for **Spoilt Supper**.

To play without installing, extract the archive, then run `spoilt_supper.exe`
from the extracted folder.

The setup program is built with [Inno Setup](https://jrsoftware.org/isinfo.php)
from [`windows/installer.iss`](windows/installer.iss).

---

## Linux

### Set up the toolchain

On Debian-based distributions, such as Ubuntu, install these packages, then
check the setup:

```bash
sudo apt-get update
sudo apt-get install clang cmake libgtk-3-dev libstdc++-12-dev ninja-build pkg-config
flutter doctor
```

See [Flutter's Linux setup](https://docs.flutter.dev/platform-integration/linux/setup).

### Run

From `app/`:

```bash
flutter run -d linux
```

### Build

Flutter can't cross-compile desktop apps, so build the Linux app on Linux.
From `app/`:

```bash
flutter build linux
```

The app is written to `build/linux/x64/release/bundle/`, with `spoilt_supper`
as its executable. On an Arm machine, `x64` is `arm64`.

The executable needs the libraries and `data` directory beside it, so copy the
whole folder to move the app.

The Linux app has no version metadata.

### Download the Linux build from a release

The Deploy workflow attaches `spoilt-supper-<version>-linux-x86_64.deb` and
`spoilt-supper-<version>-linux-x86_64.tar.gz` to the
[GitHub release](https://github.com/tnc1997/spoilt-supper-lotto-game/releases).

On Debian, Ubuntu and distributions based on them, install the `.deb` package,
then open Spoilt Supper from the app launcher:

```bash
sudo apt install ./spoilt-supper-<version>-linux-x86_64.deb
```

To update, download and install the newer version the same way. To uninstall:

```bash
sudo apt remove spoilt-supper
```

On other distributions, extract the archive, then run the app:

```bash
tar -xzf spoilt-supper-<version>-linux-x86_64.tar.gz
./spoilt-supper-<version>-linux-x86_64/spoilt_supper
```

Both need glibc 2.35 or later and GTK 3. The package installs GTK 3 if it's
missing; most desktop distributions already include it.

---

## Icons

The app's icons and the Google Play store graphics are generated from
[`assets/icon/icon.svg`](assets/icon/icon.svg). After changing the design,
install [ImageMagick](https://imagemagick.org) and run this from the
repository root, then commit the results:

```sh
./tools/generate-icons.sh
```

Android's adaptive icon,
[`ic_launcher_foreground.xml`](android/app/src/main/res/drawable/ic_launcher_foreground.xml),
gets the SVG's path from the script, but its colour, like the other copies
listed in `icon.svg`, is changed by hand. Different versions of
ImageMagick smooth edges slightly differently, so images can change even if
the design hasn't.

---

## Project Structure

```
app/
├── android/            # Android project
├── assets/             # fonts, the app icon and store graphics
├── lib/
│   └── main.dart      # app entry point
├── linux/              # Linux project
├── web/                # web-specific assets (index.html, icons, manifest)
├── windows/            # Windows project
├── pubspec.yaml        # dependencies and Flutter configuration
└── README.md            # this file
```

---

## Client-Specific Design Notes

The state management approach, typography mapping, card art policy, and
runtime server configuration are documented once, in the top-level
[Key Technical Decisions](../README.md#key-technical-decisions) — this
avoids the two READMEs drifting out of sync. A couple of notes specific to
working in this Flutter client:

- No external state management package (e.g. Provider, Riverpod, Bloc) is
  used or should be added — see the top-level README for the
  `StatefulWidget` + `InheritedWidget` rationale.
- Typography is configured via Flutter's `TextTheme` — see the top-level
  README's typography mapping for which `TextTheme` role maps to which
  font and moment before adding new text styles.

For the asset and copyright rules that apply to any card art or data added
to this app, see the top-level
[Assets & Copyright Policy](../README.md#assets--copyright-policy).
