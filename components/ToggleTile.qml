import QtQuick
import QtQuick.Layouts
import qs.config

// Control-centre tile: tap toggles, the chevron (when `hasDetails`) opens a sub page.
Surface {
    id: root

    property string icon
    property string title
    property string subtitle
    property bool active: false
    property bool hasDetails: false

    signal toggled
    signal detailsRequested

    implicitHeight: Tokens.size.tile
    radius: Tokens.radius.l
    shadow: false
    color: active ? Tokens.color.candy : mouse.containsMouse ? Tokens.color.petal : Tokens.color.surfaceRaised
    borderColor: active ? Qt.darker(Tokens.color.candy, 1.08) : Tokens.color.line
    pattern: active ? "gingham" : ""
    patternOpacity: 0.28

    Behavior on scale {
        Anim { duration: Tokens.anim.fast + 80 }
    }

    Pressable {
        id: mouse

        target: root
        hoverScale: 1.02
        onClicked: root.toggled()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.space.m
        anchors.rightMargin: Tokens.space.s
        spacing: Tokens.space.s + 2

        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            radius: 18
            color: root.active ? Tokens.color.surfaceRaised : Tokens.color.blush
            border.width: Tokens.border.width
            border.color: root.active ? Tokens.color.pink : Tokens.color.line

            Icon {
                anchors.centerIn: parent
                name: root.icon
                filled: root.active
                color: root.active ? Tokens.color.strawberry : Tokens.color.textSoft
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Label {
                Layout.fillWidth: true
                text: root.title
                font.weight: Font.ExtraBold
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.subtitle
                color: Tokens.color.textSoft
                font.pixelSize: Tokens.font.caption
                font.weight: Font.DemiBold
            }
        }

        IconButton {
            visible: root.hasDetails
            icon: "chevron_right"
            size: 26
            sparkle: false
            onClicked: root.detailsRequested()
        }
    }

    overlay: Sparkles {
        active: root.active && mouse.containsMouse
    }
}
