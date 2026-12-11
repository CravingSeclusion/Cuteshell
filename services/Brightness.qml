pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Backlight through brightnessctl. Desktops without one simply report available = false.
// shortcut: no DDC/CI monitor support, add a ddcutil path if an external screen needs it.
Singleton {
    id: root

    property bool available: false
    property real value: 0
    property int max: 1

    function set(v: real): void {
        if (!available)
            return;
        value = Math.max(0.01, Math.min(1, v));
        setter.command = ["brightnessctl", "-c", "backlight", "set", `${Math.round(value * 100)}%`];
        setter.running = true;
    }

    function nudge(delta: real): void {
        set(value + delta);
    }

    Process {
        running: true
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                // device,class,current,percent,max
                const parts = text.trim().split(",");
                if (parts.length >= 5) {
                    root.max = parseInt(parts[4]) || 1;
                    root.value = parseInt(parts[2]) / root.max;
                    root.available = true;
                }
            }
        }
    }

    Process {
        id: setter
    }
}
