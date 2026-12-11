#!/usr/bin/env python3
"""Colour every app from cuteshell's wallpaper, using the Caelestia CLI as the engine.

  theme.py --restore     put Caelestia's own scheme back and re-apply it (run this before
                         switching to another shell)
  theme.py [WALLPAPER]   build a scheme from WALLPAPER (image or video; empty or missing = the
                         cutecore background) and apply it: terminals, Hyprland borders, Discord,
                         Spotify, GTK, Qt, fuzzel, btop... and Firefox through CaelestiaFox.
                         Firefox and Spotify also get the cutecore restyle from extras/ (taken
                         off again by --restore).

The scheme is written to Caelestia's scheme.json (that is what CaelestiaFox and the Spotify
watcher follow), but Caelestia's own wallpaper setting is never touched. Before the first
overwrite, Caelestia's scheme is kept aside so --restore can bring it back exactly.
"""
import configparser
import json
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
FALLBACK = HERE.parent / "assets/wallpapers/background.jpg"
STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home() / ".local/state")
SCHEME = STATE / "caelestia/scheme.json"
KEPT = STATE / "cuteshell/caelestia-scheme.json"
EXTRAS = HERE.parent / "extras"
FONTS = Path.home() / ".local/share/fonts/cuteshell"
SPOTIFY_CSS = Path.home() / ".config/spicetify/Themes/caelestia/user.css"
FIREFOX_HEADER = "/* cuteshell: cutecore Firefox"
BEGIN, END = "/* >>> cuteshell cutecore >>> */", "/* <<< cuteshell cutecore <<< */"


def scheme_for(wall: Path) -> dict:
    out = subprocess.run(["caelestia", "wallpaper", "-p", str(wall)], capture_output=True, text=True, timeout=120)
    if out.returncode != 0:
        raise RuntimeError(out.stderr.strip() or "caelestia could not read the wallpaper")
    return json.loads(out.stdout)


def write_atomic(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp")
    tmp.write_text(text)
    tmp.replace(path)


def current() -> dict:
    try:
        return json.loads(SCHEME.read_text())
    except (OSError, ValueError):
        return {}


def apply(scheme: dict) -> None:
    from caelestia.utils.theme import apply_colours

    apply_colours(scheme["colours"], scheme["mode"])


def with_block(text: str, block: str | None) -> str:
    """Put the cutecore block at the end of text, replacing an old one; block=None removes it.

    >>> with_block("a\\n", "x")
    'a\\n/* >>> cuteshell cutecore >>> */\\nx\\n/* <<< cuteshell cutecore <<< */\\n'
    >>> with_block(with_block("a\\n", "x"), "y") == with_block("a\\n", "y")
    True
    >>> with_block(with_block("a\\n", "x"), None)
    'a\\n'
    """
    start = text.find(BEGIN)
    if start != -1:
        end = text.index(END, start) + len(END)
        text = text[:start] + text[end:].lstrip("\n")
    return text if block is None else f"{text}{BEGIN}\n{block}\n{END}\n"


def firefox_profile() -> Path | None:
    for root in (Path.home() / ".config/mozilla/firefox", Path.home() / ".mozilla/firefox"):
        ini = configparser.ConfigParser()
        ini.read(root / "installs.ini")
        for section in ini.sections():
            if ini[section].get("Default"):
                return root / ini[section]["Default"]
    return None


def dress_apps(on: bool) -> None:
    """The cutecore restyle for Firefox and Spotify: on with cuteshell, off for the other shells."""
    if on:  # the fonts the CSS asks for, by name
        FONTS.mkdir(parents=True, exist_ok=True)
        new = [f for f in (HERE.parent / "assets/fonts").glob("*.ttf")
               if f.name.startswith(("Fredoka", "Quicksand")) and not (FONTS / f.name).exists()]
        for f in new:
            (FONTS / f.name).write_bytes(f.read_bytes())
        if new:
            subprocess.run(["fc-cache", str(FONTS)], capture_output=True)

    profile = firefox_profile()
    for name in ("userChrome.css", "userContent.css") if profile else ():
        target = profile / "chrome" / name
        old = target.read_text() if target.exists() else ""
        if old.strip() and not old.startswith(FIREFOX_HEADER):
            print(f"left {target} alone: it has someone else's CSS in it")
            continue
        css = (EXTRAS / "firefox" / name).read_text().replace("@ASSETS@", (HERE.parent / "assets").as_uri()) if on else ""
        if css != old:
            write_atomic(target, css)
            print(f"firefox {name} {'cutecore' if on else 'cleared'} (restart firefox to see it)")

    if profile:  # websites ask for their light look under cuteshell; 0 (dark) was the setting before
        user_js = profile / "user.js"
        old = user_js.read_text() if user_js.exists() else ""
        pref = f'user_pref("layout.css.prefers-color-scheme.content-override", {1 if on else 0});'
        if on:  # Firefox ignores userChrome.css / userContent.css without it
            pref += '\nuser_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
        new_js = with_block(old, pref)
        if new_js != old:
            write_atomic(user_js, new_js)

    foot = Path.home() / ".config/foot/cuteshell.ini"  # included by foot.ini; prompt/greeting toggle themselves in cute.fish
    foot_ini = (EXTRAS / "terminal/foot.ini").read_text() if on else ""
    if (foot.read_text() if foot.exists() else None) != foot_ini:
        write_atomic(foot, foot_ini)

    # the caelestia folder holds Caelestia's color.ini; user.css is only there with Caelestia's dotfiles
    if SPOTIFY_CSS.exists() or (on and SPOTIFY_CSS.parent.is_dir()):
        old = SPOTIFY_CSS.read_text() if SPOTIFY_CSS.exists() else ""
        new_css = with_block(old, (EXTRAS / "spotify/cutecore.css").read_text().strip() if on else None)
        if new_css != old:
            write_atomic(SPOTIFY_CSS, new_css)
            subprocess.run(["spicetify", "refresh"], capture_output=True, timeout=60)
            print(f"spotify {'cutecore' if on else 'back to plain caelestia'}")


def restore() -> None:
    dress_apps(False)
    if current().get("source") != "cuteshell" or not KEPT.exists():
        return
    scheme = json.loads(KEPT.read_text())
    write_atomic(SCHEME, json.dumps(scheme))
    apply(scheme)
    print(f"restored caelestia's scheme ({scheme['name']}, {scheme['mode']})")


def main(args: list[str]) -> None:
    if args[:1] == ["--restore"]:
        restore()
        return

    wall = Path(args[0]).expanduser() if args and args[0] else FALLBACK
    if not wall.is_file():
        wall = FALLBACK

    old = current()
    if old and old.get("source") != "cuteshell":
        write_atomic(KEPT, json.dumps(old))

    scheme = scheme_for(wall) | {"source": "cuteshell"}
    write_atomic(SCHEME, json.dumps(scheme))
    apply(scheme)
    dress_apps(True)
    print(f"themed from {wall.name} ({scheme['mode']}, {scheme['variant']})")


if __name__ == "__main__":
    main(sys.argv[1:])
