#!/usr/bin/env bash
# Rebuild the whole user-level rice on a fresh Kubuntu from this folder. No sudo.
#   bash ~/projects/kde-rice/setup.sh            # do it
#   bash ~/projects/kde-rice/setup.sh --dry-run  # only print what would happen
# Safe to re-run: links that are already right are skipped, anything it would
# replace is moved to the trash first (gio trash), never deleted.
# System parts (packages, Glass effect, GRUB/SDDM/Plymouth) are separate: see SETUP.md.
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"
S="$R/snapshots" L="$HOME/.local/share" C="$HOME/.config" Z="$HOME/.oh-my-zsh/custom"
DRY=0; [[ ${1:-} == --dry-run ]] && DRY=1
step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
run()  { if ((DRY)); then echo "  would: $*"; else "$@"; fi; }
trash_if() { [[ -e $1 || -L $1 ]] && run gio trash "$1" || true; }

link() {  # link <file in project> <live path>
  local src="$R/$1" dst="$2"
  [[ -e $src ]] || { echo "  MISSING $src"; return; }
  if [[ -L $dst && $(readlink "$dst") == "$src" ]]; then echo "  ok      $dst"; return; fi
  trash_if "$dst"; run mkdir -p "$(dirname "$dst")"; run ln -s "$src" "$dst"; echo "  linked  $dst"
}
restore() {  # restore <snapshot> <live path>: real copy, the app rewrites it
  if diff -rq --no-dereference "$S/$1" "$2" &>/dev/null; then echo "  ok      $2"; return; fi
  trash_if "$2"; run mkdir -p "$(dirname "$2")"; run cp -a "$S/$1" "$2"; echo "  copied  $2"
}

step "Missing packages"
need=()
for p in zsh bat glow chafa nano qt6-style-kvantum papirus-icon-theme git; do
  dpkg -s "$p" &>/dev/null || need+=("$p")
