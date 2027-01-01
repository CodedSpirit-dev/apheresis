#!/bin/bash
# The installer of Arch Linux and the systems based on it. After a double click, it asks the user and installs the
# package in its folder. Then it asks if it must open the program. Debian and Ubuntu open their own package with a
# double click.
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
package=$(ls "$here"/apheresis-*.pkg.tar.zst 2>/dev/null | head -1)

case ${LANG:-en} in
es*) title="Instalador de Apheresis"; ask="Este programa instala Apheresis en esta computadora.\n\nEl instalador no cambia las fotos. El sistema pide la contraseña."
    wait="La instalación de Apheresis está en curso…"; open="Apheresis está instalado.\n\n¿Abrir Apheresis ahora?"; failed="No es posible instalar Apheresis."
    missing="Falta el paquete de Apheresis. Extraer todos los archivos en la misma carpeta."; other="Este instalador es solo para Arch Linux y los sistemas derivados." ;;
*) title="Apheresis installer"; ask="This program installs Apheresis on this computer.\n\nThe installer does not change your photos. The system asks for your password."
    wait="The installation of Apheresis is in progress…"; open="Apheresis is installed.\n\nOpen Apheresis now?"; failed="It was not possible to install Apheresis."
    missing="The package of Apheresis is missing. Extract all the files to the same folder."; other="This installer is only for Arch Linux and the systems based on it." ;;
esac

if command -v kdialog >/dev/null; then
    question() { kdialog --title "$title" --icon "$here/apheresis.png" --yesno "$1"; }
    problem() { kdialog --title "$title" --error "$1"; }
    notice() { kdialog --title "$title" --passivepopup "$1" 20; }
elif command -v zenity >/dev/null; then
    question() { zenity --question --title "$title" --text "$1"; }
    problem() { zenity --error --no-markup --title "$title" --text "$1"; }
    notice() { zenity --notification --text "$1"; }
else
    question() { printf '%b [y/N] ' "$1"; read -r answer; [[ $answer == [yYsS]* ]]; }
    problem() { printf '%b\n' "$1" >&2; }
    notice() { echo "$1"; }
fi

[ -n "$package" ] || { problem "$missing"; exit 1; }
command -v pacman >/dev/null || { problem "$other"; exit 1; }
question "$ask" || exit 0
notice "$wait" &
log=$(mktemp); trap 'rm -f "$log"' EXIT
if ! pkexec pacman -U --noconfirm "$package" >"$log" 2>&1; then
    problem "$failed\n\n$(tail -5 "$log")"
    exit 1
fi
if question "$open"; then setsid apheresis >/dev/null 2>&1 & fi
