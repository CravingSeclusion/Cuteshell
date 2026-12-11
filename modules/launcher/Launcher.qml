import QtQuick
import Quickshell
import QtQuick.Layouts
import qs.config
import qs.components
import qs.services

// Search apps; "=" turns it into a calculator, "@" into the wallpaper picker.
Popout {
    id: root

    readonly property string query: search.text
    readonly property string mode: query.startsWith("=") ? "calc" : query.startsWith("@") ? "wallpaper" : "apps"

    name: "launcher"
    keyboard: true
    originY: 0.3
    // fixed to the tallest the launcher gets, so the layer surface isn't resized every frame
    // while the cloud animates its height; the mask follows the cloud instead
    implicitHeight: pad * 2 + Tokens.space.l * 2 + 44 + tags.implicitHeight + Tokens.space.m * 2 + list.maxHeight
    mask: Region {
        x: root.pad
        y: root.pad
        width: root.open ? cloud.width : 0
        height: root.open ? cloud.height : 0
    }
    onOpened: {
        search.text = "";
        search.focusInput();
    }

    Surface {
        id: cloud

        puffy: true
        width: 580
        height: col.implicitHeight + Tokens.space.l * 2
        radius: Tokens.radius.xl
        pattern: "gingham"
        patternOpacity: 0.1

        Behavior on height {
            Anim { duration: Tokens.anim.normal }
        }

        ColumnLayout {
            id: col

            anchors.fill: parent
            anchors.margins: Tokens.space.l
            spacing: Tokens.space.m

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.space.m

                Sticker {
                    name: root.mode === "calc" ? "swirl-cake" : root.mode === "wallpaper" ? "sakura-branch" : "macaron"
                    size: 36
                    tilt: -8
                }

                TextBox {
                    id: search

                    Layout.fillWidth: true
                    implicitHeight: 44
                    icon: "search"
                    placeholder: "what are we opening today? ♡"

                    input.Keys.onDownPressed: list.move(1)
                    input.Keys.onUpPressed: list.move(-1)
                    input.Keys.onTabPressed: list.move(1)
                    input.Keys.onEscapePressed: Shell.close("launcher")
                    onAccepted: root.mode === "calc" ? calc.copy() : root.mode === "wallpaper" ? walls.apply() : list.launchCurrent()
                }
            }

            RowLayout {
                id: tags

                visible: root.query === ""
                spacing: Tokens.space.s

                Tag { text: "= calculator"; color: Tokens.color.butter }
                Tag { text: "@ wallpapers"; color: Tokens.color.sky }
                Tag { text: "↵ open"; color: Tokens.color.mint }
            }

            AppList {
                id: list

                Layout.fillWidth: true
                visible: root.mode === "apps"
                query: root.mode === "apps" ? root.query : ""
            }

            Calculator {
                id: calc

                Layout.fillWidth: true
                visible: root.mode === "calc"
                expression: root.mode === "calc" ? root.query.slice(1) : ""
            }

            WallpaperGrid {
                id: walls

                Layout.fillWidth: true
                visible: root.mode === "wallpaper"
                filter: root.mode === "wallpaper" ? root.query.slice(1) : ""
            }
        }

        overlay: [
            Sticker {
                anchors.right: parent.right
                anchors.rightMargin: -14
                y: -18
                name: "melody-sparkle.gif"
                size: 64
                playing: root.open
            },
            Sticker {
                x: -18
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -14
                name: "paws"
                size: 40
                tilt: -20
            }
        ]
    }
}
