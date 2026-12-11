import QtQuick
import QtQuick.Layouts
import qs.config

// Stitched groove with a candy fill and a little face for a knob. Value is 0..1.
Item {
    id: root

    property real value: 0
    property string icon
    property bool muted: false
    readonly property bool dragging: drag.pressed

    signal moved(real value)
    signal iconClicked

    implicitHeight: 36

    RowLayout {
        anchors.fill: parent
        spacing: Tokens.space.s

        IconButton {
            visible: root.icon !== ""
            icon: root.icon
            active: !root.muted
            sparkle: false
            onClicked: root.iconClicked()
        }

        Item {
            id: track

            Layout.fillWidth: true
            Layout.fillHeight: true

            readonly property real knobSize: 24
            readonly property real usable: width - knobSize
            property real shown: root.value

            Behavior on shown {
                enabled: !drag.pressed
                SoftAnim { duration: Tokens.anim.fast }
            }

            Surface {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                height: 16
                radius: Tokens.radius.full
                color: Tokens.color.surfaceSunken
                shadow: false
                stitchInset: 3

                Rectangle {
                    x: 2
                    anchors.verticalCenter: parent.verticalCenter
                    height: parent.height - 4
                    width: Math.max(height, track.knobSize / 2 + track.shown * track.usable)
                    radius: height / 2
                    opacity: root.muted ? 0.45 : 1
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Tokens.color.candy }
                        GradientStop { position: 1; color: Tokens.color.pink }
                    }
                }
            }

            Rectangle {
                id: knob

                x: track.shown * track.usable
                anchors.verticalCenter: parent.verticalCenter
                width: track.knobSize
                height: track.knobSize
                radius: width / 2
                color: Tokens.color.surfaceRaised
                border.width: 2
                border.color: Tokens.color.pink
                scale: drag.pressed ? 1.18 : drag.containsMouse ? 1.08 : 1

                Behavior on scale {
                    Anim { duration: Tokens.anim.fast + 80 }
                }

                Face {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 1
                    unit: 2.2
                    mood: drag.pressed ? "happy" : root.muted ? "sleepy" : "calm"
                }
            }

            MouseArea {
                id: drag

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                preventStealing: true

                function update(mx: real): void {
                    const v = Math.max(0, Math.min(1, (mx - track.knobSize / 2) / track.usable));
                    track.shown = v;
                    root.moved(v);
                }

                onPressed: m => update(m.x)
                onPositionChanged: m => {
                    if (pressed)
                        update(m.x);
                }
                onWheel: w => root.moved(Math.max(0, Math.min(1, root.value + (w.angleDelta.y > 0 ? 0.05 : -0.05))))
            }

            // keep the knob following external changes when not dragging
            Connections {
                target: root
                function onValueChanged() {
                    if (!drag.pressed)
                        track.shown = root.value;
                }
            }
        }
    }
}
