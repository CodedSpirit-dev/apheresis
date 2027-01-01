#!/bin/bash
# Makes the packages of Debian, Ubuntu and Arch Linux from a compiled program. Run it on Linux:
#   native/linux/make_packages.sh out/apheresis /opt/wgpu/lib/libwgpu_native.so THIRD-PARTY-NOTICES.txt out
set -euo pipefail
[ $# -eq 4 ] || { echo "usage: $0 <program> <libwgpu_native.so> <notices> <folder>" >&2; exit 2; }
program=$(realpath "$1"); wgpu=$(realpath "$2"); notices=$(realpath "$3"); mkdir -p "$4"; out=$(realpath "$4")
here=$(cd "$(dirname "$0")" && pwd); root=$here/../..
version=$(sed -n 's/^ *version: "\(.*\)".*/\1/p' "$root/package.blood")
about="Review, rate and organize photos"
site=https://github.com/CodedSpirit-dev/apheresis
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
umask 022

# The files are the same for all the distributions. The program finds its library in its own folder.
tree=$work/tree
install -Dm755 "$program" "$tree/usr/lib/apheresis/apheresis"
install -Dm644 "$wgpu" "$tree/usr/lib/apheresis/libwgpu_native.so"
strip --strip-unneeded "$tree/usr/lib/apheresis/libwgpu_native.so"
mkdir -p "$tree/usr/bin"; ln -s ../lib/apheresis/apheresis "$tree/usr/bin/apheresis"
install -Dm644 "$here/apheresis.desktop" "$tree/usr/share/applications/apheresis.desktop"
for size in 16 32 64 128 256 512; do
    install -Dm644 "$root/native/icon/$size.png" "$tree/usr/share/icons/hicolor/${size}x$size/apps/apheresis.png"
done
size_kb=$(du -sk "$tree" | cut -f1)

make_deb() {
    local deb=$work/deb file="$out/apheresis_${version/-/\~}_amd64.deb"
    cp -a "$tree" "$deb"
    install -Dm644 "$root/LICENSE.md" "$deb/usr/share/doc/apheresis/copyright"
    install -m644 "$root/NOTICE" "$notices" "$deb/usr/share/doc/apheresis/"
    mkdir "$deb/DEBIAN"
    # Debian puts `0.1.1~alpha` before `0.1.1`.
    cat > "$deb/DEBIAN/control" <<X
Package: apheresis
Version: ${version/-/\~}
Architecture: amd64
Maintainer: CodedSpirit-dev <96750594+CodedSpirit-dev@users.noreply.github.com>
Installed-Size: $size_kb
Depends: libc6 (>= 2.38), libwayland-client0, libxkbcommon0, libxcb1, libxcb-randr0, libfontconfig1, libfreetype6, libharfbuzz0b, libvulkan1, mesa-vulkan-drivers | vulkan-icd, zenity | kdialog, libheif1, libheif-plugin-libde265
Recommends: libsecret-1-0
Section: graphics
Priority: optional
Homepage: $site
Description: $about
 Apheresis makes groups of similar photos and compares them side by side.
 It writes the stars and the metadata adjacent to the originals.
 It writes metadata in an original only if the user selects that option.
 It never deletes the originals.
X
    dpkg-deb --root-owner-group -Zxz --build "$deb" "$file" >/dev/null
    echo "$file"
}

make_arch() {
    local arch=$work/arch file="$out/apheresis-${version/-/_}-1-x86_64.pkg.tar.zst"
    cp -a "$tree" "$arch"
    install -Dm644 "$root/LICENSE.md" "$arch/usr/share/licenses/apheresis/LICENSE.md"
    install -m644 "$root/NOTICE" "$notices" "$arch/usr/share/licenses/apheresis/"
    {
        printf '%s\n' "pkgname = apheresis" "pkgbase = apheresis" "pkgver = ${version/-/_}-1" "pkgdesc = $about" \
            "url = $site" "builddate = $(date +%s)" "packager = CodedSpirit-dev" "size = $((size_kb * 1024))" \
            "arch = x86_64" "license = LicenseRef-PolyForm-Shield-1.0.0"
        # Mesa draws with the processor in a virtual machine, or if the graphics card has no Vulkan driver.
        for need in glibc wayland libxkbcommon libxcb fontconfig freetype2 harfbuzz vulkan-icd-loader vulkan-swrast libheif libsecret; do
            echo "depend = $need"
        done
        printf 'optdepend = %s\n' "zenity: select folders on GNOME" "kdialog: select folders on Plasma"
    } > "$arch/.PKGINFO"
    (cd "$arch" && tar --owner=0 --group=0 --numeric-owner --zstd -cf "$file" .PKGINFO usr)
    echo "$file"

    # The folder that users download: the installer and the package together.
    local box=$work/Apheresis-arch-installer
    mkdir "$box"
    install -m755 "$here/install.sh" "$box/install-apheresis.sh"
    install -m644 "$file" "$root/native/icon/128.png" "$box/"
    mv "$box/128.png" "$box/apheresis.png"
    tar --owner=0 --group=0 --numeric-owner -C "$work" -czf "$out/Apheresis-arch-installer.tar.gz" Apheresis-arch-installer
    echo "$out/Apheresis-arch-installer.tar.gz"
}

make_deb
make_arch
