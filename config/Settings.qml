pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// User settings, stored in ~/.config/cuteshell/settings.json and reloaded live.
Singleton {
    id: root

    readonly property string dir: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/cuteshell`
    readonly property alias s: adapter

    // Shortcut prefix for Hyprland's `global` dispatcher. Read once at startup.
    readonly property string appid: Quickshell.env("CUTESHELL_APPID") || adapter.shortcutAppid

    function asset(path: string): string {
        return Quickshell.shellPath(`assets/${path}`);
    }

    FileView {
        path: `${root.dir}/settings.json`
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: err => {
            if (err === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property string shortcutAppid: "caelestia"
            property string userName: ""
            property string avatar: ""
            // empty = the built-in gingham desktop; any image or video path otherwise
            property string wallpaper: ""
            property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/Wallpapers"
            property bool desktopPolaroid: true

            property bool clock24h: true
            property bool showDock: true
            property list<string> pinnedApps: ["firefox", "kitty", "thunar", "spotify", "discord", "code-oss"]

            property bool doNotDisturb: false
            property int notifTimeout: 6000

            property int lockAfterMinutes: 10
            property list<string> logoutCommand: ["loginctl", "terminate-user", Quickshell.env("USER")]
            property list<string> suspendCommand: ["systemctl", "suspend"]
            property list<string> rebootCommand: ["systemctl", "reboot"]
            property list<string> poweroffCommand: ["systemctl", "poweroff"]
            property string terminal: "kitty"

        }
    }
}
