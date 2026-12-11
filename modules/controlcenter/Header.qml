import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// Avatar in a heart frame, greeting, uptime, and lock / power shortcuts.
RowLayout {
    id: root

    property string uptime: ""

    spacing: Tokens.space.m

    Item {
        implicitWidth: 56
        implicitHeight: 56

        ClippingRectangle {
            anchors.centerIn: parent
            visible: Settings.s.avatar !== ""
            width: 46
            height: 46
            radius: 23
            border.width: 2
            border.color: Tokens.color.pink

            Image {
                anchors.fill: parent
                source: Settings.s.avatar
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 96
                sourceSize.height: 96
            }
        }

        Sticker {
            anchors.fill: parent
            visible: Settings.s.avatar === ""
            name: "bunny-heart-frame"
            size: 56
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        Display {
            Layout.fillWidth: true
            text: `${Time.greeting} ♡`
            size: Tokens.font.title + 4
        }

        Label {
            Layout.fillWidth: true
            text: [Settings.s.userName || Quickshell.env("USER"), root.uptime && `up ${root.uptime}`, Time.weekday].filter(t => t).join("  ·  ")
            color: Tokens.color.textSoft
            font.pixelSize: Tokens.font.caption
        }
    }

    IconButton {
        icon: "lock"
        onClicked: {
            Shell.close("");
            Shell.locked = true;
        }
    }

    IconButton {
        icon: "power_settings_new"
        iconColor: Tokens.color.strawberry
        onClicked: Shell.open("session")
    }

    FileView {
        id: uptimeFile

        path: "/proc/uptime"
        onLoaded: {
            const s = parseInt(text());
            const h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60);
            root.uptime = h ? `${h}h ${m}m` : `${m}m`;
        }
    }

    Timer {
        running: root.visible
        interval: 60000
        repeat: true
        triggeredOnStart: true
        onTriggered: uptimeFile.reload()
    }
}
