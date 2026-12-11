import QtQuick
import QtQuick.Layouts
import qs.config

// Sticker + serif line + small hint, for lists with nothing in them.
ColumnLayout {
    id: root

    property string sticker: "bunny-nap.gif"
    property string title
    property string hint

    spacing: Tokens.space.xs

    Sticker {
        Layout.alignment: Qt.AlignHCenter
        name: root.sticker
        size: 72
        wobble: true
    }

    Display {
        Layout.alignment: Qt.AlignHCenter
        text: root.title
        size: Tokens.font.title
    }

    Label {
        Layout.alignment: Qt.AlignHCenter
        visible: root.hint !== ""
        text: root.hint
        color: Tokens.color.textSoft
        font.pixelSize: Tokens.font.label
    }
}
