import QtQuick
import qs.config

// The puffy cloud border around the screen. Every circle is drawn twice: first a little
// bigger in lilac, then in white on top, so only the outer edge keeps an outline.
Item {
    id: root

    readonly property real w: width
    readonly property real h: height

    readonly property var f: Tokens.frame
    readonly property real stroke: Tokens.border.frame
    // the windows' box (borders included) as a rounded rect; every cloud stays sky + outline outside it
    readonly property rect win: Qt.rect(f.left + f.gapsOut - f.windowBorder, f.top + f.gapsOut - f.windowBorder,
        w - f.left - f.right - 2 * (f.gapsOut - f.windowBorder), h - f.top - f.bottom - 2 * (f.gapsOut - f.windowBorder))
    readonly property real winR: f.windowRadius + f.windowBorder
    readonly property real base: f.sky + stroke + f.bumpDepth // base line of the cloud, measured from the windows

    // signed distance from p to the windows' rounded rect (negative inside)
    function winDist(px: real, py: real): real {
        const r = winR;
        const dx = Math.abs(px - win.x - win.width / 2) - win.width / 2 + r;
        const dy = Math.abs(py - win.y - win.height / 2) - win.height / 2 + r;
        return Math.hypot(Math.max(dx, 0), Math.max(dy, 0)) + Math.min(Math.max(dx, dy), 0) - r;
    }

    // circles as (x, y, radius), walked clockwise around the windows' rounded rect
    readonly property var puffs: {
        if (w <= 0 || h <= 0)
            return [];
        let a = f.seed >>> 0; // mulberry32, so the shape is the same on every start
        const rand = (lo, hi) => {
            a = (a + 0x6D2B79F5) >>> 0;
            let t = Math.imul(a ^ (a >>> 15), a | 1);
            t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
            return lo + (hi - lo) * (((t ^ (t >>> 14)) >>> 0) / 4294967296);
        };

        const r = winR, x0 = win.x, y0 = win.y, x1 = win.x + win.width, y1 = win.y + win.height;
        const sx = win.width - 2 * r, sy = win.height - 2 * r, arc = Math.PI * r / 2;
        // straight edges and corner arcs: [length, point+normal at t in 0..1]
        const segs = [
            [sx, t => [x0 + r + sx * t, y0, 0, -1]],
            [arc, t => { const g = -Math.PI / 2 + t * Math.PI / 2; return [x1 - r + r * Math.cos(g), y0 + r + r * Math.sin(g), Math.cos(g), Math.sin(g)]; }],
            [sy, t => [x1, y0 + r + sy * t, 1, 0]],
            [arc, t => { const g = t * Math.PI / 2; return [x1 - r + r * Math.cos(g), y1 - r + r * Math.sin(g), Math.cos(g), Math.sin(g)]; }],
            [sx, t => [x1 - r - sx * t, y1, 0, 1]],
            [arc, t => { const g = Math.PI / 2 + t * Math.PI / 2; return [x0 + r + r * Math.cos(g), y1 - r + r * Math.sin(g), Math.cos(g), Math.sin(g)]; }],
            [sy, t => [x0, y1 - r - sy * t, -1, 0]],
            [arc, t => { const g = Math.PI + t * Math.PI / 2; return [x0 + r + r * Math.cos(g), y0 + r + r * Math.sin(g), Math.cos(g), Math.sin(g)]; }]
        ];
        const total = segs.reduce((n, sg) => n + sg[0], 0);
        const at = s => {
            for (let i = 0; i < segs.length; i++) {
                if (s <= segs[i][0] || i === segs.length - 1)
                    return [...segs[i][1](Math.min(1, s / Math.max(segs[i][0], 1e-6))), i % 2 === 1];
                s -= segs[i][0];
            }
        };

        const out = [];
        const D = f.bumpDepth;
        const p1 = rand(0, 6.3), p2 = rand(0, 6.3);
        for (let s = 0; s < total;) {
            const [px, py, nx, ny, onArc] = at(s);
            // the base line drifts slowly in and out; bumps vary, with the odd big one
            const drift = D * 0.4 * (0.5 + 0.3 * Math.sin(s / 170 + p1) + 0.2 * Math.sin(s / 61 + p2));
            const off = drift + rand(0, D * 0.12);
            const u = rand(0, 1);
            const rad = u < 0.1 ? f.puffBig * rand(0.8, 1) : u < 0.55 ? rand(f.puffMin, (f.puffMin + f.puffMax) / 2) : rand((f.puffMin + f.puffMax) / 2, f.puffMax);
            const dist = f.sky + root.stroke + off + rad;
            out.push(Qt.vector3d(px + nx * dist, py + ny * dist, rad));
            // valleys stay above the base line, so it never shows as a straight row
            const v = Math.min(rad * 0.9, (D - off) * rand(0.45, 0.95));
            let step = 2 * Math.sqrt(rad * rad - (rad - v) * (rad - v));
            if (onArc)
                step *= r / (r + dist);
            // a bigger puff further back, peeking out of the valley: clouds, not a scallop
            if (rand(0, 1) < 0.6 && s + step / 2 < total) {
                const [bx, by, bnx, bny] = at(s + step / 2);
                const br = rad * rand(1.1, 1.5);
                const bd = f.sky + root.stroke + off + D * rand(0.3, 0.65) + br;
                out.push(Qt.vector3d(bx + bnx * bd, by + bny * bd, br));
            }
            s += Math.max(step, 4);
        }

        // fluffy clusters in the corners, where the rounded window corner leaves room
        const corners = [[x0 + r, y0 + r, Math.PI * 1.25], [x1 - r, y0 + r, Math.PI * 1.75], [x1 - r, y1 - r, Math.PI * 0.25], [x0 + r, y1 - r, Math.PI * 0.75]];
        for (const [cx, cy, g0] of corners)
            for (const dg of [-0.3, 0.3]) {
                const g = g0 + dg + rand(-0.08, 0.08), rad = f.puffBig * rand(0.85, 1.1);
                const dist = r + f.sky + root.stroke + rad + rand(6, 16);
                out.push(Qt.vector3d(cx + Math.cos(g) * dist, cy + Math.sin(g) * dist, rad));
            }

        // self-check: drop (and report) anything that would reach into the sky gap
        return out.filter(c => {
            const ok = winDist(c.x, c.y) - c.z - root.stroke >= f.sky - 0.5;
            if (!ok)
                console.warn(`CloudFrame: puff at ${c.x.toFixed(0)},${c.y.toFixed(0)} r${c.z.toFixed(0)} too close to windows, dropped`);
            return ok;
        });
    }

    // white fill from the screen edge to the base line
    readonly property var bands: [
        Qt.rect(0, 0, w, win.y - base),
        Qt.rect(0, 0, win.x - base, h),
        Qt.rect(win.x + win.width + base, 0, w, h),
        Qt.rect(0, win.y + win.height + base, w, h)
    ]

    // faint pink puffs inside the top band, kept above its base line
    readonly property var innerPuffs: {
        const rs = [34, 29, 34, 32, 32, 29, 29, 34, 29, 29, 32, 38];
        const out = [];
        for (let i = 0, x = -16; x < w + 40; i++, x += 144)
            out.push(Qt.vector3d(x, win.y - base - rs[i % rs.length] - 4 - (i * 7) % 9, rs[i % rs.length]));
        return out;
    }

    component Puff: Rectangle {
        required property vector3d modelData
        property real grow: 0

        x: modelData.x - modelData.z - grow
        y: modelData.y - modelData.z - grow
        width: (modelData.z + grow) * 2
        height: width
        radius: width / 2
    }

    component Band: Rectangle {
        required property rect modelData
        property real grow: 0

        x: modelData.x - grow
        y: modelData.y - grow
        width: modelData.width + grow * 2
        height: modelData.height + grow * 2
    }

    Repeater {
        model: root.puffs

        Puff {
            grow: Tokens.border.frame
            color: Tokens.color.cloudLine
        }
    }

    Repeater {
        model: root.bands

        Band {
            grow: Tokens.border.frame
            color: Tokens.color.cloudLine
        }
    }

    Repeater {
        model: root.puffs

        Puff {
            color: Tokens.color.cream
        }
    }

    Repeater {
        model: root.bands

        Band {
            color: Tokens.color.cream
        }
    }

    Repeater {
        model: root.innerPuffs

        Puff {
            color: Tokens.color.petal
            opacity: 0.9
        }
    }
}
