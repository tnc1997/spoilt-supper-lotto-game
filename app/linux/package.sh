#!/usr/bin/env bash
# Packages the built Linux app, for the Build and Deploy workflows. It only makes
# the .deb for now.
# Run from the repository root, after `flutter build linux`.
#
# Usage: app/linux/package.sh <version> <output.deb>
set -euo pipefail

version=$1
output=$2
package="$(mktemp -d)/deb"

install -D -m 644 -t "$package/usr/share/applications" app/linux/app.thomasclark.spoiltsupper.desktop
install -D -m 644 app/linux/runner/resources/app_icon.png "$package/usr/share/icons/hicolor/256x256/apps/app.thomasclark.spoiltsupper.png"
mkdir "$package/DEBIAN" "$package/opt"
cp -r app/build/linux/x64/release/bundle "$package/opt/spoilt-supper"
# Newer releases' libgtk-3-0t64 also satisfies libgtk-3-0.
printf '%s\n' \
  "Package: spoilt-supper" \
  "Version: $version" \
  "Architecture: amd64" \
  "Installed-Size: $(du -sk --exclude=DEBIAN "$package" | cut -f1)" \
  "Maintainer: Spoilt Supper <spoiltsupper@thomasclark.app>" \
  "Depends: libc6 (>= 2.35), libgtk-3-0" \
  "Section: games" \
  "Priority: optional" \
  "Description: Race to build a complete meal while avoiding the spoilt cards" \
  > "$package/DEBIAN/control"
dpkg-deb --build --root-owner-group "$package" "$output"
