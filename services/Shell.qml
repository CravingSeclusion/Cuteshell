pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Which panel is open. Only one at a time, like a sticker book page.
Singleton {
    id: root

    property string panel: ""
    // windows that count as "inside" for focus grabs (the bars), so their buttons can toggle panels
    property list<QtObject> grabWindows: []
    property bool locked: false
    property bool lockPreview: false
    property bool stayAwake: false

    // true while a screenshot is being taken: open panels stay open (and in the shot), and the
    // area picker's clicks don't count as "clicked outside"
    readonly property bool shooting: shot.running // the picker or grim is running: panels let go of the keyboard
    readonly property bool capturing: shot.running || settle.running // ...and the focus grab waits a moment longer

    // Region (or whole screen) shot to ~/Pictures/Screenshots and the clipboard.
    function screenshot(full: bool): void {
        if (shot.running)
            return;
        const dir = `${Quickshell.env("HOME")}/Pictures/Screenshots`;
        const geometry = full ? "" : '-g "$(slurp -d < /dev/null)" '; // slurp reads areas from stdin unless it is empty
        shot.command = ["sh", "-c", `mkdir -p "${dir}"; f="${dir}/$(date +%Y-%m-%d_%H-%M-%S).png"; grim ${geometry}"$f" && wl-copy < "$f" && notify-send -a cuteshell -i "$f" "snapshot saved ♡" "copied to your clipboard"`];
        shot.running = true;
    }

    // Fullscreen recording with desktop sound via the Caelestia CLI (saves to ~/Videos/Recordings).
    // Calling it again stops it. `recording` is polled only while the control centre is open.
    property bool recording: false

    function record(): void {
        close("control"); // keep the panel out of the video
        Quickshell.execDetached(["caelestia", "record", "-s"]);
        recordCheck.restart();
    }

    Process {
        id: recordProbe

        command: ["pidof", "gpu-screen-recorder"]
        onExited: code => root.recording = code === 0
    }

    // shortcut: polls pidof; a recording started by keybind shows up on the next poll, not instantly
    Timer {
        id: recordCheck

        interval: 1200
        running: root.panel === "control"
        repeat: root.panel === "control"
        triggeredOnStart: true
        onTriggered: recordProbe.running = true
    }

    Process {
        id: shot

        onExited: settle.restart()
    }

    // the keyboard comes back first; the focus grab only once Hyprland has handed focus back to the panel
    Timer {
        id: settle

        interval: 700
    }

    function toggle(name: string): void {
        panel = panel === name ? "" : name;
    }

    function open(name: string): void {
        panel = name;
    }

    function close(name: string): void {
        if (!name || panel === name)
            panel = "";
    }

    function registerGrabWindow(win: QtObject): void {
        if (!grabWindows.includes(win))
            grabWindows = [...grabWindows, win];
    }
}
