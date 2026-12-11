import Quickshell
import Quickshell.Wayland

// An empty strip that only reserves part of the cloud frame, so windows tile inside the sky.
PanelWindow {
    color: "transparent"
    implicitWidth: 1
    implicitHeight: 1
    exclusionMode: ExclusionMode.Normal
    mask: Region {}

    WlrLayershell.namespace: "cuteshell-frame-zone"
    WlrLayershell.layer: WlrLayer.Bottom
}
