# KDE Plasma transparency rices on r/unixporn (Plasma 6 era, 2024–2026)

> **Method note (read first).** Reddit could not be reached directly from this research environment. WebFetch refuses reddit.com and old.reddit.com, WebSearch rejects reddit.com as a domain filter, and the reddit `.json` search endpoint returned an HTML block page. A follow-up curl attempt against reddit's API endpoints was denied by the sandbox, and I did not try to work around that. Because of this, **upvote counts, post dates and the posters' own comment-listed components could not be verified from Reddit itself.** What follows is built from:
> (a) r/unixporn post URLs and titles that appear in GitHub READMEs and curated lists, with any upvote figure attributed to the list that reported it;
> (b) the GitHub dotfiles repos of Plasma 6 rices (most are "unixporn-style" and some are directly linked to posts), with components read from the READMEs;
> (c) the unixporn X mirror bot.
> GitHub repo metadata (stars, creation dates) came from the GitHub API on 2026-12-05. Before final use, the report writer or the user should open the Reddit URLs in a normal browser to confirm scores and dates.

## Which KDE rices on r/unixporn got the most upvotes in 2024–2026, especially transparency/blur-heavy ones?

### Takeaway
Reliable upvote rankings could not be pulled from Reddit. The one secondhand figure found: "[KDE] My first rice" (Oct 2024, post ID 1fvwbue) is cited at about 1.7k upvotes. Several other [KDE] posts from 2024–2026 and about 15 Plasma 6 glass/blur rice repos (most built for Wayland, several with installers) were identified with their full component lists. Together they cover frosted glass, macOS Tahoe "Liquid Glass", Catppuccin, Material You and monochrome/Nothing-OS styles.

### Cited Findings

**A. r/unixporn posts identified (URL and title confirmed via secondary sources; scores not verified on Reddit)**

