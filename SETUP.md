# Rebuilding the rice from zero

Starting point: a fresh **Kubuntu (Plasma 6, Wayland)** install, logged in as your user.
Total time is about 20 minutes, most of it compiling the blur effect.
The order matters, because later steps assume the earlier ones are done.

## 0. Get this folder back

Clone this repo to `~/projects/kde-rice/` (scripts and configs expect that path, via `~`/`$HOME`).

```bash
git clone https://github.com/<you>/kde-rice ~/projects/kde-rice
git clone https://github.com/4v3ngR/kwin-effects-glass ~/projects/kde-rice/src/kwin-effects-glass
```

**Not in the repo** (copyright / private, see `.gitignore`): the wallpaper and the boot/login backgrounds
made from it, and `backups/`. Put your own wallpaper at `assets/wallpapers/samurai-two-swords.jpg`, then
run `python3 boot/build_grub_theme.py` (it regenerates the GRUB/SDDM backgrounds).

## 1. Packages (sudo)

```bash
sudo apt install zsh git bat glow chafa nano qt6-style-kvantum papirus-icon-theme \
     cmake g++ extra-cmake-modules kwin-dev gettext python3-pil
chsh -s /usr/bin/zsh
```

Install oh-my-zsh from <https://ohmyz.sh> (it writes `~/.zshrc`).

## 2. Plasma theme base

In **System Settings → Colors & Themes → Plasma Style → Get New**, install **WhiteSur Liquid dark**.
`setup.sh` then overwrites it with the modified copy from `snapshots/` (magenta highlights, gradient
popups, colors that follow the Samurai scheme).

## 3. Everything user-level: one script

```bash
bash ~/projects/kde-rice/setup.sh --dry-run   # look first
bash ~/projects/kde-rice/setup.sh
```

It does all of this, without sudo. It is safe to re-run, and anything it replaces goes to the trash:

| Piece | How |
|---|---|
| zsh plugins (autocomplete, autosuggestions, syntax highlighting, history search, zsh-bat) | git clone into `~/.oh-my-zsh/custom/plugins` |
| prompt + key bindings + `cat` (bat for code, glow for Markdown) | symlinks to `shell/` |
| nano, bat, glow styles | symlinks to `nano/`, `bat/`, `glow/` |
| Ctrl+Alt+T / Win+E open a tab in the existing window | symlinks `~/.local/bin/{konsole,dolphin}` → `bin/` |
| Samurai color scheme + Kvantum app style | symlinks to `themes/` |
| wallpaper, avatar `~/.face` | symlink / copy from `assets/` |
| Konsole profile/colors/tab keys, KWin window rules, Plasma theme, logout screen with Lock button, pink Papirus icons | copied from `snapshots/` (apps rewrite these files, so they can't be symlinks) |
| Glass effect settings | merged into `~/.config/kwinrc` |
| apply color scheme, Plasma theme, icons, widget style, wallpaper | `plasma-apply-*`, `kwriteconfig6` |

Then **log out and back in**.

## 4. Glass blur effect (sudo, compiled)

```bash
cd ~/projects/kde-rice/src/kwin-effects-glass
rm -rf build && cmake -B build -DCMAKE_INSTALL_PREFIX=/usr && cmake --build build -j
sudo cmake --install build
```

Then in **System Settings → Window Management → Desktop Effects**, enable **Glass** and disable
the stock **Blur**. Its settings are already in `kwinrc` from step 3. **Rebuild after every
KWin/Plasma update**, or the blur disappears (the source is upstream `4v3ngR/kwin-effects-glass`).

## 5. Keyboard shortcuts (GUI only)

In **System Settings → Shortcuts**, check that Konsole is on Ctrl+Alt+T and Dolphin on Meta+E. Both launch
through the `~/.local/bin` wrappers because `~/.local/bin` comes first in `PATH`.
Set them in the GUI only, and never through kglobalaccel D-Bus calls, which crashed KWin before.

## 6. Account picture on lock screen and SDDM

`setup.sh` puts it in `~/.face`. To make it system-wide (SDDM reads AccountsService), either pick it in
**System Settings → Users**, or:

```bash
busctl call org.freedesktop.Accounts /org/freedesktop/Accounts/User$(id -u) \
  org.freedesktop.Accounts.User SetIconFile s ~/projects/kde-rice/assets/avatar/avatar-R-round.png
```

## 7. Boot and login screens (sudo, run yourself)

```bash
python3 ~/projects/kde-rice/boot/build_grub_theme.py      # regenerate GRUB theme images
python3 ~/projects/kde-rice/boot/plymouth/build_plymouth_theme.py
sudo bash ~/projects/kde-rice/boot/install.sh             # GRUB + SDDM + Plymouth, with backups
```

To undo: `sudo bash ~/projects/kde-rice/boot/uninstall.sh`. If the login screen breaks: press Ctrl+Alt+F3, log in,
`sudo rm /etc/sddm.conf.d/zz-neoglass.conf && sudo systemctl restart sddm`.
Windows' boot entry and the EFI partition are never touched.

## 8. Check

- Konsole: two-line prompt; `cat README.md` renders magenta/teal Markdown; `cat file.py` shows bat colors.
- Dolphin: translucent navy toolbar and menus, magenta selection, pink folders.
- Win+E twice: one window, two tabs.
- Logout screen (Ctrl+Alt+Del): has a Lock button.
- Reboot: NeoGlass GRUB, then splash, then the SDDM login with the round R avatar.

## Keeping this document true

When you change something in a GUI that lives in `snapshots/` (Konsole profile, window rules, Glass
settings…), run `bash ~/projects/kde-rice/snapshots/snapshot.sh` so a rebuild gets the new state.
