# r/kde transparency/blur rices, community tips and pitfalls, and complete theme suites (Plasma 6.6 target)

> **Method note (important for the report writer):** Reddit could not be reached at all. WebFetch refuses www.reddit.com, curl to the `.json` search endpoint returned an HTML block page (same 189,908-byte response for every query), and WebSearch with `allowed_domains: reddit.com` returned "domains not accessible to our user agent". **No r/kde or r/Kubuntu showcase posts, scores or URLs could be verified.** The community-tips sections below therefore rely on the KDE Discuss forum (discuss.kde.org), bugs.kde.org, other forums, and the GitHub repos/READMEs of the tools that r/kde rices usually list. Repo activity dates come from the GitHub API (`pushed_at`), queried 2026-12-05.

## 1. Notable r/kde "my setup" showcase posts (2024–2026) with transparent/blur looks

### Takeaway
I could not retrieve any r/kde or r/Kubuntu posts because Reddit blocks every fetch and search route available here. I can't list specific showcase posts. What I can give is the component stack these glass rices use, verified from the tools' own repos.

### Cited Findings
- Better Blur DX (xarblu) is the maintained continuation of Better Blur. It is a fork of the Plasma 6 blur effect that adds force blur, adjustable blur brightness/contrast/saturation, adjustable corner radius and refraction. "Static Blur" is currently missing after the port to the Plasma 6.5 blur. — [xarblu/kwin-effects-better-blur-dx](https://github.com/xarblu/kwin-effects-better-blur-dx)
- The original Better Blur (taj-ny/kwin-effects-forceblur) is **archived** on GitHub (archived=true; last push 2025-08-13). Rices that cite "Better Blur" from 2024 point to this dead repo. — [taj-ny/kwin-effects-forceblur](https://github.com/taj-ny/kwin-effects-forceblur) (GitHub API)
- Glass (4v3ngR/kwin-effects-glass) is another blur fork aimed at a macOS "Liquid Glass" look. It offers force blur, anti-aliased rounded corners, tint/glow/edge lighting, Snell's-law refraction, and separate blur/noise strength for docks, decorations and content. It supports Plasma **6.7 and 6.6** (6.5/X11 via separate branch). Its companion projects are the "Glass" app style/window decoration (a fork of Darkly) and the "glassOS" repo of color schemes and Firefox/Thunderbird patches. Last push 2026-12-03. — [4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)
- Panel Colorizer (luisbocanegra) styles Plasma panels in the manner of Latte Dock or a WM status bar. Features include presets (built-in and user), auto-loading presets by condition (fullscreen window, window visible, panel floating), simulated always-floating panel, opacity (Plasma 6.3+), and "blur behind custom background", which **requires building and installing its C++ plugin**. Last push 2026-11-25, 1.3k stars. Plasma 6 version on store.kde.org/p/2130967. — [plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer)
- Kvantum (tsujan) is still actively maintained (last push 2026-11-30). Nearly every vinceliuice suite ships a Kvantum theme and says to apply it via `kvantummanager`. — [tsujan/Kvantum](https://github.com/tsujan/Kvantum); [e.g. WhiteSur-kde README](https://github.com/vinceliuice/WhiteSur-kde)

### Inferences
- A typical 2025–2026 glass rice stack would be a Plasma style and color scheme from a suite, plus Kvantum or a blur-requesting app style (Darkly/Glass), plus Better Blur DX or Glass for force-blur, plus Panel Colorizer for the panels. This is inferred from the tools' docs, not from verified r/kde posts.

### Gaps
- No verified r/kde or r/Kubuntu post titles, URLs, scores or component lists. The report writer should not cite specific Reddit showcases unless another researcher obtained them.

## 2. Community tips and pitfalls (blur breaking on updates, Kvantum vs Breeze, Panel Colorizer, global themes)

### Takeaway
Third-party blur effects are built against an exact KWin version and break or disappear after Plasma point updates until rebuilt. Breeze will not blur even with a translucent color scheme. Global themes with "Use desktop layout from theme" ticked replace your panels and widgets, and you can't undo that.

### Cited Findings
**Third-party blur and updates**
- The Better Blur DX README warns: "The effect only works for the *exact KWin* version it was built for". If it stops working after a system upgrade you must rebuild or reinstall it, and KWin must be restarted (logout/login) to load an updated build. — [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx)
- Better Blur DX currently supports Plasma **6.5, 6.6, 6.7**. X11 is "more or less deprecated" and needs `-DBBDX_X11=ON`. — [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx)
- Better Blur DX has packages for AUR, Gentoo, Fedora COPR and NixOS, but **not for Debian/Ubuntu/Kubuntu**. For Kubuntu/Neon it gives an apt build-deps line (Wayland): `git cmake g++ extra-cmake-modules qt6-tools-dev kwin-dev libkf6configwidgets-dev gettext libkf6crash-dev libkf6globalaccel-dev libkf6kio-dev libkf6service-dev libkf6notifications-dev libkf6kcmutils-dev libkdecorations3-dev libxcb-composite0-dev libxcb-randr0-dev libxcb-shm0-dev libxcb-res0-dev libxcb-sync-dev`. Kubuntu users therefore build from source and must **rebuild after every KWin update**. — [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx)
- It conflicts with the stock KWin blur effect, so only one blur effect should be enabled. — [Better Blur DX (search summary)](https://github.com/xarblu/kwin-effects-better-blur-dx)
- The Glass README warns that enabling the **Translucency** desktop effect weakens all blur plugins (stock blur, Better Blur DX, Glass). Per-window opacity via window rules does not have this problem. If blur "disappears after an update", check whether Translucency is enabled. — [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)
- A KDE forum report (2026-02-21, Plasma 6.6, Wayland, Arch, **hybrid Intel + NVIDIA RTX 5060 laptop**) says fade/transparency-based KWin effects stopped animating after the 6.6 upgrade. The thread had no replies or fix. — [discuss.kde.org #44589](https://discuss.kde.org/t/kwin-efects-with-any-transparent-function-doesnt-play-a-role-in-plasma-6-6/44589)
- The stock blur regressed in 6.5. "Blur effect is broken completely (Plasma 6.5.1)" and "Blur effect changed expected behavior after plasma 6.5 update" were merged into bug 510818. A related bug (514237, background-window blur not repainting with overlapping windows) mentions Glass as a workaround. — [Bug 511412](https://bugs.kde.org/show_bug.cgi?id=511412); [Bug 511053](https://bugs.kde.org/show_bug.cgi?id=511053); [Bug 514237](https://bugs.kde.org/show_bug.cgi?id=514237); [discuss.kde.org: Broken Blur since 6.5.1](https://discuss.kde.org/t/broken-blur-effect-since-plasma-6-5-1/41473)
- Another report says installed third-party desktop effects went missing from System Settings on Plasma 6.6.4, the classic sign of an effect built against an older KWin. — [discuss.kde.org #46220](https://discuss.kde.org/t/installed-desktop-effects-missing-from-system-settings-plasma-6-6-4/46220)

**Kvantum vs Breeze for translucency**
- KDE developers say a translucent color scheme is not enough: the widget style has to request blur, and Breeze doesn't because it isn't part of its design. — [Bug 479893](https://bugs.kde.org/show_bug.cgi?id=479893)
- Kvantum blur is inconsistent on Wayland. Kvantum Manager gets blurred but Dolphin and other apps don't. — [Bug 479893](https://bugs.kde.org/show_bug.cgi?id=479893); [Bug 398829](https://bugs.kde.org/show_bug.cgi?id=398829)
- Better Blur DX lists a fix for "Transparent color schemes don't work properly with the Breeze application style". Force-blur forks are the usual workaround for apps that don't request blur. — [Better Blur DX](https://github.com/xarblu/kwin-effects-better-blur-dx)
- KDE forum users note Lightly (a blur-capable style) was abandoned by its author and community ports exist. Darkly, a Lightly fork, is what Glass builds on. — [discuss.kde.org #3884](https://discuss.kde.org/t/can-someone-please-recommend-a-plasma-theme-with-transparent-blurry-widgets/3884); [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)
- A 2026 report says "Force opacity" on normal windows broke the desktop layer, leaving it permanently black even after a plasmashell restart (Plasma 6.7.4, Iris Xe, Wayland). — [discuss.kde.org #49529](https://discuss.kde.org/t/force-opacity-on-normal-windows-breaks-desktop-layer-permanent-black-survives-plasmashell-restart-plasma-6-7-4-iris-xe-wayland/49529)

**Global theme pitfalls**
- If "Use desktop layout from theme" is ticked when applying, your panels, desktop widgets and wallpaper switch to the theme's layout. — [KDE Wiki: Create a Global Theme Package](https://wikisandbox.kde.org/Plasma/Create_a_Global_Theme_Package)
- A KDE developer noted that the checkbox is unchecked by default and users forget to check it before applying. — [Phabricator D24223](https://phabricator.kde.org/D24223?id=66849)
- There is no built-in undo. A user who lost a custom layout was told restoring it "won't be possible" without a backup. — [Manjaro forum](https://archived.forum.manjaro.org/t/kde-restore-desktop-layout/125613)
- Applying a global theme can leave a pitch-black desktop with no panels until plasmashell is restarted (known bug). — [discuss.kde.org #28777](https://discuss.kde.org/t/pitch-black-desktop-without-taskbar-after-applying-a-global-theme/28777)
- Kvantum-plus-Aurorae global themes may only partly apply: the global theme carries only part of the config and the rest (Kvantum theme, etc.) must be set by hand. One example is Utterly Nord on Plasma 6, Debian 13. — [discuss.kde.org #45659](https://discuss.kde.org/t/plasma-6-debian-13-global-theme-not-applying-correctly-no-transparency-on-title-bar-utterly-nord-light/45659)
- Plasma 6.6 rewrote the Aurorae SVG engine, and users report pixelated decorations at fractional scaling with many themes. This matters for Aurorae-decoration suites (most vinceliuice themes, Sweet, Nordic). — [discuss.kde.org #44480](https://discuss.kde.org/t/non-integer-scaling-application-style-window-decorations-pixelated-on-6-6-with-many-themes/44480)
- A fix for look-and-feel defaults (the [KSplash] section was never read) was backported to Plasma 6.6.6. — [Bug 517898](https://bugs.kde.org/show_bug.cgi?id=517898)
- Bug 516318 ("Saved global theme does not load correctly in Plasma 6.6") was closed WORKSFORME. — [Bug 516318](https://bugs.kde.org/show_bug.cgi?id=516318)
- The Catppuccin installer writes `BorderSizeAuto=false` to `~/.config/kwinrc` for borderless windows. It is the only change outside the theme directories. — [catppuccin/kde](https://github.com/catppuccin/kde)

### Inferences
- For a "glass look that survives updates" on Kubuntu, the safest path is to stick with stock KWin Blur and Background Contrast plus theme-supplied translucency. That means a Plasma style with translucent panels and a translucent color scheme with a blur-requesting style such as Kvantum or Darkly. Panel Colorizer can be used without its C++ plugin. Each compiled add-on (Better Blur DX, Glass, Panel Colorizer's C++ plugin) adds a rebuild step on every Plasma point release (6.6.x → 6.6.y). Kubuntu ships no packages for them, so this burden is higher than on Arch or Fedora.
- Using window rules for opacity instead of the Translucency effect avoids weakened blur, per the Glass README.
- 6.6.7 includes the 6.6.6 fixes mentioned above.

### Gaps
- Reddit-specific recommendations (upvoted "how to get blur like this" answers) could not be accessed.
- I found no reliable data on blur performance or bugs specific to hybrid Intel+NVIDIA with 3 monitors, beyond the single 6.6 NVIDIA report above.
- I did not verify whether bug 510818 (6.5 blur regression) is fully fixed in 6.6.x.

## 3. Complete theme suites and Plasma 6.6 compatibility

### Takeaway
Catppuccin, WhiteSur, Graphite, Nordic, Layan, Fluent, Orchis, MacSonoma, Lavanda and Colloid were updated in 2025–2026 and are Plasma 6-era. Monterey-kde (last push Oct 2023) is effectively abandoned and Plasma 5-era. Qogir-kde and Utterly-Round are stale. Utterly-Nord's README still says "Plasma 5". The suites with the most explicit translucency are WhiteSur (default translucent, `--opaque` option, new "WhiteSurLiquid" glass variant), Fluent (`--solid` option implies translucent default), and Utterly Round/Nord (transparency and blur by design).

### Cited Findings
Activity data comes from the GitHub API (`pushed_at`, archived flag, stars) as of 2026-12-05. No repo states "tested on 6.6" explicitly. "Plasma 6-era" below means active after the Feb 2024 Plasma 6 release.

| Suite | Repo | Last push | Translucency notes | Status / flags |
|---|---|---|---|---|
| Catppuccin KDE | [catppuccin/kde](https://github.com/catppuccin/kde) | 2026-11-14 | Color schemes, splash, look-and-feel, decorations. No explicit translucent variant | Active. README says KDE ≤5.27 users must `git checkout v0.2.5`, so main is Plasma 6. Installer `./install.sh` (auto mode, e.g. `./install.sh 1 13 2 auto`); `-n` keeps your cursor. Downloads from store.kde.org (fails if the store is down) |
| WhiteSur-kde | [vinceliuice/WhiteSur-kde](https://github.com/vinceliuice/WhiteSur-kde) | 2026-08-07 | Translucent by default, `./install.sh --opaque` for opaque. New **WhiteSurLiquid** variant "with glass-like translucency inspired by macOS Liquid Glass (2026)". Kvantum theme | Active |
| Graphite | [vinceliuice/Graphite-kde-theme](https://github.com/vinceliuice/Graphite-kde-theme) | 2026-08-23 | Kvantum themes | Active |
| Nordic | [EliverLara/Nordic](https://github.com/EliverLara/Nordic) (kde/ dir: aurorae, colorschemes, cursors, folders, konsole, kvantum, plasma, sddm) | repo 2026-07-23; last kde/ commit 2024-07-15 | Kvantum included | KDE part last touched July 2024 (Plasma 6 era). Repo is mainly GTK |
| Layan | [vinceliuice/Layan-kde](https://github.com/vinceliuice/Layan-kde) | 2025-11-27 | Kvantum themes | Active |
| Fluent | [vinceliuice/Fluent-kde](https://github.com/vinceliuice/Fluent-kde) | 2025-11-10 | Installer has `--solid VARIANT`, so the default is translucent. Kvantum | Active |
| Orchis | [vinceliuice/Orchis-kde](https://github.com/vinceliuice/Orchis-kde) | 2025-10-18 | Kvantum themes | Active |
| MacSonoma | [vinceliuice/MacSonoma-kde](https://github.com/vinceliuice/MacSonoma-kde) | 2025-10-17 | Kvantum | Active (successor to Monterey look) |
| Lavanda | [vinceliuice/Lavanda-kde](https://github.com/vinceliuice/Lavanda-kde) | 2025-08-20 | Kvantum | Moderately active |
| Colloid | [vinceliuice/Colloid-kde](https://github.com/vinceliuice/Colloid-kde) | 2025-07-06 | Kvantum | Moderately active |
| Sweet (KDE) | [EliverLara/Sweet-kde](https://github.com/EliverLara/Sweet-kde) | 2025-04-25 | Plasma desktop theme port | Slowing. Main GTK [Sweet](https://github.com/EliverLara/Sweet) active (2026-11) |
| Qogir | [vinceliuice/Qogir-kde](https://github.com/vinceliuice/Qogir-kde) | 2024-12-20 | Kvantum | Stale (~2 years). Test before relying on it |
| Utterly Round | [HimDek/Utterly-Round-Plasma-Style](https://github.com/HimDek/Utterly-Round-Plasma-Style) | 2024-08-08 | "follows all color scheme with transparency and blur". Enable Blur, Background Contrast, Translucency effects | Stale. Plasma style + window borders only |
| Utterly Nord | [HimDek/Utterly-Nord-Plasma](https://github.com/HimDek/Utterly-Nord-Plasma) | 2026-01-08 | Global theme "with transparency, blur, rounded edges". Uses Utterly Nord Kvantum theme | **README still says "Global theme for Plasma 5" / requires "KDE Plasma 5"**. A Plasma 6 user reported partial apply / no title-bar transparency ([discuss.kde.org #45659](https://discuss.kde.org/t/plasma-6-debian-13-global-theme-not-applying-correctly-no-transparency-on-title-bar-utterly-nord-light/45659)) |
| Monterey | [vinceliuice/Monterey-kde](https://github.com/vinceliuice/Monterey-kde) | **2023-10-10** | Kvantum | **Abandoned / Plasma 5-era.** Use MacSonoma or WhiteSur instead |

- All vinceliuice suites say "For better looking please use this pack with Kvantum engine" and apply via `kvantummanager`. — READMEs linked in table
- Utterly Round/Nord READMEs say to enable `Blur`, `Background Contrast` and `Translucency` desktop effects "for best result". Note the Glass README warning that the Translucency effect weakens blur. — [Utterly-Round](https://github.com/HimDek/Utterly-Round-Plasma-Style); [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)

### Inferences
- Most of these suites use Aurorae window decorations, so the 6.6 Aurorae rewrite (fractional-scaling pixelation reports) is the most likely 6.6-specific breakage. Users with fractional scaling on any of the 3 monitors should test.
- Safest-to-apply on Plasma 6.6 by maintenance signal: Catppuccin, WhiteSur, Graphite, Layan, Fluent, Orchis, MacSonoma. Flag Monterey (abandoned), Utterly-Nord (Plasma 5 README), Qogir and Utterly-Round (stale).

### Gaps
- No repo explicitly lists "tested on 6.6.x". Compatibility is inferred from activity dates.
- I couldn't check the WhiteSurLiquid variant's dependencies (e.g. whether it expects a third-party blur effect).
- I couldn't check Sweet-kde's README for translucent variants (GitHub API rate limit hit).

## 4. Safe global-theme application, multi-monitor panels, and backing up config

### Takeaway
Apply only parts of a global theme: leave "Use desktop layout from theme" unticked, or set Colors, Plasma Style, Window Decorations, Icons and Cursors individually. Before ricing, back up the Plasma config files (Konsave 2.3.0, released Jan 2026, now covers Plasma 6 files). Plasma 6 has no panel sync across monitors. Clone the panel (6.3+) and edit each copy separately.

### Cited Findings
**Safe application**
- The layout checkbox is the destructive part: it swaps panels, widgets and wallpaper. It is unchecked by default, so leave it off. — [KDE Wiki](https://wikisandbox.kde.org/Plasma/Create_a_Global_Theme_Package); [Phabricator D24223](https://phabricator.kde.org/D24223?id=66849)
- The Global Theme "Layout from current Plasma setup" button saves your current layout (panel placement, applets, wallpaper) into a theme's layout file. This works as a layout snapshot mechanism. — [KDE Wiki](https://wikisandbox.kde.org/Plasma/Create_a_Global_Theme_Package)

**Multi-monitor**
- Plasma 6.3 added "Clone Panel" (panel edit mode → Show Panel Configuration → Clone Panel) to copy a panel to another display. Users report widgets/pinned apps may need setting up per panel afterwards. — [discuss.kde.org: Copy panel config to other monitors](https://discuss.kde.org/t/copy-panel-configuration-to-other-monitors/1102); [OpenMandriva forum](https://forum.openmandriva.org/t/duplicate-the-panel-on-plasma-6/5753)
- Keeping panels in sync across monitors is not supported. Bug 499709 says syncing is out of scope for the panel. — [Bug 499709](https://bugs.kde.org/show_bug.cgi?id=499709)
- Panels can jump to the wrong screen after docking/undocking. A workaround is to set monitor priorities with `kscreen-doctor`. — [discuss.kde.org #28621](https://discuss.kde.org/t/frustrating-issues-with-kde-not-remembering-monitor-arrangement-and-panel-settings/28621); [#40200](https://discuss.kde.org/t/multi-monitor-setup-messes-up-task-bar-and-desktop-layout/40200)
- Latte Dock has not been ported to Plasma 6 (Plasma 5 only). Native docks are panels set to "Fit content" plus floating; Panel Colorizer covers the Latte-style styling. — [discuss.kde.org: Plasma 6 docks on all screens](https://discuss.kde.org/t/plasma-6-docks-on-all-screens/10072); [Setting up a dock for Plasma 6](https://discuss.kde.org/t/setting-up-a-dock-for-kde-plasma-6/22844); [Panel Colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer)
- Per-screen virtual desktops ("virtual desktops only on primary screen") arrive in Plasma 6.7, **not 6.6**. — [This Week in Plasma](https://discuss.kde.org/t/this-week-in-plasma-virtual-desktops-only-on-the-primary-screen-kde-blogs/41466); [It's FOSS](https://itsfoss.com/news/kde-plasma-per-screen-virtual-desktops.md)
- Panel Colorizer presets can be reused on other panels, which helps keep 3 monitors' panels visually consistent. — [Panel Colorizer README](https://github.com/luisbocanegra/plasma-panel-colorizer)

**Backup**
- Konsave 2.3.0 was released on PyPI 2026-01-24, the first release since 2.2.0 (Jan 2023). Install with `pipx install konsave`. Usage: `konsave -s <name>` to save, `-a` to apply, `-e`/`-i` to export/import. Repo last push 2026-01-30. — [PyPI konsave](https://pypi.org/project/konsave/); [Prayag2/konsave](https://github.com/Prayag2/konsave)
- Konsave's default `conf_kde.yaml` backs up from `~/.config`: gtk-2.0/3.0/4.0, kate, Kvantum, latte, dolphinrc, katerc, konsolerc, kcminputrc, **kdeglobals**, kglobalshortcutsrc, klipperrc, krunnerrc, kscreenlockerrc, ksmserverrc, **kwinrc**, **kwinrulesrc**, **plasma-org.kde.plasma.desktop-appletsrc**, **plasmarc**, **plasmashellrc**, gtkrc, breezerc, ksplashrc, khotkeysrc, plus additions "for Plasma 6.x compatibility": systemsettingsrc, kded5rc, kconf_updaterc, kscreenrc, plasma-systemmonitorrc, spectaclerc, plasmanotifyrc, plasma-localerc, xdg-desktop-portal-kderc, **kwinoutputconfig.json**. — [konsave conf_kde.yaml](https://raw.githubusercontent.com/Prayag2/konsave/master/konsave/conf_kde.yaml)
- Before 2.3.0, users reported Konsave "broken since plasma 6" or not ported (2025). Treat older reports as superseded but verify. — [discuss.kde.org: Tool Backup Plasma Settings?](https://discuss.kde.org/t/tool-backup-plasma-settings/47124); [Lemmy (Mar 2025)](https://old.lemmy.sdf.org/post/30318752)
- Known Konsave bug: it saved a blank config after switching from GNOME. Fix: delete `~/.config/konsave/` and rerun from a Plasma session. — [konsave issue #108](https://www.github.com/Prayag2/konsave/issues/108)
- Panel/widget layout lives in `~/.config/plasma-org.kde.plasma.desktop-appletsrc` (with `plasmashellrc` for panel geometry). Users back these up manually. — [discuss.kde.org: Panel config file location](https://discuss.kde.org/t/panel-config-file-location/30764)
- Kup backs up whole files and can't select only Plasma settings. — [discuss.kde.org #47124](https://discuss.kde.org/t/tool-backup-plasma-settings/47124)

### Inferences
- A manual backup is cheap and complements Konsave: `tar` the files above plus `~/.local/share/plasma`, `~/.local/share/color-schemes`, `~/.local/share/aurorae`, `~/.local/share/kwin` (effects/scripts) and `~/.config/Kvantum`. Restore by logging out to a TTY, restoring files, then logging in. The extra directories are not in Konsave's `save` list, though Konsave's `export` section may cover some of them. Check `conf_kde.yaml`.
- `kwinoutputconfig.json` holds the monitor layout on Wayland. Backing it up matters with 3 monitors.

### Gaps
- No Reddit-sourced multi-monitor tips could be accessed.
- I did not confirm whether Konsave 2.3.0 explicitly claims Plasma 6.6 support. I only saw the config additions labeled "for Plasma 6.x compatibility".
