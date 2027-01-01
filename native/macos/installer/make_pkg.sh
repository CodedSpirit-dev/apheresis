#!/bin/sh
# Makes the graphical installer of macOS from Apheresis.app. Run it on a Mac:
#   native/macos/installer/make_pkg.sh out/Apheresis.app out
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <app> <folder>" >&2; exit 2; }
app=$1
out=$2/Apheresis-macos-arm64.pkg
here=$(cd "$(dirname "$0")" && pwd)
id=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
version=$(plutil -extract CFBundleShortVersionString raw "$app/Contents/Info.plist")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir "$work/root"
ditto "$app" "$work/root/Apheresis.app"
pkgbuild --analyze --root "$work/root" "$work/parts.plist" >/dev/null
# Without this line, the installer replaces a different copy of the program and does not use Applications.
plutil -replace 0.BundleIsRelocatable -bool NO "$work/parts.plist"
pkgbuild --root "$work/root" --component-plist "$work/parts.plist" --identifier "$id" --version "$version" \
    --install-location /Applications "$work/Apheresis.pkg" >/dev/null

mkdir "$work/texts"
cp -R "$here/en.lproj" "$here/es.lproj" "$work/texts/"
cp "$here/../../../LICENSE.md" "$work/texts/LICENSE.txt"
cp "$here/../../icon/128.png" "$work/texts/icon.png"
sed -e "s/IDENTIFIER/$id/g" -e "s/VERSION/$version/g" "$here/distribution.xml" > "$work/distribution.xml"
productbuild --distribution "$work/distribution.xml" --resources "$work/texts" --package-path "$work" "$out" >/dev/null
echo "$out"
