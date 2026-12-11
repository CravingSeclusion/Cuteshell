import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.components
import qs.services

// Pinned + running apps. Peeks up when the pointer touches the bottom edge or the workspace is empty.
PanelWindow {
    id: root

    required property ShellScreen modelData
    property bool hovered: false
    readonly property bool shown: hovered || !Hypr.occupied(Hypr.activeWs)
    readonly property var running: ToplevelManager.toplevels.values
    readonly property var items: {
        const pinned = Settings.s.pinnedApps.map(id => Apps.find(id)).filter(a => a);
        const pinnedIds = pinned.map(a => a.id.toLowerCase());
        const extra = [];
        for (const t of running) {
            const app = Apps.find(t.appId);
            if (app && !pinnedIds.includes(app.id.toLowerCase()) && !extra.includes(app))
                extra.push(app);
        }
        return { pinned, extra };
    }

    function windowsOf(app: var): var {
        const keys = [app.id, app.startupClass, app.name].filter(k => k).map(k => k.toLowerCase().replace(/\.desktop$/, ""));
        return running.filter(t => keys.includes(t.appId.toLowerCase()));
    }

    screen: modelData
    visible: Settings.s.showDock
    color: "transparent"
    anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: card.width + 80
    implicitHeight: 110

    WlrLayershell.namespace: "cuteshell-dock"
    WlrLayershell.layer: WlrLayer.Top

    mask: Region {
        item: root.shown ? card : trigger
    }

    Item {
        id: trigger

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: card.width
        height: 3
    }

    Timer {
        id: hideDelay

        interval: 500
        onTriggered: root.hovered = false
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: {
            hideDelay.stop();
            root.hovered = true;
        }
        onExited: hideDelay.restart()
    }

    Surface {
        puffy: true
        id: card

        anchors.horizontalCenter: parent.horizontalCenter
        y: root.shown ? parent.height - height - Tokens.size.gap : parent.height + 10
        width: row.implicitWidth + Tokens.space.m * 2
        height: 64
        radius: Tokens.radius.xl
        pattern: "gingham"
        patternOpacity: 0.12

        Behavior on y {
            Anim { duration: Tokens.anim.slow }
        }

        RowLayout {
            id: row

            anchors.centerIn: parent
            spacing: Tokens.space.xs

            Repeater {
                model: root.items.pinned

                DockIcon {}
            }

            Sticker {
                visible: root.items.extra.length > 0
                Layout.leftMargin: Tokens.space.xs
                Layout.rightMargin: Tokens.space.xs
                name: "heart.gif"
                size: 16
            }

            Repeater {
                model: root.items.extra

                DockIcon {}
            }
        }

        overlay: Sticker {
            anchors.horizontalCenter: parent.horizontalCenter
            y: -20
            name: "bow"
            size: 34
        }
    }

    component DockIcon: Item {
        id: icon

        required property var modelData
        readonly property var app: modelData
        readonly property var windows: root.windowsOf(app)
        readonly property bool active: windows.some(w => w.activated)

        implicitWidth: 50
        implicitHeight: 52

        Behavior on scale {
            Anim { duration: Tokens.anim.fast + 80 }
        }

        Rectangle {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -3
            width: 44
            height: 44
            radius: Tokens.radius.m
            color: icon.active ? Tokens.color.candy : mouse.containsMouse ? Tokens.color.petal : "transparent"

            Behavior on color {
                ColorAnim { duration: Tokens.anim.fast }
            }
        }

        IconImage {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -3
            implicitSize: 34
            source: Quickshell.iconPath(icon.app.icon, "application-x-executable")
        }

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -4
            visible: icon.windows.length > 0
            name: "favorite"
            filled: true
            size: 10
            color: icon.active ? Tokens.color.strawberry : Tokens.color.mauve
        }

        Sparkles {
            active: mouse.containsMouse
        }

        Pressable {
            id: mouse

            hoverScale: 1.14
            onClicked: {
                if (icon.windows.length)
                    icon.windows[0].activate();
                else
                    Apps.launch(icon.app);
            }
        }
    }
}
