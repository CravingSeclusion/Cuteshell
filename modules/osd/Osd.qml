import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// Volume / brightness bubble that floats up from the bottom when either changes.
PanelWindow {
    id: root

    property string kind: "volume"
    property bool shown: false
    readonly property real value: kind === "volume" ? Audio.volume : Brightness.value
    property bool ready: false

    function show(k: string): void {
        if (!ready)
            return;
        kind = k;
        shown = true;
        hideTimer.restart();
    }

    color: "transparent"
    visible: shown || card.opacity > 0
    anchors.bottom: true
    margins.bottom: 90
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 300
    implicitHeight: 110

    WlrLayershell.namespace: "cuteshell-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}

    // don't pop up for the initial values at startup
    Timer {
        running: true
        interval: 1500
        onTriggered: root.ready = true
    }

    Timer {
        id: hideTimer

        interval: 1600
        onTriggered: root.shown = false
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            root.show("volume");
        }
        function onMutedChanged() {
            root.show("volume");
        }
    }

    Connections {
        target: Brightness
        function onValueChanged() {
            root.show("brightness");
        }
    }

    Surface {
        puffy: true
        id: card

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.shown ? 30 : 60
        width: 260
        height: 60
        radius: Tokens.radius.full
        opacity: root.shown ? 1 : 0
        scale: root.shown ? 1 : 0.85
        pattern: "gingham"
        patternOpacity: 0.14

        Behavior on y {
            Anim { duration: Tokens.anim.slow }
        }
        Behavior on opacity {
            SoftAnim {}
        }
        Behavior on scale {
            Anim {}
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 54
            anchors.rightMargin: Tokens.space.l
            spacing: Tokens.space.m

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 12
                radius: 6
                color: Tokens.color.blush
                border.width: 1
                border.color: Tokens.color.line

                Rectangle {
                    width: Math.max(height, parent.width * root.value)
                    height: parent.height
                    radius: height / 2
                    opacity: root.kind === "volume" && Audio.muted ? 0.4 : 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Tokens.color.candy }
                        GradientStop { position: 1; color: Tokens.color.pink }
                    }

                    Behavior on width {
                        Anim { duration: Tokens.anim.fast + 60 }
                    }
                }
            }

            Label {
                Layout.preferredWidth: 30
                horizontalAlignment: Text.AlignRight
                text: root.kind === "volume" && Audio.muted ? "shh" : Math.round(root.value * 100)
                font.weight: Font.Black
            }
        }

        overlay: Sticker {
            x: -6
            anchors.verticalCenter: parent.verticalCenter
            name: root.kind === "volume" ? "heart-jar.gif" : "cloud-stars"
            size: 56
            tilt: -6
            playing: root.shown
        }
    }
}
