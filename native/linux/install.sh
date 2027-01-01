#!/bin/bash
# The installer of Arch Linux and its family: a double click on it asks, installs the package beside it and
# offers to open the program. Debian and Ubuntu open their own package with a double click.
here=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
package=$(ls "$here"/apheresis-*.pkg.tar.zst 2>/dev/null | head -1)

case ${LANG:-en} in
es*) title="Instalador de Apheresis"; ask="Se instalará Apheresis en este equipo.\n\nTus fotos no se tocan. El sistema te pedirá la contraseña."
    wait="Instalando Apheresis…"; open="Apheresis está instalado.\n\n¿Quieres abrirlo ahora?"; failed="No se pudo instalar Apheresis."
    missing="Falta el paquete de Apheresis. Extrae todos los archivos en la misma carpeta."; other="Este instalador es para Arch Linux y derivados." ;;
*) title="Apheresis installer"; ask="Apheresis will be installed on this computer.\n\nYour photos are not touched. The system will ask for your password."
    wait="Installing Apheresis…"; open="Apheresis is installed.\n\nDo you want to open it now?"; failed="Apheresis could not be installed."
    missing="The package of Apheresis is missing. Extract all the files to the same folder."; other="This installer is for Arch Linux and its family." ;;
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
