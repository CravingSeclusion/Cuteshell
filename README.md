# cuteshell ♡

*a soft, stitched-together desktop shell for Hyprland, made with Quickshell*

Pastel gingham, sewn-patch cards, bows and strawberries, and a strawberry charm swinging under the clock. Calm and airy first, cute in every corner.

| | |
|---|---|
| ![desktop](screenshots/desktop.png) | ![control centre](screenshots/control.png) |
| ![launcher](screenshots/launcher.png) | ![lock screen](screenshots/lock.png) |
| ![session](screenshots/session.png) | ![media](screenshots/media.png) |

> Screenshots are generated with `scripts/screenshots.sh` (see below).

## Features

- **Bar**: three floating stitched islands: launcher charm, workspace beads (the active one has a face), window title, a serif clock with a date tag and a swinging heart charm, system tray with menus, media button, a status chip (network, Bluetooth, volume, battery, notifications) and a power button. Scroll the status chip to change volume.
- **Calendar**: drops from the clock; scroll or use the arrows to flip months.
- **Launcher**: fuzzy app search that remembers what you open most. Type `=` for a calculator (powered by `qalc`; Enter copies the answer) or `@` to pick a wallpaper.
- **Notifications**: letter-style popups with actions that pause while hovered, plus a history list, clear-all and a do-not-disturb mode (critical ones still come through).
- **OSD**: a little bubble for volume and brightness.
- **Control centre**: toggles for Wi-Fi, Bluetooth, quiet time, stay awake (idle inhibitor), microphone and screenshots; volume and brightness sliders with smiling knobs; the media player; notification history. Wi-Fi and Bluetooth tiles open pages to connect networks (with password entry) and pair devices.
- **Media**: cover art, seek line, controls and a player switcher, in the control centre and as its own popout.
- **Session menu**: lock, nap, log out, restart and goodnight, with keyboard navigation.
- **Lock screen**: PAM password check (with faillock), big serif clock, media controls. Locks automatically after a configurable idle time.
- **Wallpaper**: the built-in gingham desk with drifting clouds and a pinned polaroid, or any image or looping video.
- **Dock**: pinned and running apps; it peeks up from the bottom edge, and stays up on empty workspaces.
- **App theming**: every wallpaper change recolours your apps to match: open and new terminals, Firefox (CaelestiaFox), Discord (Vencord & co.), Spotify (Spicetify), GTK, Qt, Hyprland borders, fuzzel and btop. Pastel wallpapers give light themes, dark ones dark themes.

## Dependencies

| Package | Used for |
|---|---|
| `quickshell` (0.3.2 or newer, `quickshell-git` on Arch) | the shell itself |
| `hyprland` | compositor, workspaces, global shortcuts |
| `qt6-multimedia` + `qt6-multimedia-ffmpeg` | video wallpapers |
| `ttf-material-symbols-variable` (Material Symbols Rounded) | icons |
| `networkmanager`, `bluez`, `pipewire`, `upower` | status, toggles and the control centre |
| `brightnessctl` | brightness (optional; hidden when there is no backlight) |
| `libqalculate` | `qalc` for the launcher calculator |
| `grim`, `slurp`, `wl-clipboard`, `libnotify` | screenshots |
| `caelestia-cli` | app theming engine (`scripts/theme.py`) |
| `jq` | `scripts/start.sh` |
| `imagemagick` | only to rebuild stickers with `scripts/make-stickers.sh` |

Fraunces and Nunito ship in `assets/fonts` and load automatically.

## Install

### What you need

- **Arch Linux** or an Arch-based distro (EndeavourOS, CachyOS, Garuda…) with **Hyprland** already working.
- **yay** or **paru** (an AUR helper) for `caelestia-cli`, which recolours your apps. Without one, the shell still works and only the app theming is off.
- Another Quickshell shell (Caelestia, for example) can stay installed. cuteshell only takes over while it runs.

### 1. Get the files

**With git** (easiest to update later):

```sh
git clone https://github.com/CravingSeclusion/Cuteshell.git ~/Projects/cuteshell
```

