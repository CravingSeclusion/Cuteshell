import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import qs.config
import qs.components
import qs.services

// Wallpapers from the configured folder plus the built-in gingham desk.
GridView {
    id: root

    property string filter

    function apply(): void {
        if (currentItem)
            currentItem.choose();
    }

    implicitHeight: Math.min(2, Math.ceil(count / 3)) * cellHeight
    cellWidth: width / 3
    cellHeight: 120
    clip: true
    currentIndex: 0
    model: folder
    header: builtIn

    FolderListModel {
        id: folder

        folder: `file://${Settings.s.wallpaperDir}`
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.mp4", "*.webm", "*.mkv"].map(f => root.filter ? `*${root.filter}${f}` : f)
        showDirs: false
        caseSensitive: false
    }

    Component {
        id: builtIn

        RowLayout {
            width: root.width
            height: 120

            Repeater {
                model: [{ path: "", label: "gingham desk" }, { path: Settings.asset("wallpapers/background.jpg").toString().replace("file://", ""), label: "cutecore" }]

                Thumb {
                    required property var modelData

                    Layout.preferredWidth: root.cellWidth
                    Layout.fillHeight: true
                    path: modelData.path
                    label: modelData.label
                }
            }

            Item { Layout.fillWidth: true }
        }
    }

    delegate: Thumb {
        required property string filePath
        required property string fileBaseName

        width: root.cellWidth
        height: root.cellHeight
        path: filePath
        label: fileBaseName.replace(/\.\d+x\d+$/, "").replace(/[-_]/g, " ")
    }

    component Thumb: Item {
        id: thumb

        property string path
        property string label
        readonly property bool video: /\.(mp4|webm|mkv)$/i.test(path)
        readonly property bool selected: Settings.s.wallpaper === path

        function choose(): void {
            Settings.s.wallpaper = path;
        }

        Surface {
            anchors.fill: parent
            anchors.margins: Tokens.space.xs
            radius: Tokens.radius.m
            shadow: mouse.containsMouse
            stitched: thumb.selected
            color: thumb.selected ? Tokens.color.candy : Tokens.color.surfaceRaised
            pattern: thumb.path === "" ? "gingham" : ""
            patternOpacity: 0.4

            Behavior on scale {
                Anim {}
            }

            Image {
                anchors.fill: parent
                anchors.margins: 4
                visible: !thumb.video && thumb.path !== ""
                source: visible ? `file://${thumb.path}` : ""
                sourceSize.width: 240
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: thumb.video
                name: "movie"
                size: 30
                color: Tokens.color.textSoft
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 6
                height: 20
                radius: 10
                color: Qt.rgba(1, 1, 1, 0.85)

                Label {
                    anchors.fill: parent
                    anchors.leftMargin: Tokens.space.s
                    anchors.rightMargin: Tokens.space.s
                    horizontalAlignment: Text.AlignHCenter
                    text: thumb.label
                    font.pixelSize: Tokens.font.caption
                }
            }

            Pressable {
                id: mouse

                onClicked: thumb.choose()
            }
        }
    }
}
