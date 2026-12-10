# Transparency / Blur / Translucency Tooling for KDE Plasma 6.6 (Wayland) on Kubuntu 26.04

Scope: Kubuntu 26.04 LTS ("resolute"), Plasma 6.6.x, Wayland, hybrid Intel + NVIDIA RTX 4070 Mobile. Research date: 2026-12-05. Budget-limited pass (about 15 tool calls). Several sub-questions are only partly sourced; see the Gaps sections.

## KWin blur: built-in effect and third-party forks (Better Blur, successors)

### Takeaway
The original "Better Blur" (taj-ny/kwin-effects-forceblur) was **archived on Nov 20, 2025** and only supports Plasma 6.4, so treat it as abandoned. On Plasma 6.6 the live options are **Better Blur DX** (xarblu, supports 6.5/6.6/6.7) and **Glass** (4v3ngR/kwin-effects-glass, supports 6.6/6.7 with refraction, tint and edge lighting). On Ubuntu both must be built from source against `kwin-dev`. Each must be rebuilt after every KWin point update, because these effects load only on the exact KWin version they were built for.

### Cited Findings
**taj-ny/kwin-effects-forceblur ("Better Blur"): abandoned**
- Repo was "archived by the owner on Nov 20, 2025. It is now read-only." The README lists "Currently supported versions: 6.4". For Plasma 6.0.0–6.3.5, use v1.3.6. — [GitHub taj-ny/kwin-effects-forceblur](https://github.com/taj-ny/kwin-effects-forceblur)
- Features: force blur of any window (X11 and Wayland), rounded corners with anti-aliasing, static blur (lower GPU use), brightness/contrast/saturation controls, refraction. Fixes blur vanishing during animations and transparent color schemes not working with Breeze (PR #38). — [GitHub taj-ny](https://github.com/taj-ny/kwin-effects-forceblur)
- Ubuntu/Debian Wayland build deps: `git cmake g++ extra-cmake-modules qt6-tools-dev kwin-dev libkf6configwidgets-dev gettext libkf6crash-dev libkf6globalaccel-dev libkf6kio-dev libkf6service-dev libkf6notifications-dev libkf6kcmutils-dev libkdecorations3-dev libxcb-composite0-dev libxcb-randr0-dev libxcb-shm0-dev`. For X11, use `kwin-x11-dev` instead of `kwin-dev`. — [GitHub taj-ny](https://github.com/taj-ny/kwin-effects-forceblur)
- Other unrelated forks exist, e.g. D3SOX/kwin-forceblur and graninius/kwin-effects-forceblur. Their status was not checked. — [search results: D3SOX](https://github.com/D3SOX/kwin-forceblur), [graninius](https://github.com/graninius/kwin-effects-forceblur)

**Better Blur DX (xarblu/kwin-effects-better-blur-dx): maintained successor**
- Described as a "loose continuation" of Better Blur (a fork of taj-ny's project). Supports **Plasma 6.5, 6.6, 6.7**. Should work on current stable; older versions only lightly tested. — [GitHub xarblu/kwin-effects-better-blur-dx](https://github.com/xarblu/kwin-effects-better-blur-dx)
- Features: force blur, brightness/contrast/saturation, adjustable corner radius, refraction. **Static Blur from the original is currently missing.** — [GitHub xarblu](https://github.com/xarblu/kwin-effects-better-blur-dx)
- X11 is "more or less deprecated" and needs `-DBBDX_X11=ON`. Install manually via `git clone` + `./build.sh`. Packages exist for AUR, Gentoo overlay, Fedora COPR and a NixOS flake, but **no Ubuntu/PPA package**. Conflicts with stock blur and with **Wobbly Windows**. A KWin restart (log out/in) is needed after an updated build. — [GitHub xarblu](https://github.com/xarblu/kwin-effects-better-blur-dx)

**Glass (4v3ngR/kwin-effects-glass): maintained, "liquid glass" look**
- Fork of taj-ny's forceblur. Supports **Plasma 6.7 and 6.6**. The last commit supporting Plasma 6.5.x and X11 builds is `0ae94cf5e709a894a9f1f54544cb17deb7f77d58`. About 700 commits, 552 stars, 29 open issues at fetch time. — [GitHub 4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)
- Features: force blur, AA rounded corners, brightness/contrast/saturation, **tint, glow, edge lighting, Snell's-law refraction**. Separate blur and noise strengths for docks, decorations and content. Docks, decorations and tooltips can be excluded from tint. — [GitHub 4v3ngR](https://github.com/4v3ngR/kwin-effects-glass)
- Ubuntu/Kubuntu/Neon build deps: same as the list above, **plus `vulkan-headers`** (Wayland). Build: `mkdir build && cd build && cmake .. -DCMAKE_INSTALL_PREFIX=/usr && make -j$(nproc) && sudo make install`. Then System Settings → Desktop Effects: disable other blur effects and enable Glass. — [GitHub 4v3ngR](https://github.com/4v3ngR/kwin-effects-glass)
- Caveats: the stock **Translucency** effect weakens all blur plugins, so disable it and use window-rule opacity instead. Apps without native Wayland blur regions (some terminals, Electron) may need the "Ignore content blur region" option. — [GitHub 4v3ngR](https://github.com/4v3ngR/kwin-effects-glass)
- Glass reportedly fixes KDE bug 514237 (background-window blur not repainting when other windows overlap). — [KDE Bug 514237](https://bugs.kde.org/show_bug.cgi?id=514237)
- The AUR package describes it as "(Wayland 6.6+)". — [AUR kwin-effects-glass-git](https://aur.archlinux.org/packages/kwin-effects-glass-git)
- A companion "Glass" app style/window decoration (a fork of Darkly) is referenced to complement the refraction shader. — [GitHub 4v3ngR](https://github.com/4v3ngR/kwin-effects-glass)

**Breakage on point updates: a real issue on 6.6**
- Fedora 43 / Plasma 6.6.4: Better Blur DX and Glass both vanished from Desktop Effects after the 6.6.3→6.6.4 update. The fix is to rebuild against the new KWin. The README states the effect "only works for the exact KWin version it was built for." — [KDE Discuss: Installed desktop effects missing (Plasma 6.6.4)](https://discuss.kde.org/t/installed-desktop-effects-missing-from-system-settings-plasma-6-6-4/46220)
- KDE bug 511053: blur effect behaviour changed after the Plasma 6.5 update (title only, not read). — [KDE Bug 511053](https://bugs.kde.org/show_bug.cgi?id=511053)
- Kvantum 1.1.9 changelog mentions a "regression in KWin 6.5's blur effect" that caused artifacts on resize/tiling. — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog)

**Ubuntu 26.04 package versions (affects building)**
- In the resolute archive, `kwin-dev`, `kwin-wayland`, `kwin-x11-dev`, `libkwin6` etc. are **4:6.6.4-0ubuntu1**. — [packages.ubuntu.com resolute "kwin"](https://packages.ubuntu.com/search?keywords=kwin&searchon=names&suite=resolute&section=all)

### Inferences
- The brief says Plasma 6.6.7, but the archive page shows 6.6.4. 6.6.7 most likely comes from resolute-updates or a backports PPA (e.g. Kubuntu backports), and packages.ubuntu.com may show only the release pocket. **`kwin-dev` must match the running `kwin-wayland` version exactly.** Check with `apt policy kwin-wayland kwin-dev` before building.
- For a Kubuntu user, the most practical approach is to build Glass or Better Blur DX from git, keep the clone, and re-run the build after each Plasma point update. Holding KWin packages is the alternative. A small script hooked to apt (e.g. a DPkg::Post-Invoke) could automate this, but no source provides one.
- Only enable one blur effect at a time: stock Blur, Better Blur DX, or Glass.

### Gaps
- I did not fetch KDE docs on the **stock KWin Blur effect settings**. From background knowledge (unverified this session), it has "Blur strength" and "Noise strength" sliders in Desktop Effects → Blur, and it only blurs surfaces that request blur (no force blur). Treat as unconfirmed.
- No release dates or tags were visible for Better Blur DX or Glass. Commit recency is unverified.
- No Ubuntu PPA for any blur fork was found.

## Kvantum (Qt6) translucent themes

### Takeaway
Kvantum is packaged in Ubuntu 26.04 (`qt6-style-kvantum` 1.1.5). Upstream is at V1.1.10 and still actively adds Wayland/Qt 6.11–6.12 workarounds. Kvantum can request KWin blur under Wayland only when compiled with KDE Frameworks (KWindowSystem). Qt5 apps get no Wayland blur since 1.1.3. Users widely report flaky Kvantum blur on Plasma 6, so the most robust setup is a translucent Kvantum theme plus a force-blur KWin fork.

### Cited Findings
- Ubuntu resolute packages: `qt6-style-kvantum` 1.1.5-1, `qt-style-kvantum` 1.1.5-1, `qt-style-kvantum-themes` 1.1.5-1, `qt5-style-kvantum` 1.1.5-1, `qt6-style-kvantum-l10n` and `qt6-style-kvantum-themes` 1.1.3-0ubuntu2. — [packages.ubuntu.com resolute "kvantum"](https://packages.ubuntu.com/search?keywords=kvantum&searchon=names&suite=resolute&section=all)
- Latest upstream changelog entry is **V1.1.10** (undated). — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog)
- V1.0.10: Kvantum can compile without KDE Frameworks, but then "KWin's blur is enabled only under X11" and the contrast effect is disabled. So **Wayland blur requires a KF build.** — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog)
- V1.1.3: dropped the KF5 dependency, so the Qt5 plugin compiles without KF, meaning **no blur for Qt5 apps under Wayland**. Also worked around a Qt 6.8 bug causing artifacts in translucent windows/popups under Wayland, and raised minimum Qt6 to 6.6. — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog); [newreleases V1.1.3](https://newreleases.io/project/github/tsujan/Kvantum/release/V1.1.3)
- V1.1.4: excluded the "opaque" app list from blurring of hard-coded translucency, and toggles blurring when `windowOpacity` switches between 0 and 1. V1.1.6: fixed Kvantum Manager translucency under Wayland. V1.1.7: Qt 6.11 Wayland submenu-position workarounds. V1.1.9: fix for the KWin 6.5 blur regression. Also a Qt6-only build option without X11. — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog)
- V1.1.0: Kvantum Manager can reduce opacity of only inactive windows. — [Kvantum ChangeLog](https://raw.githubusercontent.com/tsujan/Kvantum/master/Kvantum/ChangeLog)
- User reports on Plasma 6: Kvantum-made translucent windows (e.g. Dolphin, System Settings) lost blur after Plasma 6, while Konsole alpha transparency still blurred. Kvantum devs pointed at KWin, and vice versa. — [KDE Discuss: Dolphin and KDE settings no longer blur](https://discuss.kde.org/t/dolphin-and-kde-settings-no-longer-blur-transparent-windows/11572)
- A KvGlass user with the Blur effect enabled was advised to make sure the Qt6 Kvantum packages are installed, not only the Qt5 ones. — [KDE Discuss: Alpha Transparent theme has no blur](https://discuss.kde.org/t/alpha-transparent-theme-has-no-blur-theme-issue-or-plasma-6-issue/13872)
- Community alternatives to Kvantum blur: the "Alpha" color scheme with Breeze/Lightly, or force-blur forks (the window must be translucent for blur to show). — [KDE Discuss: How to get blurred windows on Plasma 6?](https://discuss.kde.org/t/how-to-get-blurred-windows-on-plasma-6/11323)
- Historic: KDE bug 398829 ("No blur support on Kvantum transparency" on Wayland) is RESOLVED UPSTREAM. A 2018 comment says Kvantum needed to use Wayland blur protocols. — [KDE Bug 398829](https://bugs.kde.org/show_bug.cgi?id=398829)
- Bug report (Plasma 6.7.4, Iris Xe, Wayland): "Force opacity on normal windows breaks desktop layer — permanent black survives plasmashell restart" (title only, not read). It shows that forcing opacity on all windows can backfire. — [KDE Discuss thread](https://discuss.kde.org/t/force-opacity-on-normal-windows-breaks-desktop-layer-permanent-black-survives-plasmashell-restart-plasma-6-7-4-iris-xe-wayland/49529)

### Inferences
- Whether Ubuntu's `qt6-style-kvantum` 1.1.5 is built with KF6/KWindowSystem (needed for Wayland blur) was not verified. If Kvantum blur doesn't appear, a force-blur fork (Glass/BBDX) applied to Dolphin, System Settings and similar windows is the fallback.
- Ubuntu's 1.1.5 predates the 1.1.9 fix for the KWin 6.5 blur resize artifact, so tiling/resizing artifacts may appear. Building upstream Kvantum would fix that.

### Gaps
- Could not read the Kvantum Theme-Config PDF (GitHub rendered no text) or the Arch Wiki Kvantum page (blocked by Anubis bot protection). Exact config keys (`translucent_windows`, `blurring`, `reduce_window_opacity`, `[Applications]` per-app themes, the opaque list) are known from background knowledge only and remain unverified this session.
- The current status of specific themes (KvGlass, Utterly-Nord/Sweet translucent, Catppuccin Kvantum, WhiteSur/Orchis Kvantum) was not researched.

## Application styles / decorations with built-in translucency (Lightly, Darkly, Klassy)

### Takeaway
**Darkly** (Bali10050, a Lightly fork) is the active Qt6 successor to Lightly, with about 2.9k commits and Qt5+Qt6 builds. It ships no Ubuntu .deb but documents Kubuntu build deps. Darkly itself recommends pairing with Better Blur DX or Glass for blur. **Klassy** (window decoration and theming utility) is actively maintained: v6.7.1 was released Aug 20, 2026 targeting Plasma 6.6.1+. The original **Lightly** is effectively abandoned, and Qt6 forks have no confirmed 2026 activity.

### Cited Findings
- Darkly: Qt application style forked from Lightly (boehs/Lightly). Includes a Qt style, window decoration, Plasma theme and color scheme, with GTK and Firefox themes linked. Builds via `./install.sh QT5|QT6`. Has a "Kubuntu (25.04)" apt build-deps section and a KDE neon section. Flatpak runtimes for 5.15-24.08, 6.9, 6.10. About 2,943 commits, 1.2k stars. — [GitHub Bali10050/Darkly](https://github.com/Bali10050/Darkly)
- Darkly README: transparency isn't built in for all apps (Qt Quick apps). It recommends kwin-effects-better-blur-dx or kwin-effects-glass for blur. — [GitHub Bali10050/Darkly](https://github.com/Bali10050/Darkly)
- Klassy v6.7 targets **Plasma 6.6.1+**. v6.7.1 was announced Aug 20, 2026. A KWin update in 6.6.1 fixed aliased blur corners ("kornerbug") on HiDPI. The release adds separate active/inactive shadows and a Material icon set, and renames the global/Plasma themes to "Klassy". Install instructions are in the GitHub README. No .deb or OBS repo is mentioned. — [KDE Discuss: Klassy v6.7.1 released](https://discuss.kde.org/t/klassy-theming-utility-v-6-7-1-released/49532); [GitHub releases paulmcauley/klassy](https://github.com/paulmcauley/klassy/releases)
- A Gentoo ebuild for Klassy (Plasma 6.5+) requires KF ≥ 6.18.0 and Qt ≥ 6.9.0. — [gpo.zugaina.org ebuild](https://gpo.zugaina.org/AJAX/Ebuild/56290874/View)
- Lightly: the original author has disappeared. Community Plasma 6 ports exist (e.g. Hellorge/Lightly), described as a work in progress with bugs. — [KDE Discuss: How to get blurred windows on Plasma 6?](https://discuss.kde.org/t/how-to-get-blurred-windows-on-plasma-6/11323); [GitHub Hellorge/Lightly](https://github.com/Hellorge/Lightly)

### Inferences
- On Kubuntu 26.04, both Darkly and Klassy are build-from-source (or KDE Store for the Plasma theme/colour parts only). Like the KWin effects, compiled styles and decorations depend on the exact Qt/KF/KDecoration version and may need rebuilding after Plasma or Qt upgrades.
- Recommended stack: Darkly (app style, translucency) + Klassy or Darkly decoration + Glass/BBDX (blur). Lightly forks are best avoided.

### Gaps
- Darkly's latest version/date and explicit Plasma 6.6 support statement were not visible.
- Klassy's own translucency settings (titlebar opacity) were not confirmed.
- Breeze-based forks beyond these were not surveyed.

## Plasma Styles, panel opacity, and Panel Colorizer

### Takeaway
Panel Colorizer (luisbocanegra) is Plasma 6-only (the Plasma 5 v0.2.0 is unmaintained). It installs via Get New Stuff and can make the native panel background transparent, adjust opacity and style each widget. **Blur behind its custom backgrounds needs its optional C++ plugin compiled**, and that plugin can crash Plasma after system updates until rebuilt.

### Cited Findings
- Panel Colorizer: install via right-click panel → Add or manage widgets → Add new… → Download new… → search "Panel Colorizer". Also available via AUR, OBS (Fedora/openSUSE), nixpkgs, or `./install.sh`. Preset previews need Spectacle and Python D-Bus/GObject. — [GitHub luisbocanegra/plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer)
- Blur behind custom backgrounds needs the C++ plugin. Native panel opacity control relates to Plasma ≥ 6.3.0. It can hide the native panel background. Presets with transparency/blur depend on Desktop Effects blur settings. — [GitHub luisbocanegra](https://github.com/luisbocanegra/plasma-panel-colorizer)
- The C++ plugin may stop working or crash Plasma after updates (issue #209), and a rebuild fixes it. The README advises logging out and back in after updates and staying close to the latest Plasma. Newest version mentioned is 6.9.0. — [GitHub luisbocanegra](https://github.com/luisbocanegra/plasma-panel-colorizer)

### Inferences
- If you build Panel Colorizer's C++ plugin, it is a third component (alongside the KWin blur fork and compiled app style) that needs rebuilding after each Plasma point release.

### Gaps
- Stock panel opacity modes (Adaptive/Opaque/Translucent) and floating panels were not sourced this session, though they are standard in Plasma 6 panel settings (background knowledge, unverified).
- Specific translucent Plasma Styles on the KDE Store for 6.6 were not surveyed.

## KWin window rules / Translucency effect / Konsole

### Takeaway
Use **window rules** (Active/Inactive opacity) rather than the global Translucency effect when using a blur fork, because the Translucency effect visibly weakens blur. Konsole's own background transparency is reported to keep blurring on Plasma 6 even when Kvantum windows don't.

### Cited Findings
- Glass README: enabling translucency via the stock Translucency effect makes all blur plugins less effective. Disable it or use window-rule transparency. — [GitHub 4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)
- On Plasma 6, Konsole's alpha-channel transparency still blurred while Kvantum-translucent windows didn't. — [KDE Discuss: Dolphin and KDE settings no longer blur](https://discuss.kde.org/t/dolphin-and-kde-settings-no-longer-blur-transparent-windows/11572)
- Forcing opacity on all normal windows has been reported to break the desktop layer (black) on Plasma 6.7.4 / Wayland. — [KDE Discuss thread](https://discuss.kde.org/t/force-opacity-on-normal-windows-breaks-desktop-layer-permanent-black-survives-plasmashell-restart-plasma-6-7-4-iris-xe-wayland/49529)

### Inferences
- Scope opacity rules to specific window classes (e.g. `org.kde.dolphin`, `org.kde.konsole`) rather than "all normal windows".

### Gaps
- Exact Konsole profile settings (Appearance → Edit color scheme → Background transparency + "Blur background") were not sourced this session.

## GTK apps under KDE

### Takeaway / Gaps
- Not researched within the tool budget. The only sourced item is that Darkly links companion GTK and Firefox themes. — [GitHub Bali10050/Darkly](https://github.com/Bali10050/Darkly)
- Breeze GTK and GTK transparency limits on Wayland are unverified. The likely approach is to use force blur from Glass/BBDX on GTK windows with opacity rules, since GTK apps don't request KWin blur regions. This is inference only.

## Hybrid Intel + NVIDIA (RTX 4070 Mobile) performance gotchas

### Takeaway
The blur forks are GPU-heavy and can cause cursor lag or stutter on Wayland. Hybrid laptops add a separate class of problems: KWin composites on the iGPU while external monitors are wired to the dGPU. `KWIN_DRM_DEVICES` (dGPU first) is the most-cited workaround, but results are inconsistent, and it costs battery and can break GPU switching.

### Cited Findings
- Blur forks: resource-intensive with many windows, which can cause cursor latency or stutter on Wayland. Suggested mitigations are `KWIN_DRM_NO_AMS=1` and toggling `KWIN_FORCE_SW_CURSOR=0/1`. Intel GPUs default to a software cursor because of an upstream bug. — [GitHub 4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass); [GitHub xarblu BBDX](https://github.com/xarblu/kwin-effects-better-blur-dx)
- Hybrid Intel+NVIDIA: halved or poor frame pacing on an external monitor driven by the dGPU under KWin Wayland. — [KDE Discuss: KWin Wayland halved frame pacing hybrid](https://discuss.kde.org/t/kwin-wayland-halved-poor-frame-pacing-on-external-monitor-dgpu-output-in-hybrid-intel-nvidia-setup/47044)
- Forcing the dGPU via `KWIN_DRM_DEVICES` gave smoothness for some users, at the cost of power and GPU switching. Others (including a Plasma 6.6.2 user) found the compositor still showed the Intel GPU. — [KDE Discuss: How to set Nvidia GPU as Plasma 6.6.2 Wayland rendering backend?](https://discuss.kde.org/t/how-to-set-nvidia-gpu-as-plasma-6-6-2-wayland-rendering-backend/44979); [KDE Bug 452219](https://bugs.kde.org/show_bug.cgi?id=452219)
- KDE bug 513593: the cursor is drawn on the iGPU even when the dGPU is busy. `KWIN_DRM_DEVICES` partially mitigates it. — [KDE Bug 513593](https://bugs.kde.org/show_bug.cgi?id=513593)
- Report: massive lag on Plasma 6 Wayland with an RTX 4060 Mobile on driver 590.48.01 (CachyOS). — [CachyOS forum](https://discuss.cachyos.org/t/massive-lag-on-kde-plasma-6-wayland-rtx-4060-mobile-driver-590-48-01/23800)
- KDE bug 481716: KWin drops frames on NVIDIA (Wayland). — [KDE Bug 481716](https://bugs.kde.org/show_bug.cgi?id=481716)

### Inferences
- On the internal panel (wired to Intel), blur runs on the Intel iGPU. Heavy Glass refraction plus many translucent windows may tax it, so lower blur strength or use fewer blurred windows if stutter appears. Check which GPU KWin renders on with `qdbus6 org.kde.KWin /KWin supportInformation`.

### Gaps
- No source specifically benchmarks blur cost on Intel iGPU vs. RTX 4070. NVIDIA driver version recommendations for Ubuntu 26.04 were not researched.

## Summary install matrix (Kubuntu 26.04)

| Component | Status on 6.6 Wayland | How to install |
|---|---|---|
| Stock KWin Blur | Built in | Desktop Effects (no install) |
| Better Blur (taj-ny forceblur) | **Archived Nov 2025, 6.4 only: avoid** | n/a |
| Better Blur DX (xarblu) | Supports 6.5–6.7 | Build from source (`kwin-dev` + KF6 deps), `./build.sh` |
| Glass (4v3ngR) | Supports 6.6–6.7, X11 dropped | Build from source (+ `vulkan-headers`) |
| Kvantum | Packaged 1.1.5 (upstream 1.1.10) | `sudo apt install qt6-style-kvantum qt6-style-kvantum-themes` |
| Darkly | Active Qt6 Lightly fork | Build from source (`./install.sh QT6`) |
| Klassy | v6.7.1 (Aug 2026), Plasma 6.6.1+ | Build/install per GitHub README |
| Lightly (original/forks) | Abandoned or WIP | Avoid |
| Panel Colorizer | Plasma 6 maintained | Get New Stuff, plus optional C++ plugin for blur |

All sources are cited in the sections above. Rebuild every compiled component after each KWin/Plasma update, keeping `kwin-dev` at the same version as `kwin-wayland`.
