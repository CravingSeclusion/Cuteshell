import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

Variants {
    model: Quickshell.screens

    PanelWindow {
        required property ShellScreen modelData

        screen: modelData
        color: Tokens.color.skyTop
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "cuteshell-background"
        WlrLayershell.layer: WlrLayer.Background

        Desk {
            anchors.fill: parent
        }
    }
}
