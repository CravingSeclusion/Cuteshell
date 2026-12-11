#!/usr/bin/env python3
"""Build the cuteshell Discord theme and turn it on in Equicord / Vencord.

  discord-theme.py              build, install into every client found, and enable it
  discord-theme.py --out FILE   only build, to FILE (for previewing)

Stickers are embedded as data URIs (Discord will not load local files), so the theme
works without a web server. Colours come from caelestia.theme.css, which cuteshell keeps in
step with the wallpaper; this theme is loaded after it.
"""
import base64
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "extras/discord/cuteshell.theme.src.css"
CFG = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
NAME = "cuteshell.theme.css"
# a chubby heart with a rounded tip: a plain silhouette (for masks) and a sticker version with a shine
HEART_PATH = "M16 28.2c-.5 0-1-.2-1.4-.5C10.6 24.9 2.6 18.9 2.6 11 2.6 6.4 6.1 2.8 10.4 2.8c2.4 0 4.4 1.2 5.6 3.1 1.2-1.9 3.2-3.1 5.6-3.1 4.3 0 7.8 3.6 7.8 8.2 0 7.9-8 13.9-12 16.7-.4.3-.9.5-1.4.5z"
SVGS = {
    "heart": f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 31"><path fill="#000" d="{HEART_PATH}"/></svg>',
}
for name, (w, h) in {"heart-cute": (46, 44), "heart-mini": (15, 14)}.items():
    SVGS[name] = (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 32 31">'
        '<defs><linearGradient id="g" x1="0" y1="0" x2="0" y2="1">'
        '<stop offset="0" stop-color="#ffc2d8"/><stop offset="1" stop-color="#f27aa3"/></linearGradient></defs>'
        f'<path d="{HEART_PATH}" fill="url(#g)" stroke="#d9608a" stroke-width="1.6" stroke-linejoin="round"/>'
        '<ellipse cx="9.6" cy="9.4" rx="3.3" ry="2.1" fill="#fff" opacity=".9" transform="rotate(-38 9.6 9.4)"/>'
        '<circle cx="13.4" cy="6.9" r="1" fill="#fff" opacity=".9"/>'
        '<ellipse cx="22.5" cy="17.5" rx="2.4" ry="1.3" fill="#ff98bb" opacity=".55"/>'
        '</svg>'
    )


def data_uri(kind: str, name: str) -> str:
    if kind == "svg":
        return "data:image/svg+xml;base64," + base64.b64encode(SVGS[name].encode()).decode()
    if kind == "gif":
        # gifs never show bigger than ~250px; use the shrunk copy only when it is really smaller
        # (resizing pixel art adds colours and can make the file grow)
        src = ROOT / f"assets/gifs/{name}.gif"
        small = subprocess.run(
            ["magick", str(src), "-coalesce", "-resize", "260x260>", "-fuzz", "3%", "-layers", "Optimize", "gif:-"],
            capture_output=True, check=True,
        ).stdout
        raw = min(small, src.read_bytes(), key=len)
        return "data:image/gif;base64," + base64.b64encode(raw).decode()
    # stickers are shrunk; they never show bigger than ~120px
    raw = subprocess.run(
        ["magick", str(ROOT / f"assets/stickers/{name}.png"), "-resize", "160x160>", "png:-"],
        capture_output=True, check=True,
    ).stdout
    return "data:image/png;base64," + base64.b64encode(raw).decode()


def enable(settings: Path) -> bool:
    data = json.loads(settings.read_text())
    themes = [t for t in data.get("enabledThemes", []) if t != NAME]
    themes.append(NAME)  # last, so it sits on top of the colour theme
    if data.get("enabledThemes") == themes:
        return False
    data["enabledThemes"] = themes
    settings.write_text(json.dumps(data, indent=4))
    return True


def build() -> str:
    css = SOURCE.read_text()
    # @{name} -> any element with a class "name_<hash>", whatever the hash is this build
    css = re.sub(r"@\{([\w-]+)\}", lambda m: f':is([class^="{m[1]}_"], [class*=" {m[1]}_"])', css)
    # fonts go straight into @font-face (variables do not work there)
    css = re.sub(r"\{\{font:([\w-]+)\}\}", lambda m: "data:font/ttf;base64," + base64.b64encode((ROOT / f"assets/fonts/{m[1]}.ttf").read_bytes()).decode(), css)
    # each picture is embedded once, as a variable, however often the theme uses it
    used = {}
    def ref(m):
        var = f"--cute-{m[1]}-{m[2]}"
        used.setdefault(var, (m[1], m[2]))
        return f"var({var})"
    css = re.sub(r'url\("\{\{(sticker|gif|svg):([\w-]+)\}\}"\)', ref, css)
    images = "".join(f'    {var}: url("{data_uri(kind, name)}");\n' for var, (kind, name) in used.items())
    return css + "\n:root {\n" + images + "}\n"


def main() -> None:
    if sys.argv[1:2] == ["--out"]:
        Path(sys.argv[2]).write_text(build())
        return
    css = build()

    targets = 0
    for client in ("Equicord", "Vencord", "vesktop", "equibop"):
        base = CFG / client
        if not base.is_dir():
            continue
        (base / "themes").mkdir(exist_ok=True)
        (base / "themes" / NAME).write_text(css)
        targets += 1
        for settings in base.glob("**/settings/settings.json"):
            if enable(settings):
                print(f"enabled in {settings}")
    print(f"wrote {NAME} ({len(css) // 1024} KiB) for {targets} client(s)")


if __name__ == "__main__":
    main()
