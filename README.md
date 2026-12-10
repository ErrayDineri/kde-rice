<p align="center"><img src="docs/banner.png" alt="NeoGlass" width="100%"></p>

<p align="center">
  <img src="https://img.shields.io/badge/KDE_Plasma-6.6-e0468a?style=flat-square&labelColor=10141f&logo=kde&logoColor=e2f0fa">
  <img src="https://img.shields.io/badge/Wayland-ready-5cc8e0?style=flat-square&labelColor=10141f">
  <img src="https://img.shields.io/badge/Kubuntu-26.04-a78bfa?style=flat-square&labelColor=10141f&logo=kubuntu&logoColor=e2f0fa">
  <img src="https://img.shields.io/badge/license-MIT-40e6aa?style=flat-square&labelColor=10141f">
</p>

A frosted-glass, magenta-on-navy rice for **Kubuntu / KDE Plasma 6 on Wayland**: color scheme, Kvantum app
style, glass blur, pink icons, a themed terminal (zsh, nano, bat, glow), and matching GRUB, Plymouth and
SDDM screens. Everything is reproducible from this repo with one script.

## A peek

<p align="center"><img src="docs/screenshots/terminal.gif" alt="Konsole session: typing cat on Markdown and Python files, then opening the history menu" width="80%"></p>
<p align="center"><sub><b>Live</b> · <code>cat</code> renders Markdown with glow and code with bat · Up opens the history menu with a magenta selection</sub></p>

### Desktop

<p align="center"><img src="docs/screenshots/terminal.png" alt="Konsole over the blurred wallpaper: Python venv pill, a wrapped Markdown table, an inline image and bat-highlighted code" width="90%"></p>
<p align="center"><sub><b>Terminal</b> · glass blur over the wallpaper · <code>[ 🐍 venv 3.12 ]</code> pill · tables wrap instead of being cut · images drawn inline</sub></p>

<p align="center"><img src="docs/screenshots/files.png" alt="Dolphin with a translucent menu open over pink folders" width="90%"></p>
<p align="center"><sub><b>Dolphin</b> · translucent navy toolbar and menus · magenta selection · pink Papirus folders</sub></p>

### Boot and login

<table>
<tr>
<td width="50%"><img src="docs/screenshots/grub.png" alt="GRUB menu: minimal list with a magenta glass selection and a countdown bar"></td>
<td width="50%"><img src="docs/screenshots/sddm.png" alt="SDDM login: clock, round avatar, pill password field and magenta button"></td>
</tr>
<tr>
<td align="center"><sub><b>GRUB</b> · minimal, resolution-safe, magenta selection</sub></td>
<td align="center"><sub><b>SDDM</b> · clock, round avatar, pill password field</sub></td>
</tr>
<tr>
<td colspan="2"><img src="docs/screenshots/plymouth.png" alt="Plymouth boot splash: a ring of fading dots over the dark wallpaper blur"></td>
</tr>
<tr><td colspan="2" align="center"><sub><b>Plymouth</b> · spinning dot ring between GRUB and the login</sub></td></tr>
</table>

<p align="center"><img src="docs/palette.png" alt="NeoGlass palette" width="90%"></p>

<sub>Shots are captured by <code>docs/capture/</code>: <code>solo.sh</code> photographs one window on the real desktop with every other window minimized (real blur, only the wallpaper behind), <code>gif-frames.sh</code> records the GIF, and the login screen is rendered off-screen by the real greeter.</sub>

## Install

Follow **[SETUP.md](SETUP.md)**: packages, then `bash setup.sh` for everything user-level, then the
optional blur effect and boot/login screens. Bring your own wallpaper (the one I use isn't mine to share).

## What's inside

Rules and gotchas for changing it (also read by Claude Code): [CLAUDE.md](CLAUDE.md).

| Folder | What | Live location (symlink unless noted) |
|---|---|---|
| `bin/` | `konsole`, `dolphin` wrappers: Ctrl+Alt+T / Win+E open a new tab in the existing window and raise it | `~/.local/bin/konsole`, `~/.local/bin/dolphin` |
| `kwin-scripts/` | KWin scripts the wrappers load to raise the window | read directly from here |
| `shell/` | oh-my-zsh theme (two-line prompt, Python venv pill) and key bindings (Ctrl+Backspace, Shift-selection, Ctrl+Shift+C copy, colored man pages) | `~/.oh-my-zsh/custom/themes/neoglass.zsh-theme`, `~/.oh-my-zsh/custom/neoglass-keys.zsh` |
| `nano/` | `nanorc` (modern shortcuts, editor layout) + recolored syntax files and their generator | `~/.nanorc` |
| `bat/` | bat config + NeoGlass theme (`cat` = bat with editor colors) | `~/.config/bat/config`, `~/.config/bat/themes/NeoGlass.tmTheme` |
| `glow/` | `neoglass.json` Markdown style: `cat README.md` / `*.md` renders with glow, linked images drawn inline, wide tables wrapped instead of cut (`bin/mdcat`, `bin/md-tables.awk`, chafa) (`rcat` = plain cat) | read directly from here by the `cat` function in `shell/neoglass-keys.zsh` |
| `docs/` | banner, palette, screenshots (and `demo/` files used for them) | — |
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

## License

My own files are [MIT](LICENSE): use, change and share them freely. Third-party themes and icons
included in `snapshots/` keep their own licenses (listed in `LICENSE`).