1. **"[KDE] My first rice"**: https://www.reddit.com/r/unixporn/comments/1fvwbue/kde_my_first_rice/ . Reported at **~1.7k upvotes**. Layan Kvantum theme, Arc Plasma style, centered dock. The post ID implies about Oct 2024, so Plasma 6.1/6.2 era. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
2. **"[KDE] I love it"**: https://www.reddit.com/r/unixporn/comments/1fyyywo/kde_i_love_it/ . macOS-like: Apple Sequoia global theme, Lightly app style for transparency, BeautyDream icons, Fastfetch. About Oct 2024. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
3. **"[KDE] I just learned how to customize kde"**: https://www.reddit.com/r/unixporn/comments/1k1x2bq/kde_i_just_learned_how_to_customize_kde/ . Edna global theme, SF fonts, Kitty and Starship. About Apr 2025. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
4. **"[KDE] My Plasma thinks it's Gnome"**: https://www.reddit.com/r/unixporn/comments/1l96act/kde_my_plasma_thinks_its_gnome/ . GNOME-style top bar on Plasma; about Jun 2025. It is listed in the curated [awesome-unixporn](https://github.com/0PandaDEV/awesome-unixporn) KDE section, with dotfiles at [yayuuu/my-configs](https://github.com/yayuuu/my-configs). — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible); [awesome-unixporn](https://github.com/0PandaDEV/awesome-unixporn)
5. **"[KDE] Yet Another Rice"**: https://www.reddit.com/r/unixporn/comments/1pgcy8d/kde_yet_another_rice/ . About Dec 2025. Cited as inspiration for the glass/blur "Glasswork" rice. Components not retrievable. — [Duckmannnn/Glasswork](https://github.com/Duckmannnn/Glasswork)
6. **"[KDE Plasma] My First Rice - Monochrome"**: https://www.reddit.com/r/unixporn/comments/1tg82cr/kde_plasma_my_first_rice_monochrome/ . About 2026. Monochrome style. Components not retrievable. — [Duckmannnn/Glasswork](https://github.com/Duckmannnn/Glasswork)
7. **"[KDE] Liquid Glass KWin Effect + Blur Glassy Plasma/Kvantum Theme"**: posted to r/unixporn and mirrored by the @bot_unixporn X account on about **Jun 18, 2026** (https://x.com/bot_unixporn/status/2067418294471000254). The direct Reddit URL sits behind a t.co link that could not be resolved. Given the title, it probably showcases the "Glass" KWin effect ([4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)) with a blurred Plasma/Kvantum theme, but that link is an inference, not confirmed.
8. **Older or contrast posts:** "[KDE] Arch Linux" (Gruvbox), https://www.reddit.com/r/unixporn/comments/tfh7l5/kde_arch_linux/ , is **Plasma 5, about 2022**. "[KDE] First rice, how well did I do?", https://www.reddit.com/r/unixporn/comments/r2aqyd/kde_first_rice_how_well_did_i_do/ , is a **Plasma 5 Latte Dock layout, about Nov 2021, X11-era**. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)

**B. Plasma 6 glass/blur rices with public dotfiles (GitHub; stars and dates from the GitHub API on 2026-12-05)**

9. **Sirca Shell** ([onuroluc/sirca-shell](https://github.com/onuroluc/sirca-shell), 57 stars, Sep 2026). A custom top bar and dock that *replace* Plasma panels. "Everything is blurred and see-through"; blur and glass edges come from an optional KWin effect plugin built against the exact KWin version. **Wayland only. Built on Ubuntu 26.04 with Plasma 6.6**, which is very close to the user's Kubuntu 26.04 setup. Multi-monitor: wallpaper goes on every screen, while the bar and dock sit on the primary screen by default. The author says it was tested only on two virtual screens. It takes over the Meta, Meta+Space and Alt+Tab shortcuts, and `sirca-shell-switch off` restores the stock panels. 7 colour accents, light and dark. — [README](https://github.com/onuroluc/sirca-shell)
10. **KDE Plasma Liquid Glass Theme** ([david-x3d/kde-plasma-liquid-glass-theme](https://github.com/david-x3d/kde-plasma-liquid-glass-theme), 16 stars, May 2026). macOS Tahoe look. Components: Darkly app style, BreezeEnhanced window decoration, WhiteSur icons, modified Layan Plasma style, Better Blur DX, KDE Rounded Corners, plus a Vesktop/Discord CSS theme. The installer supports Debian/Ubuntu/**Kubuntu**. The README notes that Better Blur DX "officially supports Plasma 6.5-6.6" and that KWin effects must be rebuilt after each Plasma upgrade. — [README](https://github.com/david-x3d/kde-plasma-liquid-glass-theme)
11. **"2026 Liq Glass for KDE Plasma"** ([qusaismael/dotfiles](https://github.com/qusaismael/dotfiles), 14 stars, Mar 2026). Heavy translucency via KWin Blur and Kvantum. A glass dock pop-up app grid built from native Folder View imitates the Tahoe launcher. Rounded corners and traffic-light buttons. Shipped as a konsave `.knsv` profile; the user installs the Kvantum theme and decoration themselves. — [README](https://github.com/qusaismael/dotfiles)
12. **Fedora KDE glass desktop** ([adot-7/dotfiles](https://github.com/adot-7/dotfiles), Nov 2026). "Clear Glass" Plasma style, which is Breeze with near-transparent frosted panels. A Klassy "Adwaita Glass" preset with 12 px corners. kde-material-you-colors generates the colour scheme from the wallpaper. Ghostty with a frosted background. Custom QML widgets (Today, Agents, GitHub, Focus, Now Playing) are on the KDE Store. A KWin script adds "maximize with gaps", and the widget layout is handled per screen for multi-monitor. Tip from the README: set Ghostty to server-side decorations so the blur lines up. — [README](https://github.com/adot-7/dotfiles)
13. **Glasswork** ([Duckmannnn/Glasswork](https://github.com/Duckmannnn/Glasswork), Jun 2026). Fedora KDE, Wayland. Three separate bottom panels. KWin blur, translucency and wobbly windows. Zen Browser with Transparent Zen and Better Blur DX force blur. Widgets: Modern Clock, Plasmusic Toolbar, Kurve (CAVA visualizer), Kara, Just Weather, Panel Colorizer, KVitals. Live wallpaper through Smart Video Wallpaper Reborn, sourced from D3Ext/aesthetic-wallpapers. Includes a build log and a troubleshooting doc. — [README](https://github.com/Duckmannnn/Glasswork)
14. **Catppuccin Mocha Plasma 6 rice** ([exophs/plasma-catppuccin-rice](https://github.com/exophs/plasma-catppuccin-rice), Oct 2026). Top bar of Panel Colorizer "pills": Kara, global menu, now playing, visualizer, clock, CPU/RAM, power menu. Floating fit-to-content dock. KDE Rounded Corners with a mauve outline. Blur behind Konsole, menus and panels. Klassy decorations, Kvantum Catppuccin, Papirus-Dark icons, Catppuccin cursors. Konsole at 90% opacity with blur, plus starship, fastfetch, btop, cava, Spicetify and Plymouth. `plasma/layout.js` puts a **top bar and dock on every screen**. Tested on Plasma 6.7, Wayland. — [README](https://github.com/exophs/plasma-catppuccin-rice)
15. **Jarex985 "islands" Plasma 6.6 rice** ([Jarex985/kde-dotfiles](https://github.com/Jarex985/kde-dotfiles), Feb 2026). konsave profile with Klassy, Panel Colorizer presets ("Rhyvor Top/Bottom v3"), kde-material-you-colors, Better Blur DX, Vinyl Plasma theme, Volantes Cursors (Light), Papirus, Kitty, JetBrains Mono, plus the Apdatifier, Kurve and Modern Clock plasmoids. Krohnkite and Klear are optional. — [README](https://github.com/Jarex985/kde-dotfiles)
16. **Summit desktop** ([VicegerentPrince/summit-desktop](https://github.com/VicegerentPrince/summit-desktop), 6 stars, Oct 2026). Described as "a fast, glassy Plasma 6 desktop", with Liquid Glass widgets and wallpaper-matched colours. Only the repo description was reviewed. — [GitHub search listing](https://github.com/VicegerentPrince/summit-desktop)
17. **lavaglass** ([cybWasHere/lavaglass](https://github.com/cybWasHere/lavaglass), Oct 2026). Lava-lamp wallpaper that reacts to music, glass windows over blur, rounded corners. Only the repo description was reviewed. — [repo](https://github.com/cybWasHere/lavaglass)

**C. Non-transparent standouts, for contrast**

18. **revaljonathan/Rice** ([repo](https://github.com/revaljonathan/Rice), 19 stars, Dec 2025). Catppuccin Mocha Flamingo. Papirus teal icons, Catppuccin cursors, Inter and JetBrains Mono, Kitty, Panel Colorizer bar. Widgets: Kara, Plasmusic Toolbar, Window Title applet, Command Output, Shutdown-or-Switch. KDE Rounded Corners, Krohnkite tiling, fuzzel launcher, SDDM eucalyptus-drop. The author states "Blur/transparency: none", apart from Kitty opacity at 0.975. — [README](https://github.com/revaljonathan/Rice)
19. **bitpunk-theme** ([bitr8/bitpunk-theme](https://github.com/bitr8/bitpunk-theme), 16 stars, Nov 2025). A complete **cyberpunk** Plasma 6 theme with a cyan/magenta/yellow palette tuned for OLED. — [repo listing](https://github.com/bitr8/bitpunk-theme)
20. **Nothing OS rices** ([buddi0812/nothing-kde-rice](https://github.com/buddi0812/nothing-kde-rice), 9 stars; [byteoverride/nothing-rice](https://github.com/byteoverride/nothing-rice), 7 stars, 2026). Monochrome, near-black with one red accent, a "dynamic island", GNOME-style top bar. — [repo](https://github.com/buddi0812/nothing-kde-rice); [repo](https://github.com/byteoverride/nothing-rice)
21. **umbra** ([MrGilfy/umbra](https://github.com/MrGilfy/umbra), Sep 2026). Pure-black monochrome with white outlines and a floating dock. Klassy, YAMIS icons, Ghostty, Konsave export. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
22. **anas1412/dotfiles** (11 stars, May 2026). Material You / Tokyo Night on Wayland using Kvantum, kwin-effects-glass, Kitty, fish and GNU Stow. — [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible); [repo](https://github.com/anas1412/dotfiles)

### Inferences
- Judging by the posts that turn up in curated lists, the biggest-scoring [KDE] posts in 2024–2025 were "first rice" and macOS-like setups (Layan, Apple Sequoia, Lightly). In 2026 the trend moves to "Liquid Glass" (macOS Tahoe) looks built on Better Blur DX or the Glass KWin effect.
- Of all the rices found, Sirca Shell (Ubuntu 26.04 / Plasma 6.6 / Wayland) and exophs' Catppuccin rice (a panel on every screen, Plasma 6.7) are the closest match to the user's Kubuntu 26.04 multi-monitor Wayland setup. Sirca's multi-monitor support is explicitly untested on real hardware.

### Gaps
- No verified upvote counts or dates from Reddit itself. The "1.7k" figure is secondhand, from the rice-bible README. Post dates above are inferred from base-36 post IDs plus context.
- The poster-listed component comments on Reddit (usually in the OP's "details" comment) could not be read. For Reddit-only posts (#3–#8), components come from the rice-bible's summary or are unknown.
- The direct Reddit URL for the June 2026 "Liquid Glass KWin Effect" post was not resolved.
- yayuuu/my-configs now lists niri and quickshell, so the repo may have moved on from the Plasma setup in the June 2025 post.

## What components recur most across them?

### Takeaway
The recurring Plasma 6 stack is: a blur KWin effect (Better Blur DX, the successor of taj-ny's Better Blur, or the newer "Glass" effect), Panel Colorizer for floating "island" or transparent panels, Klassy (or Darkly/BreezeEnhanced) decorations, Kvantum app styles, KDE Rounded Corners, Papirus or WhiteSur icons, and konsave for packaging. Latte Dock is effectively gone, replaced by native floating panels.

### Cited Findings
- **Better Blur DX** ([xarblu/kwin-effects-better-blur-dx](https://github.com/xarblu/kwin-effects-better-blur-dx), 763 stars, created Nov 2025, active Oct 2026) is the maintained fork that superseded taj-ny's Better Blur ([taj-ny/kwin-effects-forceblur](https://github.com/taj-ny/kwin-effects-forceblur), 883 stars, last push Aug 2025). It force-blurs any window, but the windows must be transparent for the blur to show. It is used in Jarex985, Glasswork, david-x3d and the fedora-kde-rice repos. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible); [david-x3d README](https://github.com/david-x3d/kde-plasma-liquid-glass-theme)
- **Glass KWin effect** ([4v3ngR/kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass)) adds Apple-style "liquid glass" refraction plus blur, with separate blur and noise strengths for docks, decorations and content. Supported on **Plasma 6.7 and 6.6**. 6.5 and X11 builds are frozen at an older commit. The README warns that enabling the Translucency effect weakens all blur plugins. — [README](https://github.com/4v3ngR/kwin-effects-glass)
- **Panel Colorizer** ([luisbocanegra/plasma-panel-colorizer](https://github.com/luisbocanegra/plasma-panel-colorizer), 1,304 stars) is called "the single biggest upgrade" for turning panels into floating islands, docks or bars, with blur and shadows. The rice-bible says "Latte Dock is dead; don't install it". KDE Discuss recommends it over switching Plasma style when you want a transparent panel. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible); [KDE Discuss](https://discuss.kde.org/t/make-panel-transparent/48331)
- **Klassy** ([paulmcauley/klassy](https://github.com/paulmcauley/klassy)): configurable blur and titlebar transparency. The current branch needs **Plasma 6.6+**. Used in adot-7, exophs, Jarex985 and umbra. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
- **Kvantum** (translucent, blurred app styles; Catppuccin and WhiteSur Kvantum variants) appears in qusaismael, exophs, anas1412 and "[KDE] My first rice" (Layan Kvantum). — sources above
- **KDE Rounded Corners** ([matinlotfali/KDE-Rounded-Corners](https://github.com/matinlotfali/KDE-Rounded-Corners)) works on X11 and Wayland. Used in exophs, david-x3d and revaljonathan. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
- **Icons:** Papirus (exophs, Jarex985, revaljonathan, ashx-dev7), WhiteSur (david-x3d), Tela Circle Nord (Utterly Nord). **Cursors:** Catppuccin, Volantes. **Fonts:** Inter, JetBrains Mono, SF. — sources above
- **Common widgets:** Kara (workspace pills), Plasmusic Toolbar, Kurve (audio visualizer), Modern Clock, Application/Window Title, Command Output, Apdatifier. Liquid-glass widgets come from [jaxparrow07/liquidglass-kde-widgets](https://github.com/jaxparrow07/liquidglass-kde-widgets). — sources above
- **Colours:** kde-material-you-colors (wallpaper-derived) shows up in adot-7, Jarex985 and anas1412. The Catppuccin Mocha palette is the most common fixed palette (exophs, revaljonathan, ashx-dev7, omar-elhadi). — sources above
- **Older glass themes:** Utterly Nord, "glassy, translucent Nord", is a Plasma 5 global theme that needs the Blur, Background Contrast and Translucency effects. AeroThemePlasma is a full Win7 Aero glass replica targeting Plasma 6.8. — [Utterly-Nord README](https://github.com/HimDek/Utterly-Nord-Plasma); [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)

### Inferences
- For a "glassy" Plasma 6.6 look, the minimum set appears to be: a blur effect (stock KWin Blur works, Better Blur DX or Glass go further), a translucent Plasma style or Panel Colorizer, a Kvantum theme with transparency, and app-level opacity (Konsole/Kitty/Ghostty).

### Gaps
- There is no quantitative frequency count across Reddit posts, because Reddit was unreachable. The recurrence above is based on about 15 repos and curated lists.

## Are dotfiles or "how-to" comments available?

### Takeaway
Yes for the GitHub-hosted rices. Most ship install scripts or konsave profiles, with dry-run modes and backups. The Reddit OP "details" comments could not be read.

### Cited Findings
- konsave `.knsv` profiles: qusaismael (`konsave -i glassy-kde-dots.knsv`) and Jarex985 (`install.sh` applies the profile and installs plasmoids from the KDE Store). — [qusaismael](https://github.com/qusaismael/dotfiles); [Jarex985](https://github.com/Jarex985/kde-dotfiles)
- Scripted installers with dry run: david-x3d (`scripts/install.sh --dry-run` / `--full-setup`, with an apt path for Kubuntu), Sirca Shell (`./install.sh --dry-run`), adot-7 (`./install.sh --dry-run`), exophs (`./install.sh --no-layout` keeps your own panels; backups go to `~/.config/catppuccin-rice-backup-*`). — repos above
- Glasswork ships a "journey" build log and a troubleshooting doc instead of dotfiles. — [Glasswork](https://github.com/Duckmannnn/Glasswork)
- Curated lists of posts with dotfiles: [awesome-unixporn](https://github.com/0PandaDEV/awesome-unixporn) (KDE section) and [debian-kde-rice-bible](https://github.com/Arihant101/debian-kde-rice-bible), which also has a build-order guide: colours, icons/fonts, Kvantum, decoration, panels, effects, terminal, apps, then boot/login.

### Inferences
- The rice-bible warns that global themes can wipe settings (it links an r/kde thread). Applying components one at a time, or using konsave with a backup, is the safer route.

### Gaps
- OP how-to comments on Reddit could not be accessed.

## Variety and compatibility with Kubuntu 26.04 / Plasma 6.6.7 Wayland / multi-monitor

### Takeaway
Nearly all 2025–2026 rices are Wayland-native. The main risk is that compiled KWin effects (Better Blur DX, Glass, Rounded Corners, Sirca's plugin) are tied to the exact KWin version and must be rebuilt after Plasma updates. Latte Dock rices are Plasma 5 / X11-era and should be skipped.

### Cited Findings
- Compiled KWin effects "must be rebuilt after every Plasma" upgrade, otherwise they silently stop loading. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible); [exophs](https://github.com/exophs/plasma-catppuccin-rice); [Sirca Shell](https://github.com/onuroluc/sirca-shell)
- X11-only tools to avoid on Wayland: picom, polybar, xscreensaver and similar. KWin already handles blur, shadows and animations. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
- **Latte Dock / X11 dependence:** "[KDE] First rice, how well did I do?" (Plasma 5 Latte) and [ComplexPlatform/KDE-dotfiles](https://github.com/ComplexPlatform/KDE-dotfiles), which uses Latte and Polybar, are flagged as older. — [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
- **Glass effect version support:** 6.6 and 6.7 only. **Better Blur DX:** officially 6.5–6.6 per david-x3d. **Klassy:** 6.6+. All three match Plasma 6.6.7. — [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass); [david-x3d](https://github.com/david-x3d/kde-plasma-liquid-glass-theme); [rice-bible](https://github.com/Arihant101/debian-kde-rice-bible)
- **Multi-monitor:** exophs' `layout.js` puts a bar and dock on every screen. Sirca Shell puts the bar and dock on the primary screen only by default and is untested on real multi-monitor hardware. adot-7 keeps a widget layout per screen and resolution. — repos above
- **Style variety covered:** frosted glass (adot-7, qusaismael, Glasswork), macOS Tahoe Liquid Glass (david-x3d, Sirca, Summit), Catppuccin (exophs, revaljonathan), Material You (Jarex985, anas1412), cyberpunk (bitpunk), monochrome / Nothing OS (umbra, nothing-rice), GNOME-like (the "My Plasma thinks it's Gnome" post), Nord glass (Utterly Nord, Plasma 5). — sources above

### Inferences
- On Kubuntu, Better Blur DX and Glass will most likely need to be built from source against the installed KWin 6.6.7 dev packages. david-x3d's installer automates this for Debian/Ubuntu-family systems.

### Gaps
- No confirmation of how each rice behaves on Kubuntu 26.04 specifically, apart from Sirca Shell (developed on Ubuntu 26.04 + Plasma 6.6).
