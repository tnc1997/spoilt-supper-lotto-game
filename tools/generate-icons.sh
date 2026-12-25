#!/usr/bin/env bash
#
# Renders the app icon (app/assets/icon/icon.svg) to:
#
# - the web app's favicon and PWA icons in app/web;
# - the Android launcher icons for Android 7, which has no adaptive icons;
# - the Windows and Linux icons;
# - the Google Play store icon and feature graphic in app/assets/play_store.
#
# The Android adaptive icon is a vector drawable,
# app/android/app/src/main/res/drawable/ic_launcher_foreground.xml, so only
# the SVG's path is copied into it. This expects the SVG to have a single
# path, on a 512px canvas.
#
# The icon's background is full bleed and its content sits within the
# maskable safe zone, so the regular and maskable icons are the same image.
#
# Usage:
#   ./tools/generate-icons.sh

set -euo pipefail

if ! command -v magick >/dev/null 2>&1; then
    echo "Could not find 'magick' on PATH. Install ImageMagick or open a new terminal so PATH picks it up." >&2
    exit 1
fi

tools_dir=$(dirname "$0")
source_path="$tools_dir/../app/assets/icon/icon.svg"
web_dir="$tools_dir/../app/web"
res_dir="$tools_dir/../app/android/app/src/main/res"
windows_dir="$tools_dir/../app/windows/runner/resources"
linux_dir="$tools_dir/../app/linux/runner/resources"
store_dir="$tools_dir/../app/assets/play_store"
font_path="$tools_dir/../app/assets/fonts/caprasimo/Caprasimo-Regular.ttf"

mkdir -p "$linux_dir" "$store_dir"

render() {
    local size=$1
    local output_path=$2

    # MSVG: uses ImageMagick's built-in SVG renderer, so the output doesn't
    # depend on which SVG renderers are installed. -depth 8 keeps the PNGs
    # 8-bit, and -strip leaves out metadata such as timestamps, so that
    # regenerating the icons only changes them if the design has.
    magick "MSVG:$source_path" -resize "${size}x${size}" -depth 8 -strip "$output_path"
    echo "$source_path -> $output_path"
}

foreground_path="$res_dir/drawable/ic_launcher_foreground.xml"
path_data=$(sed -n 's/.* d="\([^"]*\)".*/\1/p' "$source_path")
if [[ -z $path_data ]]; then
    echo "Could not find a single-line path in $source_path." >&2
    exit 1
fi
sed -i "s|android:pathData=\"[^\"]*\"|android:pathData=\"$path_data\"|" "$foreground_path"
echo "$source_path -> $foreground_path"

render 16 "$web_dir/favicon.png"
render 192 "$web_dir/icons/Icon-192.png"
render 512 "$web_dir/icons/Icon-512.png"
render 192 "$web_dir/icons/Icon-maskable-192.png"
render 512 "$web_dir/icons/Icon-maskable-512.png"
render 48 "$res_dir/mipmap-mdpi/ic_launcher.png"
render 72 "$res_dir/mipmap-hdpi/ic_launcher.png"
render 96 "$res_dir/mipmap-xhdpi/ic_launcher.png"
render 144 "$res_dir/mipmap-xxhdpi/ic_launcher.png"
render 192 "$res_dir/mipmap-xxxhdpi/ic_launcher.png"
render 256 "$linux_dir/app_icon.png"

magick "MSVG:$source_path" -depth 8 -strip \
    -define icon:auto-resize=256,64,48,32,24,16 "$windows_dir/app_icon.ico"
echo "$source_path -> $windows_dir/app_icon.ico"

# Google Play asks for a 32-bit store icon.
magick "MSVG:$source_path" -depth 8 -strip "PNG32:$store_dir/icon.png"
echo "$source_path -> $store_dir/icon.png"

# The feature graphic is the icon above the app's name, on the icon's
# background. Both are trimmed to what's drawn, so that the 68px gap between
# them matches the space above and below. Google Play doesn't allow it to be
# transparent.
magick -background "#DC3128" -gravity center \
    \( "MSVG:$source_path" -resize 400x400 -trim +repage \) \
    \( -fill "#FFFBFF" -font "$font_path" -pointsize 112 label:"Spoilt Supper" -trim +repage \) \
    -smush 68 -extent 1024x500 \
    -depth 8 -strip "PNG24:$store_dir/feature-graphic.png"
echo "$source_path -> $store_dir/feature-graphic.png"
