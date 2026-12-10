#!/usr/bin/env bash
# Undo the NeoGlass boot + login install. Run with: sudo bash ~/projects/kde-rice/boot/uninstall.sh
set -uo pipefail
[[ $EUID -eq 0 ]] || { echo "Run with sudo: sudo bash $0"; exit 1; }
step() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

step "GRUB: removing theme + settings"
rm -f /etc/default/grub.d/99-neoglass.cfg
rm -rf /boot/grub/themes/neoglass
update-grub

step "SDDM: back to the previous login theme"
rm -f /etc/sddm.conf.d/zz-neoglass.conf
rm -rf /usr/share/sddm/themes/neoglass

step "Plymouth: back to Kubuntu logo splash"
update-alternatives --remove default.plymouth /usr/share/plymouth/themes/neoglass/neoglass.plymouth 2>/dev/null || true
update-alternatives --set default.plymouth /usr/share/plymouth/themes/kubuntu-logo/kubuntu-logo.plymouth 2>/dev/null || update-alternatives --auto default.plymouth
rm -rf /usr/share/plymouth/themes/neoglass
update-initramfs -u

step "Undone. Reboot to confirm."
