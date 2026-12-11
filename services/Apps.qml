pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// App search with a small usage memory so favourites float up.
Singleton {
    id: root

    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay).sort((a, b) => a.name.localeCompare(b.name))

    function score(app: var, q: string): int {
        const name = app.name.toLowerCase();
        let s = 0;
        if (name.startsWith(q))
            s = 100;
        else if (name.split(/[\s\-_.]+/).some(w => w.startsWith(q)))
            s = 80;
        else if (name.includes(q))
            s = 60;
        else if ((app.genericName ?? "").toLowerCase().includes(q) || String(app.keywords ?? "").toLowerCase().includes(q))
            s = 40;
        else {
            // loose subsequence match: "ffx" -> firefox
            let i = 0;
            for (const c of name)
                if (c === q[i])
                    i++;
            s = i === q.length ? 20 : 0;
        }
        return s ? s + Math.min(30, (usage.counts[app.id] ?? 0) * 3) : 0;
    }

    function search(query: string): var {
        const q = query.trim().toLowerCase();
        if (!q)
            return [...all].sort((a, b) => ((usage.counts[b.id] ?? 0) - (usage.counts[a.id] ?? 0)) || a.name.localeCompare(b.name, undefined, { sensitivity: "base" })).slice(0, 40);
        return all.map(a => ({ a, s: score(a, q) })).filter(x => x.s > 0).sort((x, y) => y.s - x.s).slice(0, 40).map(x => x.a);
    }

    // Reads `all`, so bindings re-run once the desktop entries have loaded.
    function find(id: string): var {
        const key = id.toLowerCase().replace(/\.desktop$/, "");
        return all.find(a => a.id.toLowerCase() === key) ?? all.find(a => (a.startupClass ?? "").toLowerCase() === key) ?? (all.length ? DesktopEntries.heuristicLookup(id) : null);
    }

    function launch(app: var): void {
        if (app.runInTerminal)
            Quickshell.execDetached([Settings.s.terminal, "-e", ...app.command]);
        else
            app.execute();
        const counts = Object.assign({}, usage.counts);
        counts[app.id] = (counts[app.id] ?? 0) + 1;
        usage.counts = counts;
    }

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/cuteshell/app-usage.json`
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: usage

            property var counts: ({})
        }
    }
}
