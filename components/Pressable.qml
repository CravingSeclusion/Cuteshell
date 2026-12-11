import QtQuick
import qs.config

// Hover/press behaviour shared by every button: a squish on press and a bounce back.
MouseArea {
    id: root

    property real pressScale: 0.92
    property real hoverScale: 1.04
    property Item target: parent

    anchors.fill: parent
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor

    Binding {
        target: root.target
        property: "scale"
        value: root.pressed ? root.pressScale : root.containsMouse ? root.hoverScale : 1
    }
}
