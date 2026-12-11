#!/usr/bin/env bash
# cuteshell installer (Arch Linux + Hyprland). Run it from the cloned repo:  ./install.sh
#   --noconfirm          don't ask (passed on to pacman and the AUR helper)
#   --no-deps            skip packages, only link the config and install fonts
#   --aur-helper=NAME    yay or paru (default: whichever is installed)
# Safe to run again: packages use --needed, and the config link is left alone when it is already right.
set -euo pipefail

repo=$(cd "$(dirname "$0")" && pwd)
chmod +x "$repo"/install.sh "$repo"/scripts/*.sh "$repo"/scripts/*.py  # zips and web uploads lose this
noconfirm=() deps=1 aur=""
for arg in "$@"; do
    case $arg in
        --noconfirm) noconfirm=(--noconfirm) ;;
        --no-deps) deps=0 ;;
        --aur-helper=*) aur=${arg#*=} ;;
        -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $arg (see --help)" >&2; exit 1 ;;
    esac
done

say() { printf '\e[1;35m♡\e[0m %s\n' "$*"; }
warn() { printf '\e[1;33m!\e[0m %s\n' "$*" >&2; }

[[ $EUID -ne 0 ]] || { warn "run this as your user, not root (it asks for sudo when it needs it)"; exit 1; }

if (( deps )); then
    command -v pacman >/dev/null || { warn "no pacman: install the packages from the README yourself, then run with --no-deps"; exit 1; }
    pkgs=(hyprland qt6-multimedia qt6-multimedia-ffmpeg ttf-material-symbols-variable
          networkmanager bluez pipewire wireplumber upower brightnessctl libqalculate
          grim slurp wl-clipboard libnotify jq python rsync dart-sass)
    # quickshell-git (AUR) also provides quickshell; don't swap it out
    pacman -Qq quickshell-git &>/dev/null || pkgs=(quickshell "${pkgs[@]}")
    say "installing packages with pacman"
    sudo pacman -S --needed "${noconfirm[@]}" "${pkgs[@]}"

    if pacman -Qq caelestia-cli &>/dev/null; then
        say "caelestia-cli is already installed"
    else
        [[ -n $aur ]] || aur=$(command -v paru yay 2>/dev/null | head -1 | xargs -r basename)
        if [[ -n $aur ]] && command -v "$aur" >/dev/null; then
            say "installing caelestia-cli (app theming) with $aur"
            "$aur" -S --needed "${noconfirm[@]}" caelestia-cli
        else
            warn "no AUR helper (yay or paru) found: install caelestia-cli yourself for app theming"
        fi
    fi
fi

config=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/cuteshell
mkdir -p "$(dirname "$config")"
if [[ -L $config && $(readlink -f "$config") == "$repo" ]]; then
    say "config already linked: $config"
else
    if [[ -e $config || -L $config ]]; then
        backup=$config.bak-$(date +%Y%m%d-%H%M%S)
        mv "$config" "$backup"
        say "moved the old $config to $backup"
    fi
    ln -s "$repo" "$config"
    say "linked $config -> $repo"
fi

fonts=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/cuteshell
mkdir -p "$fonts"
cp -u "$repo"/assets/fonts/*.ttf "$fonts"/
command -v fc-cache >/dev/null && fc-cache -f "$fonts" >/dev/null
say "fonts installed in $fonts"

# Discord: Equicord / Vencord / Vesktop / Equibop get the cutecore theme (colours from caelestia-cli)
for client in Equicord Vencord vesktop equibop; do
    if [[ -d ${XDG_CONFIG_HOME:-$HOME/.config}/$client ]]; then
        python3 "$repo/scripts/discord-theme.py"
        break
    fi
done

# Spotify: caelestia-cli writes the colours into the "caelestia" Spicetify theme and theme.py adds the
# cutecore CSS to it; Spicetify only has to use that theme. A theme you picked yourself is left alone.
spice=${XDG_CONFIG_HOME:-$HOME/.config}/spicetify
if command -v spicetify >/dev/null; then
    mkdir -p "$spice/Themes/caelestia"
    current=$(sed -n 's/^current_theme *= *//p' "$spice/config-xpui.ini" 2>/dev/null)
    if [[ -z $current || $current == SpicetifyDefault ]]; then
        spicetify config current_theme caelestia color_scheme caelestia >/dev/null
        say "Spicetify set to the caelestia theme (run 'spicetify apply' once with Spotify closed)"
    elif [[ $current != caelestia ]]; then
        warn "Spicetify uses the '$current' theme; for cuteshell's look run: spicetify config current_theme caelestia color_scheme caelestia && spicetify apply"
    fi
fi

cat <<MSG

all done ♡  next steps:
  start it now:      $repo/scripts/start.sh
  start with Hypr:   exec-once = $repo/scripts/start.sh            (hyprland.conf)
                     hl.exec_cmd("$repo/scripts/start.sh")         (hyprland.lua)
  keybinds:          bind = ..., global, caelestia:<name>   (names in the README)
  Discord theme:     $repo/scripts/discord-theme.py   (run again after installing Equicord / Vencord)
MSG
