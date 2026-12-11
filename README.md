# sheikah-dotfiles

BotW / Sheikah Slate themed desktop configs, so the second PC can look
the same as this one. Hyprland + quickshell + kitty + KDE apps all in
the stone/bronze/gold slate palette.

## install on the other pc

1. clone this repo somewhere, e.g. `~/sheikah-dotfiles`
2. copy the trees over (merge, don't replace your whole config dir):

```
cp -r .config/* ~/.config/
cp -r .local/share/* ~/.local/share/
```

3. packages you need present (arch/cachyos names):

```
hyprland quickshell kitty fish btop hyprlock dolphin vesktop mpv
kvantum qt6ct papirus-icon-theme bibata-cursor-theme breeze-icons
ttf-jetbrains-mono
```

quickshell needs to be built against your system Qt. the `fetch` logo
needs areofyl fetch with truecolor/depth patches (stock fetch renders
it blocky) — config + logo are in `.config/fetch/`.

fonts: JetBrains Mono (repos) and Hylia Serif Beta (not in repos,
get it wherever, the shell/clock use it).

cursor is Bibata-Modern-Classic, already set in
`.config/hypr/config/environment.lua`.

## per-app notes

- **vesktop**: theme file is in `.config/vesktop/themes/`. enable it in
  settings (Themes → Sheikah Slate) and turn on the ClientTheme plugin.
  `Super+W` launches vesktop (see hypr binds/variables).
- **zen browser**: `userChrome.css` has to go in your profile's
  `chrome/` dir, and `toolkit.legacyUserProfileCustomizations.stylesheets`
  must be true (Profile → about:config). the dir name here is from the
  original machine, yours will differ.
- **dolphin**: the blue was `ColorScheme=KvGnome` hiding in
  `dolphinrc` `[UiSettings]`. it's set to `Sheikah` here — don't let
  dolphin overwrite it back. KDE scheme lives in
  `.local/share/color-schemes/Sheikah.colors`, widget style is the
  local Kvantum `Sheikah` theme (KvFlat base, blues remapped bronze).
- **kitty**: transparent at 0.85 over the global hyprland blur,
  custom tab plate in `tab_bar.py`, corner eye logo. `Super+Return`
  launches it.
- paths: a few files hardcode `/home/nirelusko` (hyprlock eye image
  path). find/replace with your username on the other pc if it differs.

## what's in here

- `.config/hypr/` — full hyprland lua config + hyprlock (slate lock screen)
- `.config/quickshell/` — the shell (bar slab, one-slate launcher/panel)
- `.config/kitty/`, `.config/fish/` — terminal + dangerous fish theme
- `.config/Kvantum/Sheikah/`, `.local/share/color-schemes/` — KDE slate theme
- `.config/gtk-*/`, `qt6ct/`, `kdeglobals`, `dolphinrc` — gtk/qt/dolphin chrome
- `.config/btop/`, `.config/mpv/`, `.config/fetch/`, vesktop/zen/Code themes

no secrets, caches, or backup files in here by design. `*.pre-*` is
gitignored.
