import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.config
import qs.services

// Hyprland global shortcuts (bind with `global, <appid>:<name>`) and `qs ipc` targets.
// Names follow Caelestia's so existing keybinds keep working; the prefix is Settings.appid.
Scope {
    id: root

    property bool launcherInterrupted: false

    component Shortcut: GlobalShortcut {
        appid: Settings.appid
    }

    // Launcher opens on SUPER release unless another key was pressed while it was held.
    Shortcut {
        name: "launcher"
        description: "Toggle the launcher"
        onPressed: root.launcherInterrupted = false
        onReleased: {
            if (!root.launcherInterrupted)
                Shell.toggle("launcher");
            root.launcherInterrupted = false;
        }
    }

    Shortcut {
        name: "launcherInterrupt"
        description: "Cancel the launcher keybind"
        onPressed: root.launcherInterrupted = true
    }

    Shortcut {
        name: "session"
        description: "Toggle the session menu"
        onPressed: Shell.toggle("session")
    }

    Shortcut {
        name: "sidebar"
        description: "Toggle the control centre"
        onPressed: Shell.toggle("control")
    }

    Shortcut {
        name: "dashboard"
        description: "Toggle the control centre"
        onPressed: Shell.toggle("control")
    }

    Shortcut {
        name: "utilities"
        description: "Toggle the control centre"
        onPressed: Shell.toggle("control")
    }

    Shortcut {
        name: "showall"
        description: "Toggle the control centre"
        onPressed: Shell.toggle("control")
    }


    Shortcut {
        name: "lock"
        description: "Lock the session"
        onPressed: Shell.locked = true
    }

    Shortcut {
        name: "clearNotifs"
        description: "Clear all notifications"
        onPressed: Notifs.clearAll()
    }

    Shortcut {
        name: "toggleDnd"
        description: "Toggle do not disturb"
        onPressed: Notifs.setDnd(!Notifs.dnd)
    }

    Shortcut {
        name: "brightnessUp"
        description: "Brightness up"
        onPressed: Brightness.nudge(0.05)
    }

    Shortcut {
        name: "brightnessDown"
        description: "Brightness down"
        onPressed: Brightness.nudge(-0.05)
    }

    Shortcut {
        name: "mediaToggle"
        description: "Play / pause"
        onPressed: Media.toggle()
    }

    Shortcut {
        name: "mediaNext"
        description: "Next track"
        onPressed: Media.next()
    }

    Shortcut {
        name: "mediaPrev"
        description: "Previous track"
        onPressed: Media.previous()
    }

    Shortcut {
        name: "mediaStop"
        description: "Stop playback"
        onPressed: Media.stop()
    }

    Shortcut {
        name: "screenshot"
        description: "Screenshot an area"
        onPressed: Shell.screenshot(false)
    }

    Shortcut {
        name: "screenshotFreeze"
        description: "Screenshot an area"
        onPressed: Shell.screenshot(false)
    }

    Shortcut {
        name: "screenshotClip"
        description: "Screenshot the whole screen"
        onPressed: Shell.screenshot(true)
    }

    Shortcut {
        name: "screenshotFreezeClip"
        description: "Screenshot the whole screen"
        onPressed: Shell.screenshot(true)
    }

    IpcHandler {
        target: "shell"

        // launcher, control, calendar, media, session
        function toggle(panel: string): void {
            Shell.toggle(panel);
        }

        function open(panel: string): void {
            Shell.open(panel);
        }

        function close(): void {
            Shell.close("");
        }

        function lock(): void {
            Shell.locked = true;
        }

        function lockPreview(): void {
            Shell.lockPreview = !Shell.lockPreview;
        }

        function screenshot(): void {
            Shell.screenshot(false);
        }
    }

    IpcHandler {
        target: "notifs"

        function clear(): void {
            Notifs.clearAll();
        }

        function dnd(): void {
            Notifs.setDnd(!Notifs.dnd);
        }
    }

    IpcHandler {
        target: "wallpaper"

        // empty path = built-in gingham desk
        function set(path: string): void {
            Settings.s.wallpaper = path;
        }

        function get(): string {
            return Settings.s.wallpaper;
        }
    }

}
