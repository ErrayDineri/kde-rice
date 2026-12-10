#!/usr/bin/env bash
# NeoGlass refresh: re-copies the GRUB + SDDM themes and GRUB settings only.
# (Plymouth / initramfs untouched.)  Run with:  sudo bash ~/projects/kde-rice/boot/update.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo: sudo bash $0"; exit 1; }
SRC="$(cd "$(dirname "$0")" && pwd)"
for d in grub/neoglass sddm/neoglass; do [[ -d "$SRC/$d" ]] || { echo "Missing $SRC/$d"; exit 1; }; done

cp -a /boot/grub/grub.cfg "$SRC/grub.cfg.before-update"; chown "${SUDO_USER:-root}": "$SRC/grub.cfg.before-update"

rm -rf /boot/grub/themes/neoglass && cp -r "$SRC/grub/neoglass" /boot/grub/themes/neoglass
chown -R root:root /boot/grub/themes/neoglass && chmod -R u=rwX,go=rX /boot/grub/themes/neoglass

cat > /etc/default/grub.d/99-neoglass.cfg <<'CFG'
# NeoGlass (remove this file + run update-grub to undo)
GRUB_THEME="/boot/grub/themes/neoglass/theme.txt"
GRUB_GFXMODE=auto
GRUB_DISABLE_MEMTEST=true
GRUB_TIMEOUT_STYLE=menu
GRUB_TIMEOUT=30
GRUB_DEFAULT=0
CFG
update-grub
grub-script-check /boot/grub/grub.cfg && echo "grub.cfg syntax OK"

rm -rf /usr/share/sddm/themes/neoglass && cp -r "$SRC/sddm/neoglass" /usr/share/sddm/themes/neoglass
chown -R root:root /usr/share/sddm/themes/neoglass && chmod -R u=rwX,go=rX /usr/share/sddm/themes/neoglass

echo; echo "Done. Reboot to see GRUB; log out to see the login screen."
echo "If the login screen misbehaves: Ctrl+Alt+F3, log in, then:"
echo "    sudo rm /etc/sddm.conf.d/zz-neoglass.conf && sudo systemctl restart sddm"
