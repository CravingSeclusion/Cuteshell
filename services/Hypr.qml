pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Hyprland dispatches in both config dialects (Lua since 0.55, classic before).
Singleton {
    readonly property bool lua: Hyprland.usingLua
    readonly property int activeWs: Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1
    readonly property string activeTitle: Hyprland.activeToplevel?.title ?? ""

    // the active window is only known after the first event otherwise
    Component.onCompleted: Hyprland.refreshToplevels()

    function focusWorkspace(id: var): void {
        Hyprland.dispatch(lua ? `hl.dsp.focus({ workspace = "${id}" })` : `workspace ${id}`);
    }

    function cycleWorkspace(forward: bool): void {
        focusWorkspace(`r${forward ? "+" : "-"}1`);
    }

    function focusWindow(address: string): void {
        Hyprland.dispatch(lua ? `hl.dsp.focus({ window = "address:0x${address}" })` : `focuswindow address:0x${address}`);
    }

    function exit(): void {
        Hyprland.dispatch(lua ? "hl.dsp.exit()" : "exit");
    }

    function occupied(id: int): bool {
        return Hyprland.workspaces.values.some(w => w.id === id && w.toplevels.values.length > 0);
    }
}
