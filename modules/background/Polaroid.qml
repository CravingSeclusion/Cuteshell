import QtQuick
import qs.config
import qs.components
import qs.services

// background.jpg framed in a little cloud, with a bow on top.
Item {
    id: root

    width: 380
    height: 290
    rotation: 3

    Surface {
        anchors.fill: parent
        puffy: true
        radius: Tokens.radius.xl

        Image {
            x: 16
            y: 16
            width: parent.width - 32
            height: parent.height - 66
            source: Settings.asset("wallpapers/background.jpg")
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            layer.enabled: true
        }

        Display {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            text: `${Time.weekday} ♡`
            size: 20
            color: Tokens.color.rose
        }
    }

    Bow {
        anchors.horizontalCenter: parent.horizontalCenter
        y: -22
        size: 72
        rotation: -6
    }

    Star {
        x: parent.width - 30
        y: parent.height - 48
        size: 44
        rotation: 14
    }

    Heart {
        x: -18
        y: parent.height - 56
        size: 34
        rotation: -14
    }
}
