#!/bin/bash
# Makes the graphical installer of Windows with NSIS and ImageMagick. Run it on Linux or in Git Bash:
#   native/windows/installer/make_installer.sh out/apheresis.exe THIRD-PARTY-NOTICES.txt out
set -euo pipefail
[ $# -eq 3 ] || { echo "usage: $0 <program> <notices> <folder>" >&2; exit 2; }
program=$(realpath "$1"); notices=$(realpath "$2"); mkdir -p "$3"; out=$(realpath "$3")
here=$(cd "$(dirname "$0")" && pwd); root=$(realpath "$here/../../..")
version=$(sed -n 's/^ *version: "\(.*\)".*/\1/p' "$root/package.blood")
art=$(mktemp -d); trap 'rm -rf "$art"' EXIT

convert -size 328x628 xc:'#111214' \( "$root/native/icon/256.png" -resize 200x200 \) -gravity center -composite \
    -type truecolor "BMP3:$art/side.bmp"
makensis -V2 -DPROGRAM="$program" -DNOTICES="$notices" -DROOT="$root" -DART="$art" -DVERSION="$version" \
    -DNUMBERS="${version%%-*}" -DOUT="$out/Apheresis-windows-setup.exe" "$here/apheresis.nsi"
echo "$out/Apheresis-windows-setup.exe"
