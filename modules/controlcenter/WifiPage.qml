import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.config
import qs.components
import qs.services

ColumnLayout {
    id: root

    property var asking: null // network waiting for a password

    signal back

    spacing: Tokens.space.s
    onVisibleChanged: Net.setScanning(visible)

    RowLayout {
        Layout.fillWidth: true

        IconButton {
            icon: "arrow_back"
            onClicked: root.back()
        }

        Display {
            Layout.fillWidth: true
            text: "wi-fi"
            size: Tokens.font.title + 2
        }

        Toggle {
            checked: Net.wifiEnabled
            onToggled: Net.setWifi(!Net.wifiEnabled)
        }
    }

    Label {
        Layout.fillWidth: true
        visible: Net.error !== ""
        text: Net.error
        color: Tokens.color.strawberry
        font.pixelSize: Tokens.font.caption
        wrapMode: Text.Wrap
    }

    ListView {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 340)
        visible: Net.wifiEnabled && count > 0
        clip: true
        spacing: Tokens.space.xs
        model: Net.networks

        delegate: Surface {
            id: row

            required property var modelData
            readonly property bool secured: modelData.security !== WifiSecurityType.None && !modelData.known

            width: ListView.view.width
            height: col.implicitHeight + Tokens.space.m * 2
            radius: Tokens.radius.m
            shadow: false
            stitched: modelData.connected
            color: modelData.connected ? Tokens.color.candy : hover.containsMouse ? Tokens.color.petal : Tokens.color.surfaceRaised

            MouseArea {
                id: hover

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (row.modelData.connected)
                        row.modelData.disconnect();
                    else if (row.secured)
                        root.asking = root.asking === row.modelData ? null : row.modelData;
                    else
                        Net.connectTo(row.modelData, "");
                }
            }

            ColumnLayout {
                id: col

                anchors.fill: parent
                anchors.margins: Tokens.space.m
                spacing: Tokens.space.s

                RowLayout {
                    spacing: Tokens.space.s

                    Icon {
                        name: row.modelData.signalStrength > 0.66 ? "wifi" : row.modelData.signalStrength > 0.33 ? "wifi_2_bar" : "wifi_1_bar"
                        filled: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: row.modelData.name
                    }

                    Icon {
                        visible: row.modelData.security !== WifiSecurityType.None
                        name: "lock"
                        size: 14
                        color: Tokens.color.textFaint
                    }

                    Label {
                        visible: row.modelData.connected || row.modelData.stateChanging
                        text: row.modelData.stateChanging ? "…" : "connected ♡"
                        color: Tokens.color.strawberry
                        font.pixelSize: Tokens.font.caption
                    }
                }

                RowLayout {
                    visible: root.asking === row.modelData
                    spacing: Tokens.space.s

                    TextBox {
                        id: pass

                        Layout.fillWidth: true
                        placeholder: "password"
                        secret: true
                        onAccepted: go.clicked()
                    }

                    CuteButton {
                        id: go

                        primary: true
                        icon: "favorite"
                        onClicked: {
                            Net.connectTo(row.modelData, pass.text);
                            root.asking = null;
                        }
                    }
                }
            }
        }
    }

    EmptyState {
        Layout.alignment: Qt.AlignHCenter
        Layout.topMargin: Tokens.space.l
        visible: !Net.wifiEnabled || Net.networks.length === 0
        sticker: "cloud-stars"
        title: Net.wifiEnabled ? "looking for networks…" : "wi-fi is sleeping"
        hint: Net.wiredUp ? "you're on a cable anyway ♡" : ""
    }
}
