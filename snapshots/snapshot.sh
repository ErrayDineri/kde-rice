#!/usr/bin/env bash
# Copy the app-managed configs (the ones apps rewrite, so they can't be symlinks)
# from their live locations into this folder. Run after changing any of them in
# the GUI, so setup.sh can restore the current state on a fresh install.
set -euo pipefail
S="$(cd "$(dirname "$0")" && pwd)"
L=$HOME/.local/share C=$HOME/.config

rm -rf "$S/konsole" "$S/kxmlgui5-konsole" "$S/desktoptheme-WhiteSurLiquid-dark" "$S/lnf-org.kde.breezedark.desktop"
cp -a "$L/konsole"                                   "$S/konsole"
cp -a "$L/kxmlgui5/konsole"                          "$S/kxmlgui5-konsole"
cp -a "$L/plasma/desktoptheme/WhiteSurLiquid-dark"   "$S/desktoptheme-WhiteSurLiquid-dark"
cp -a "$L/plasma/look-and-feel/org.kde.breezedark.desktop" "$S/lnf-org.kde.breezedark.desktop"
# icon theme is mostly symlinks into /usr/share/icons/Papirus: keep them as links
tar -C "$L/icons" -czf "$S/icons-Papirus-Dark-Pink.tar.gz" Papirus-Dark-Pink

cp -a "$C/konsolerc" "$C/kwinrulesrc" "$S/"
# kwinrc: only the rice's sections, not monitor/tiling state
awk '/^\[/{keep = ($0=="[Plugins]" || $0=="[Effect-blurplus]" || $0=="[org.kde.kdecoration2]")} keep' \
    "$C/kwinrc" > "$S/kwinrc.rice"
# the global look selections (theme names), for reference and setup.sh
grep -E '^(ColorScheme|widgetStyle|LookAndFeelPackage)=' "$C/kdeglobals" > "$S/kdeglobals.rice" || true
grep -A1 '^\[Icons\]' "$C/kdeglobals" | grep '^Theme=' >> "$S/kdeglobals.rice" || true
echo "snapshots updated in $S"
