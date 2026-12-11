import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

ListView {
    id: root

    property string query

    function move(step: int): void {
        currentIndex = Math.max(0, Math.min(count - 1, currentIndex + step));
    }

    function launchCurrent(): void {
        if (currentItem) {
            Apps.launch(currentItem.modelData);
            Shell.close("launcher");
        }
    }

    readonly property real maxHeight: 7 * 52 + 6 * spacing

    implicitHeight: Math.min(count, 7) * 52 + Math.max(0, Math.min(count, 7) - 1) * spacing
    clip: true
    spacing: Tokens.space.xxs
    // ScriptModel diffs the results, so rows that stay are kept and moved instead of rebuilt per keystroke
    model: ScriptModel {
        values: Apps.search(root.query)
    }
    cacheBuffer: 7 * 52

    add: Transition {
        SoftAnim { property: "opacity"; from: 0; to: 1; duration: Tokens.anim.fast }
        SoftAnim { property: "scale"; from: 0.92; to: 1; duration: Tokens.anim.fast }
    }
    remove: Transition {
        SoftAnim { property: "opacity"; to: 0; duration: Tokens.anim.fast }
    }
    displaced: Transition {
        SoftAnim { property: "y"; duration: Tokens.anim.fast }
        SoftAnim { property: "opacity"; to: 1; duration: Tokens.anim.fast }
        SoftAnim { property: "scale"; to: 1; duration: Tokens.anim.fast }
    }
    currentIndex: 0
    onQueryChanged: currentIndex = 0
    highlightMoveDuration: Tokens.anim.fast
    highlightFollowsCurrentItem: true
    boundsBehavior: Flickable.StopAtBounds

    highlight: Surface {
        radius: Tokens.radius.m
        shadow: false
        color: Tokens.color.candy
        borderColor: Tokens.color.pink
        stitchInset: 4
    }

    delegate: Item {
        id: row

        required property var modelData
        required property int index
        readonly property bool current: ListView.isCurrentItem

        width: root.width
        height: 52

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.currentIndex = row.index
            onClicked: root.launchCurrent()
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Tokens.space.m
            anchors.rightMargin: Tokens.space.m
            spacing: Tokens.space.m

            IconImage {
                implicitSize: 30
                source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                scale: row.current ? 1.12 : 1

                Behavior on scale {
                    Anim {}
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    text: row.modelData.name
                    font.weight: Font.ExtraBold
                }

                Label {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: row.modelData.comment || row.modelData.genericName
                    color: Tokens.color.textSoft
                    font.pixelSize: Tokens.font.caption
                }
            }

            Icon {
                name: "favorite"
                filled: true
                size: 14
                color: Tokens.color.strawberry
                opacity: row.current ? 1 : 0
                scale: row.current ? 1 : 0.3

                Behavior on scale {
                    Anim {}
                }
                Behavior on opacity {
                    SoftAnim { duration: Tokens.anim.fast }
                }
            }
        }
    }

    EmptyState {
        anchors.centerIn: parent
        visible: root.count === 0
        sticker: "bunny-sleep"
        title: "no apps by that name"
    }
}
