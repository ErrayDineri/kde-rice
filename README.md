# kde-rice

Everything behind this Kubuntu (KDE Plasma 6, Wayland) customization: the Samurai / NeoGlass look,
terminal tweaks, and boot + login screens. Files here are the source of truth; the places KDE and
other tools read from are symlinks back into this folder.

**Fresh install?** Follow [SETUP.md](SETUP.md) (`setup.sh` does all the user-level parts).
**Claude / rules for changes:** [CLAUDE.md](CLAUDE.md).

| Folder | What | Live location (symlink unless noted) |
|---|---|---|
| `bin/` | `konsole`, `dolphin` wrappers: Ctrl+Alt+T / Win+E open a new tab in the existing window and raise it | `~/.local/bin/konsole`, `~/.local/bin/dolphin` |
| `kwin-scripts/` | KWin scripts the wrappers load to raise the window | read directly from here |
| `shell/` | oh-my-zsh theme (two-line prompt) and key bindings (Ctrl+Backspace, Shift-selection, Ctrl+Shift+C copy, colored man pages) | `~/.oh-my-zsh/custom/themes/neoglass.zsh-theme`, `~/.oh-my-zsh/custom/neoglass-keys.zsh` |
| `nano/` | `nanorc` (modern shortcuts, editor layout) + recolored syntax files and their generator | `~/.nanorc` |
| `bat/` | bat config + NeoGlass theme (`cat` = bat with editor colors) | `~/.config/bat/config`, `~/.config/bat/themes/NeoGlass.tmTheme` |
| `glow/` | `neoglass.json` Markdown style: `cat README.md` / `*.md` renders with glow (`rcat` = plain cat) | read directly from here by the `cat` function in `shell/neoglass-keys.zsh` |
| `snapshots/` | copies of the app-managed configs below + `snapshot.sh` to refresh them | restored by `setup.sh` |
| `themes/` | `Samurai.colors` (KDE color scheme), `kvantum/Samurai` (Kvantum theme, magenta selections, blue-violet gradient windows) | `~/.local/share/color-schemes/`, `~/.config/Kvantum/Samurai` |
| `assets/` | wallpaper (`samurai-two-swords.jpg`), account picture (`avatar-R-round.png`), NeoGlass splash source | wallpaper: `~/.local/share/wallpapers/Samurai/`; avatar copied to `~/.face` |
| `boot/` | GRUB theme, SDDM login theme, Plymouth splash, their build scripts, and `install.sh` / `update.sh` / `uninstall.sh` | installed copies under `/boot/grub/themes`, `/usr/share/sddm/themes`, `/usr/share/plymouth/themes` |
| `src/kwin-effects-glass/` | source of the Glass blur effect | built into `/usr/lib/x86_64-linux-gnu/qt6/plugins/kwin/effects/plugins/glass.so` |
| `backups/` | stock KDE configs, pre-rice configs, `/etc` + `grub.cfg` backups from the boot install, original theme files I modified | — |

## Not symlinked (edited in place, app-managed)

Copies live in `snapshots/`. After changing any of these, run `bash snapshots/snapshot.sh`.


- Konsole: `~/.local/share/konsole/` (MAIN profile, NeoGlass colors, `neoglass.keytab`), `~/.local/share/kxmlgui5/konsole/` (tab shortcuts), `~/.config/konsolerc`
- KWin: `~/.config/kwinrc` (Glass effect settings), `~/.config/kwinrulesrc` (window opacity)
- Plasma theme `~/.local/share/plasma/desktoptheme/WhiteSurLiquid-dark` (follows the color scheme, magenta highlights, gradient popups; originals in `backups/originals/`)
- Logout screen Lock button: `~/.local/share/plasma/look-and-feel/org.kde.breezedark.desktop/contents/logout/`
- Icons: `~/.local/share/icons/Papirus-Dark-Pink` (Papirus Dark with pink folders)

## Common tasks

```bash
# after a KWin update the blur disappears: rebuild Glass
cd ~/projects/kde-rice/src/kwin-effects-glass && rm -rf build && cmake -B build -DCMAKE_INSTALL_PREFIX=/usr && cmake --build build -j && sudo cmake --install build

# change GRUB / login screen: edit boot/, rebuild, then install
python3 ~/projects/kde-rice/boot/build_grub_theme.py
sudo bash ~/projects/kde-rice/boot/update.sh

# after a nano upgrade: regenerate the syntax colors
python3 ~/projects/kde-rice/nano/build_neoglass_syntax.py
```

Login screen broken? Ctrl+Alt+F3, log in, then
`sudo rm /etc/sddm.conf.d/zz-neoglass.conf && sudo systemctl restart sddm`.

## Credits

Built on: [WhiteSur](https://github.com/vinceliuice/WhiteSur-kde) Plasma theme, [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) icons,
KDE Breeze (logout screen), [Kvantum](https://github.com/tsujan/Kvantum), [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass),
[glow](https://github.com/charmbracelet/glow), [bat](https://github.com/sharkdp/bat). Their files keep their original licenses.
