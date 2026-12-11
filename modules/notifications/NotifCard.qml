import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// One notification as a little letter. Used for popups and the control-centre list.
Surface {
    puffy: true
    id: root

    required property var notification
    property bool popup: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property string iconSource: {
        const n = notification;
        if (!n)
            return "";
        if (n.image)
            return n.image;
        if (n.appIcon)
            return n.appIcon.startsWith("/") || n.appIcon.includes("://") ? n.appIcon : Quickshell.iconPath(n.appIcon, true);
        return "";
    }

    signal dismissed

    implicitHeight: content.implicitHeight + Tokens.space.l * 2
    radius: Tokens.radius.l
    shadow: popup
    color: critical ? "#fff3f6" : Tokens.color.surfaceRaised
    borderColor: critical ? Tokens.color.strawberry : Tokens.color.line
    pattern: popup ? "gingham" : ""
    patternOpacity: 0.1

    MouseArea {
        id: hover

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.MiddleButton
        onClicked: root.dismissed()
    }

    RowLayout {
        id: content

        anchors.fill: parent
        anchors.margins: Tokens.space.l
        spacing: Tokens.space.m

        // app icon on a round stamp, or the envelope when the app gave none
        Rectangle {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: 20
            color: Tokens.color.blush
            border.width: Tokens.border.width
            border.color: Tokens.color.line

            IconImage {
                anchors.centerIn: parent
                visible: root.iconSource !== ""
                implicitSize: 26
                source: root.iconSource
            }

            Sticker {
                anchors.centerIn: parent
                visible: root.iconSource === ""
                name: "envelope.gif"
                size: 28
                playing: root.popup
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Tokens.space.xxs

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.s

                Tag {
                    text: root.notification?.appName || "note"
                    color: root.critical ? Tokens.color.strawberry : Tokens.color.candy
                    textColor: root.critical ? Tokens.color.onAccent : Tokens.color.text
                }

                Label {
                    Layout.fillWidth: true
                    text: root.notification ? Notifs.ago(root.notification) : ""
                    color: Tokens.color.textFaint
                    font.pixelSize: Tokens.font.caption
                }

                IconButton {
                    icon: "close"
                    size: 22
                    sparkle: false
                    opacity: hover.containsMouse || hovered ? 1 : 0.4
                    onClicked: root.dismissed()
                }
            }

            Label {
                Layout.fillWidth: true
                text: root.notification?.summary ?? ""
                font.pixelSize: Tokens.font.body + 1
                font.weight: Font.ExtraBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            Label {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                color: Tokens.color.textSoft
                font.weight: Font.Medium
                wrapMode: Text.Wrap
                maximumLineCount: root.popup ? 3 : 4
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: Tokens.space.xs
                visible: (root.notification?.actions.length ?? 0) > 0
                spacing: Tokens.space.s

                Repeater {
                    model: root.notification?.actions ?? []

                    CuteButton {
                        required property var modelData

                        text: modelData.text
                        implicitHeight: 28
                        onClicked: {
                            modelData.invoke();
                            root.dismissed();
                        }
                    }
                }
            }
        }
    }
}
