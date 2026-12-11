# shrinks bunny.txt's braille art by half into bunny-mini.txt (run once by hand)
import sys
from pathlib import Path
here = Path(__file__).parent
rows = [l.split("𖦹")[0].rstrip() for l in (here / "bunny.txt").read_text().splitlines()]
BITS = [(0, 0, 0x01), (0, 1, 0x02), (0, 2, 0x04), (1, 0, 0x08), (1, 1, 0x10), (1, 2, 0x20), (0, 3, 0x40), (1, 3, 0x80)]
w = max(map(len, rows)) * 2
dots = [[0] * w for _ in range(len(rows) * 4)]
for r, line in enumerate(rows):
    for c, ch in enumerate(line):
        b = ord(ch) - 0x2800 if 0x2800 <= ord(ch) <= 0x28FF else 0
        for dx, dy, m in BITS:
            if b & m:
                dots[r * 4 + dy][c * 2 + dx] = 1
small = [[max(dots[y][x], dots[y][x + 1], dots[y + 1][x], dots[y + 1][x + 1]) for x in range(0, w - 1, 2)] for y in range(0, len(dots) - 1, 2)]
out = []
for y in range(0, len(small), 4):
    line = ""
    for x in range(0, len(small[0]), 2):
        b = sum(m for dx, dy, m in BITS if y + dy < len(small) and x + dx < len(small[0]) and small[y + dy][x + dx])
        line += chr(0x2800 + b)
    out.append(line.rstrip("⠀"))
while out and not out[-1]: out.pop()
while out and not out[0]: out.pop(0)
lead = min(len(l) - len(l.lstrip("⠀")) for l in out if l)
(here / "bunny-mini.txt").write_text("\n".join(l[lead:] for l in out) + "\n")