done
if ((${#need[@]})); then echo "  install first: sudo apt install ${need[*]}"; else echo "  all present"; fi

step "oh-my-zsh and plugins"
if [[ ! -d $HOME/.oh-my-zsh ]]; then
  echo "  oh-my-zsh not installed: install it (ohmyz.sh), then re-run this script"
else
  declare -A plug=(
    [zsh-autocomplete]=https://github.com/marlonrichert/zsh-autocomplete.git
    [zsh-autosuggestions]=https://github.com/zsh-users/zsh-autosuggestions
    [zsh-bat]=https://github.com/fdellwing/zsh-bat.git
    [zsh-history-substring-search]=https://github.com/zsh-users/zsh-history-substring-search
    [zsh-syntax-highlighting]=https://github.com/zsh-users/zsh-syntax-highlighting.git
  )
  for p in "${!plug[@]}"; do
    [[ -d $Z/plugins/$p ]] && echo "  ok      $p" || run git clone --depth 1 "${plug[$p]}" "$Z/plugins/$p"
  done
  link shell/neoglass.zsh-theme "$Z/themes/neoglass.zsh-theme"
  link shell/neoglass-keys.zsh  "$Z/neoglass-keys.zsh"
  if grep -q '^ZSH_THEME="neoglass"' "$HOME/.zshrc" 2>/dev/null; then echo "  ok      .zshrc theme/plugins"; else
    run sed -i 's/^ZSH_THEME=.*/ZSH_THEME="neoglass"/; s/^plugins=(.*/plugins=(git zsh-history-substring-search zsh-bat zsh-autocomplete zsh-syntax-highlighting zsh-autosuggestions)/' "$HOME/.zshrc"
    echo "  set     .zshrc theme + plugins"
  fi
fi

step "Terminal tools: nano, bat, glow"
link nano/nanorc               "$HOME/.nanorc"
link bat/config                "$C/bat/config"
link bat/themes/NeoGlass.tmTheme "$C/bat/themes/NeoGlass.tmTheme"
command -v batcat >/dev/null && run batcat cache --build >/dev/null

step "Launch wrappers (Ctrl+Alt+T / Win+E reuse the open window)"
link bin/konsole "$HOME/.local/bin/konsole"
link bin/dolphin "$HOME/.local/bin/dolphin"

step "Colors, app style, wallpaper, avatar"
link themes/Samurai.colors   "$L/color-schemes/Samurai.colors"
link themes/kvantum/Samurai  "$C/Kvantum/Samurai"
if ((DRY)); then echo "  would: set Kvantum theme=Samurai"; else
  mkdir -p "$C/Kvantum"; printf '[General]\ntheme=Samurai\n' > "$C/Kvantum/kvantum.kvconfig"; fi
link assets/wallpapers/samurai-two-swords.jpg "$L/wallpapers/Samurai/samurai-two-swords.jpg"
if ! cmp -s "$R/assets/avatar/avatar-R-round.png" "$HOME/.face" 2>/dev/null; then
  trash_if "$HOME/.face"; run cp "$R/assets/avatar/avatar-R-round.png" "$HOME/.face"; echo "  copied  ~/.face"
fi
[[ -L $HOME/.face.icon ]] || run ln -s .face "$HOME/.face.icon"

step "App-managed configs from snapshots/"
restore konsole                          "$L/konsole"
restore kxmlgui5-konsole                 "$L/kxmlgui5/konsole"
restore konsolerc                        "$C/konsolerc"
restore kwinrulesrc                      "$C/kwinrulesrc"
restore desktoptheme-WhiteSurLiquid-dark "$L/plasma/desktoptheme/WhiteSurLiquid-dark"
restore lnf-org.kde.breezedark.desktop   "$L/plasma/look-and-feel/org.kde.breezedark.desktop"
if [[ -f $L/icons/Papirus-Dark-Pink/index.theme ]]; then echo "  ok      $L/icons/Papirus-Dark-Pink"; else
  trash_if "$L/icons/Papirus-Dark-Pink"
  run mkdir -p "$L/icons"; run tar -C "$L/icons" -xzf "$S/icons-Papirus-Dark-Pink.tar.gz"; echo "  unpacked icons"
fi
# merge the rice's kwinrc sections without touching monitor/tiling state
if ((DRY)); then echo "  would: merge kwinrc.rice into kwinrc"; else
  sec=""; while IFS= read -r line; do
    if [[ $line =~ ^\[(.*)\]$ ]]; then sec=${BASH_REMATCH[1]}
    elif [[ $line == *=* ]]; then kwriteconfig6 --file kwinrc --group "$sec" --key "${line%%=*}" "${line#*=}"; fi
  done < "$S/kwinrc.rice"; echo "  merged  kwinrc"
fi

step "Apply the look"
if ((DRY)); then echo "  would: apply color scheme, Plasma theme, icons, Kvantum, wallpaper"; else
  plasma-apply-colorscheme Samurai || true
  plasma-apply-desktoptheme WhiteSurLiquid-dark || true
  kwriteconfig6 --file kdeglobals --group KDE   --key LookAndFeelPackage org.kde.breezedark.desktop
  kwriteconfig6 --file kdeglobals --group KDE   --key widgetStyle kvantum
  kwriteconfig6 --file kdeglobals --group Icons --key Theme Papirus-Dark-Pink
  plasma-apply-wallpaperimage "$L/wallpapers/Samurai/samurai-two-swords.jpg" || true
  for f in "$HOME"/.cache/icon-cache.kcache "$HOME"/.cache/plasma_theme_*.kcache; do [[ -e $f ]] && gio trash "$f"; done  # rebuilt on login
  qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
fi

step "Done"
cat <<'EOT'
  Log out and back in so every app picks up the style and icons.
  Still manual / sudo (see SETUP.md):
    - Glass blur effect:  build src/kwin-effects-glass
    - Boot + login:       sudo bash boot/install.sh
    - Account picture for the lock screen: Settings > Users (or busctl, SETUP.md)
EOT
