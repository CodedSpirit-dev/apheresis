#!/bin/sh
# Makes Apheresis.app from a compiled program. Run it on a Mac:
#   native/macos/bundle/make_app.sh out/apheresis out
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <program> <folder>" >&2; exit 2; }
program=$1
app=$2/Apheresis.app
here=$(cd "$(dirname "$0")" && pwd)
# Apple accepts only numbers in a version.
version=$(sed -n 's/^ *version: "\([0-9.]*\).*/\1/p' "$here/../../../package.blood")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir "$work/Apheresis.iconset"
clang -fobjc-arc -framework AppKit "$here/icon.m" -o "$work/icon"
"$work/icon" "$work/Apheresis.iconset"

rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources/en.lproj" "$app/Contents/Resources/es.lproj"
iconutil -c icns "$work/Apheresis.iconset" -o "$app/Contents/Resources/Apheresis.icns"
sed "s/VERSION/$version/" "$here/Info.plist" > "$app/Contents/Info.plist"
cp "$program" "$app/Contents/MacOS/apheresis"
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "$app"