**Or as a zip**: on GitHub press **Code → Download ZIP** (or grab the zip from **Releases**), then unpack it to `~/Projects/cuteshell`:

```sh
mkdir -p ~/Projects
unzip ~/Downloads/Cuteshell-main.zip -d ~/Projects
mv ~/Projects/Cuteshell-main ~/Projects/cuteshell
```

You can keep the folder somewhere else; the rest of this guide assumes `~/Projects/cuteshell`.

### 2. Run the installer

```sh
cd ~/Projects/cuteshell
bash install.sh
```

It asks for your password for pacman, then:

- installs the packages from the table above: official ones with pacman, and `caelestia-cli` from the AUR.
- links the folder to `~/.config/quickshell/cuteshell`. If something is already there, it is moved to `cuteshell.bak-<time>`.
- copies the fonts to `~/.local/share/fonts/cuteshell`.
- builds the Discord theme if Equicord, Vencord, Vesktop or Equibop is installed.
- points Spicetify at the `caelestia` theme if you haven't picked one.

Options: `--noconfirm` (don't ask), `--no-deps` (skip packages), `--aur-helper=yay|paru`. Running it again is safe; it only does what is missing.

### 3. Start it

```sh
~/Projects/cuteshell/scripts/start.sh
```

This stops any other Quickshell shell first, so you don't get two bars. If nothing shows up, run `qs -c cuteshell` in a terminal: it prints the errors.

### 4. Start it when you log in

Add one line to your Hyprland config, and remove the line that starts your old shell (for example `exec-once = caelestia shell -d` or `exec-once = qs -c caelestia`):

```ini
exec-once = ~/Projects/cuteshell/scripts/start.sh            # hyprland.conf
```
```lua
hl.exec_cmd("~/Projects/cuteshell/scripts/start.sh")      -- hyprland.lua
```

### 5. Keybinds

If you use Caelestia's dotfiles, its keybinds already work: cuteshell answers to the same names. Otherwise add some to `hyprland.conf` (all the names are in [Keybinds](#keybinds)):

```ini
bindi = SUPER, Super_L, global, caelestia:launcher            # tap SUPER: launcher
bindin = SUPER, catchall, global, caelestia:launcherInterrupt # SUPER + another key: no launcher
bind = SUPER, K, global, caelestia:showall                    # control centre
bind = SUPER, L, global, caelestia:lock
bind = CTRL ALT, Delete, global, caelestia:session
bind = SUPER SHIFT, S, global, caelestia:screenshot
bindl = , XF86AudioPlay, global, caelestia:mediaToggle
```

### 6. Dress up your apps (optional)

App colours follow the wallpaper on their own once `caelestia-cli` is installed. The cutecore restyles need a little setup per app:

- **Discord**: install [Equicord](https://github.com/Equicord/Equicord) or [Vencord](https://vencord.dev), open Discord once, then run `python3 ~/Projects/cuteshell/scripts/discord-theme.py`. If it doesn't switch on by itself, enable `cuteshell.theme.css` in Settings → Themes.
- **Spotify**: install `spotify` and `spicetify-cli`, close Spotify, run `spicetify backup apply` once, then `bash install.sh --no-deps` again (or `spicetify config current_theme caelestia color_scheme caelestia && spicetify apply`).
- **Firefox**: install the CaelestiaFox add-on (search for it on addons.mozilla.org) for the colours. The cutecore window and new-tab styles are copied into your profile automatically; restart Firefox to see them.
- **Terminal** (fish + foot + starship): add `source ~/Projects/cuteshell/extras/terminal/cute.fish` to `~/.config/fish/config.fish` for the bunny greeting and prompt, and `include=~/.config/foot/cuteshell.ini` at the end of `~/.config/foot/foot.ini` for the padding and cursor. Both switch themselves off when you use another shell.

### Updating

```sh
cd ~/Projects/cuteshell && git pull                # or unpack the new zip over the folder
bash install.sh --no-deps
~/Projects/cuteshell/scripts/start.sh
```

### Uninstalling

```sh
python3 ~/Projects/cuteshell/scripts/theme.py --restore   # give your apps their old look back
qs kill -c cuteshell
rm ~/.config/quickshell/cuteshell                      # the link; a cuteshell.bak-* folder next to it is your old one
rm -r ~/.local/share/fonts/cuteshell ~/.config/cuteshell
```

Then remove the `exec-once` line from your Hyprland config and start your previous shell again.

## Configuration

Settings live in `~/.config/cuteshell/settings.json`. The file is created on first start and reloads live when you save it.

| Key | Default | |
|---|---|---|
| `shortcutAppid` | `"caelestia"` | prefix for global shortcuts (see Keybinds) |
| `userName` | `""` | name shown in greetings (falls back to `$USER`) |
| `avatar` | `""` | image path for the control-centre avatar |
| `wallpaper` | `""` | image or video path; empty = gingham desk |
| `wallpaperDir` | `~/Pictures/Wallpapers` | folder the `@` picker browses |
| `desktopPolaroid` | `true` | show the pinned photo on the gingham desk |
| `clock24h` | `true` | |
| `showDock` | `true` | |
| `pinnedApps` | firefox, kitty, thunar, spotify, discord, code-oss | desktop entry ids |
| `doNotDisturb` | `false` | |
| `notifTimeout` | `6000` | popup time in ms |
| `lockAfterMinutes` | `10` | `0` disables the idle lock |
| `logoutCommand`, `suspendCommand`, `rebootCommand`, `poweroffCommand` | loginctl / systemctl | session menu commands |
| `terminal` | `"kitty"` | for apps that need a terminal |

Colours, spacing, radii, fonts and motion are design tokens in `config/Tokens.qml`. The palette was sampled from `assets/wallpapers/background.jpg`.

## App theming

`scripts/theme.py` builds a Material colour scheme from the current wallpaper (the first frame for videos; the gingham desk uses `background.jpg`) with the Caelestia CLI, and hands it to Caelestia's app templates. cuteshell runs it at startup and whenever the wallpaper changes; you can also run it yourself:

```sh
scripts/theme.py ~/Pictures/Wallpapers/clouds.png
scripts/theme.py --restore    # give Caelestia its own scheme back
```

It writes `~/.local/state/caelestia/scheme.json` (Firefox and the Spotify watcher follow that file) but never changes Caelestia's wallpaper. Caelestia's previous scheme is kept in `~/.local/state/cuteshell/caelestia-scheme.json`, and `--restore` puts it back exactly.

Spotify paints playlist and album backdrops with colours from the cover. `extras/spotify/cutecore.css` points those back at the palette, and `theme.py` adds it to the `caelestia` Spicetify theme (`install.sh` selects that theme if you haven't picked one). The Discord theme needs Equicord, Vencord, Vesktop or Equibop; `install.sh` builds it when one is installed.

### Discord theme

`extras/discord/cuteshell.theme.src.css` is a cutecore layout for Equicord / Vencord. Everything stays plain pastel, with stitched seams, Nunito and Fraunces type, and heart window buttons. The server list and DM list are compact (about five each), and the chat sits in the bottom right. The space this frees up becomes sticker patches: a "hello, lovely" banner of friends above the chat, a column of little ones beside it, sweets under the servers, and a sleepy bunny above the user panel. The colours come from `caelestia.theme.css` underneath, so they follow the wallpaper. The sizes are variables at the top of the file (`--cute-guilds-h`, `--cute-list-h`, `--cute-banner-h`, `--cute-strip-w`). Build, install and enable it with:

```sh
scripts/discord-theme.py
```

It needs Fraunces and Nunito installed for your user (`cp assets/fonts/*.ttf ~/.local/share/fonts/ && fc-cache`).

## Keybinds

cuteshell registers Hyprland global shortcuts named like Caelestia's, so existing binds keep working. Bind them as `global, caelestia:<name>` (or `hl.dsp.global("caelestia:<name>")` in Lua). Change the prefix with `shortcutAppid`.

| Shortcut name | Does | Suggested key |
|---|---|---|
| `launcher` (+ `launcherInterrupt`) | toggle launcher (on release, cancelled if another key was pressed) | `SUPER` |
| `sidebar`, `dashboard`, `utilities`, `showall` | toggle control centre | `SUPER + N`, `SUPER + K` |
| `session` | session menu | `CTRL + ALT + Delete` |
| `lock` | lock | `SUPER + L` |
| `clearNotifs` | clear notifications | `CTRL + ALT + C` |
| `toggleDnd` | do not disturb | – |
| `screenshot`, `screenshotFreeze` | area screenshot | `SUPER + SHIFT + S` |
| `screenshotClip`, `screenshotFreezeClip` | full-screen screenshot | – |
| `mediaToggle`, `mediaNext`, `mediaPrev`, `mediaStop` | media keys | `CTRL + SUPER + Space / = / -` |
| `brightnessUp`, `brightnessDown` | brightness | `XF86MonBrightnessUp/Down` |

Everything is also reachable over IPC:

```sh
qs ipc -c cuteshell call shell toggle launcher   # launcher, control, calendar, media, session
qs ipc -c cuteshell call shell lock
qs ipc -c cuteshell call shell lockPreview       # look at the lock screen without locking
qs ipc -c cuteshell call notifs clear
qs ipc -c cuteshell call wallpaper set ~/Pictures/Wallpapers/clouds.png
```

## Project structure

```
shell.qml              entry point: windows, popouts, idle lock
config/                Tokens (design tokens) and Settings (settings.json)
components/            primitives: Surface, Sticker, Sparkles, Face, IconButton,
                       CuteButton, ToggleTile, CuteSlider, Toggle, TextBox, Tag, Popout …
services/              singletons wrapping the system: Audio, Net, Bluez, Power, Media,
                       Notifs, Apps, Brightness, Hypr, Theme, Time, Shell (panel state)
modules/
  bar/                 bar, workspaces, tray, status chip, calendar
  dock/                dock
  launcher/            launcher, app list, calculator, wallpaper grid
  notifications/       notification card and popups
  osd/                 volume / brightness bubble
  controlcenter/       control centre, Wi-Fi and Bluetooth pages
  media/               media card and popout
  session/             session menu
  lock/                lock screen and PAM
  background/          wallpaper, gingham desk, polaroid
  shortcuts/           global shortcuts and IPC
assets/                stickers, gifs, fonts, textures, wallpapers, pam config
scripts/               start.sh, theme.py, discord-theme.py, make-stickers.sh, screenshots.sh
extras/discord/        cutecore Discord theme source
screenshots/           README images
```

`scripts/make-stickers.sh` rebuilds `assets/stickers/` (white outlines, transparent backgrounds) and the fabric textures from `assets/source/`.

## Screenshots

With cuteshell running on an empty workspace:

```sh
scripts/screenshots.sh
```

## Credits

- **Fraunces** by Undercase Type (Phaedra Charles, Flavia Zimbardi), SIL Open Font License 1.1.
- **Nunito** by Vernon Adams, Cyreal and Jacques Le Bailly, SIL Open Font License 1.1.
- **Material Symbols** by Google, Apache License 2.0 (installed system-wide, not bundled).
- **Pictures in `assets/`**: cutecore pixel art and stickers collected from around the web. The original artists are unknown; if one of them is yours, open an issue and it will be credited or removed. `bunny-heart-frame` carries its artist's signature, which is kept intact.
- **Sanrio characters**: `kitty-music.gif` (Hello Kitty) and `melody.gif`, `melody-strawberry.gif`, `melody-sparkle.gif` (My Melody) are © Sanrio Co., Ltd. They are fan art used here for personal, non-commercial decoration.
- `assets/wallpapers/background.jpg`: artist unknown.

## License

The code is MIT licensed (see [LICENSE](LICENSE)). The fonts keep their own licenses, and the pictures belong to their creators.
