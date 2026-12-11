import QtQuick
import qs.config
import qs.components

Popout {
    name: "media"
    anchors.top: true
    anchors.left: true
    margins.top: Tokens.frame.top - pad + Tokens.space.s
    margins.left: 150 - pad
    originX: 0.2

    MediaCard {
        width: 340
        height: Math.max(implicitHeight, 150)

        overlay: Sticker {
            anchors.right: parent.right
            anchors.rightMargin: -12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -14
            name: "jelly"
            size: 44
            tilt: 10
        }
    }
}
