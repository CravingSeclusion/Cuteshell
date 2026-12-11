import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.config
import qs.components

Row {
    id: root

    required property var barWindow

    spacing: Tokens.space.xs

    Repeater {
        model: SystemTray.items

        Item {
            id: item

            required property SystemTrayItem modelData

            width: Tokens.size.button - 4
            height: Tokens.size.button - 4

            Behavior on scale {
                Anim { duration: Tokens.anim.fast + 60 }
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: Tokens.size.icon
                source: {
                    // some apps ship "name?path=dir" icons
                    const icon = item.modelData.icon;
                    if (icon.includes("?path=")) {
                        const [name, path] = icon.split("?path=");
                        return `file://${path}/${name.slice(name.lastIndexOf("/") + 1)}`;
                    }
                    return icon;
                }
            }

            Pressable {
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: m => {
                    if (m.button === Qt.LeftButton && !item.modelData.onlyMenu)
                        item.modelData.activate();
                    else if (m.button === Qt.MiddleButton)
                        item.modelData.secondaryActivate();
                    else if (item.modelData.hasMenu)
                        menu.open();
                }
            }

            QsMenuAnchor {
                id: menu

                menu: item.modelData.menu
                anchor.item: item
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
                anchor.margins.top: Tokens.space.m
            }
        }
    }
}
