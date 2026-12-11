pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Recolours the apps (terminals, Firefox, Discord, Spotify, GTK/Qt…) from the wallpaper via scripts/theme.py.
Singleton {
    id: root

    property bool busy: runner.running
    property string lastError: ""

    function refresh(): void {
        debounce.restart();
    }

    Connections {
        target: Settings.s
        function onWallpaperChanged() {
            root.refresh();
        }
    }

    Timer {
        id: debounce

        interval: 600
        onTriggered: {
            if (runner.running) {
                restart();
                return;
            }
            runner.command = ["python3", Quickshell.shellPath("scripts/theme.py"), Settings.s.wallpaper];
            runner.running = true;
        }
    }

    Process {
        id: runner

        stderr: StdioCollector {
            onStreamFinished: {
                root.lastError = text.trim();
                if (root.lastError)
                    console.warn("theme:", root.lastError);
            }
        }
    }
}
