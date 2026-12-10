# Working on kde-rice: rules for Claude

Kubuntu, KDE Plasma 6.6 on **Wayland**. This folder is the single source of truth for the look.
Read `README.md` (map) and `SETUP.md` (from-zero rebuild) before changing anything.

## Non-negotiables

- **Every new personal file lives here**, never loose in `~`, `~/.local` or `~/.config`. When an app
  needs a fixed path, keep the real file here and symlink to it. Add the link to `setup.sh`.
- **App-managed configs** (Konsole, kwinrc, kwinrulesrc, Plasma theme, LnF, icon theme) are rewritten by
  their apps, so they are edited in place. After changing one, run `snapshots/snapshot.sh` and keep
  `setup.sh` and `SETUP.md` in sync. A change that isn't reproducible from this folder isn't done.
- **Never call kglobalaccel D-Bus setters** (`setShortcut`, `setForeignShortcut`…). It crashed KWin.
  Shortcuts are changed in System Settings by the user, or through the `~/.local/bin` PATH wrappers.
- **Never `pkill -f`** with broad patterns: it killed the agent's own shell once. Use exact PIDs.
- Delete with **`gio trash`**, not `rm`. Back up any third-party file before the first edit to
  `backups/originals/<name>.before-<change>`.
- **Ask before any sudo / system change.** Boot and login installs (`boot/install.sh`, `update.sh`)
  are run by the user, not by Claude. Windows' boot entry and the EFI partition are never touched.
- **Performance matters.** Prefer compiled tools and static assets over runtime scripts
  (example: `cat` on Markdown uses glow at ~14 ms, not Python rich at ~80 ms). If the fast option needs an
  apt package, say so, and the user installs it.
- **Be thorough without being asked.** When asked to theme one element, sweep every related element
  (toolbar → menus, tooltips, buttons, inputs, headers, tabs) in the same pass. The user should not
  have to point at each grey spot.

## Palette (Samurai / NeoGlass)

| Role | Color |
|---|---|
| accent / selection | magenta `#e0468a`, deep `#c52763`, soft pink `#ff7dd0` |
| secondary | teal `#5cc8e0`, cyan `#00e5ff`, violet `#a78bfa` / `#c4b5fd` |
| strings / ok | mint `#40e6aa` · numbers / bold: amber `#ffc85a` · error: `#ff5582` |
| text | `#e2f0fa` (GRUB `#f2eef6`), dim `#8a93a8` / `#a49cb8` |
| surfaces | navy `#0f2742` @0.55 (toolbars), `#10141f` / `#151a28` (code), borders `#3d4a66` |

Greys in themes are tinted toward navy (hue ~222–245°) and keep their lightness, so contrast is unchanged.

## Gotchas learned the hard way

- **Kvantum** (`themes/kvantum/Samurai/Samurai.svg`): edge pieces of `menu-*` and `tooltip-*` are groups, so
  opacity goes on the children's `fill-opacity`. ImageMagick can't render this SVG, so validate it
  with an XML parse. Restart the app to see changes.
- **Plasma theme SVGs**: corners in `dialogs/background.svgz` are `<use>` clones. After an edit, trash
  `~/.cache/plasma_theme_*.kcache` and re-apply another theme, then `WhiteSurLiquid-dark`.
- **Lock screen** comes only from the shell package (`/usr/share/plasma/shells/...`), not LnF. The
  user declined overriding it, so the avatar (`~/.face`) is the only lever.
  **Logout screen** comes from LnF `contents/logout/Logout.qml` (it has the Lock button).
- **Dolphin wrapper**: `openDirectories` doesn't add a tab for an already-open URL. Trigger the
  `actions/new_tab` QAction over D-Bus, then raise the window with the KWin script in `kwin-scripts/`.
- **GRUB**: selection-pixmap borders draw *outside* the item box (keep border ≤ 6, spacing ≥ 20);
  `.pf2` fonts are fixed pixel size; use percentages; the font has no arrow glyphs.
- **SDDM (Qt6)**: user icon role is `Qt.UserRole+4`. MultiEffect doesn't render in software mode, so the
  avatar PNG is pre-rounded. Preview: `sddm-greeter-qt6 --test-mode --theme <dir>`.
- **zsh-autocomplete** adds `;` to lines picked from the Up-arrow history menu (for Ctrl+Space multi-select). `shell/zsh-functions/_autocomplete__history_lines` is a copy without it, loaded first via `fpath`; re-diff it against the plugin after updating zsh-autocomplete.
- **nano**: `set modernbindings` only works on the command line, so `nanorc` uses explicit binds.
- **glow** takes one file per call. The `cat` function in `shell/neoglass-keys.zsh` loops over files.
- Testing terminal output without a real terminal: use a Python `pty.fork()` and answer the OSC 10/11
  and `ESC[6n` queries, or glow/bat think they aren't in a terminal.

## Checklist for any change

1. Back up the original (`backups/originals/`) if it's a third-party file.
2. Make the change here (or in place + `snapshots/snapshot.sh` if app-managed).
3. Test it for real (pty, offscreen render, or ask the user to look), then report what was and wasn't seen.
4. Update `setup.sh` / `SETUP.md` / `README.md` so a fresh install gets it.

## Git (public repo)

- Commit with this repo's local identity (GitHub noreply address, set in `.git/config`), never the
  global git identity, which holds the owner's real name and email.
- Never commit `backups/`, `src/`, the wallpaper or backgrounds made from it (see `.gitignore`).
- Rules for private apps are stripped by the `private` clean filter, a local script in `.git/strip-private.sh`
  (never committed: it has to name what it hides).
  On a fresh clone, recreate it from your own notes and re-add it:
  `git config filter.private.clean "$PWD/.git/strip-private.sh"; git config filter.private.smudge cat`.
- Before every push, grep the staged files for the owner's username, real name, emails and `/home/`
  (`git grep --cached -ni <term>`). Only upstream theme files may match. Never write those terms into committed files, not even as search patterns.
