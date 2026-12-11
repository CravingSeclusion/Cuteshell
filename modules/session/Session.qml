import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// Full-screen goodnight menu. Arrows / tab move, enter picks, escape or a click outside closes.
PanelWindow {
    id: root

    readonly property bool open: Shell.panel === "session"
    property real progress: open ? 1 : 0
    property int current: 0
    readonly property var actions: [
        { icon: "lock", label: "lock", run: () => { Shell.close(""); Shell.locked = true; } },
        { icon: "bedtime", label: "nap", run: () => { Shell.close(""); Quickshell.execDetached(Settings.s.suspendCommand); } },
        { icon: "logout", label: "log out", run: () => Quickshell.execDetached(Settings.s.logoutCommand) },
        { icon: "restart_alt", label: "restart", run: () => Quickshell.execDetached(Settings.s.rebootCommand) },
        { icon: "power_settings_new", label: "goodnight", run: () => Quickshell.execDetached(Settings.s.poweroffCommand) }
    ]

    color: "transparent"
    visible: open || progress > 0.002
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "cuteshell-session"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: if (open) {
        current = 0;
        keys.forceActiveFocus();
    }

    Behavior on progress {
        NumberAnimation {
            duration: root.open ? Tokens.anim.slow : Tokens.anim.fast + 60
            easing.type: root.open ? Tokens.anim.enter : Tokens.anim.exit
            easing.overshoot: 1.2
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Tokens.color.scrim
        opacity: Math.min(1, root.progress)

        Image {
            anchors.fill: parent
            source: Settings.asset("textures/gingham.png")
            fillMode: Image.Tile
            opacity: 0.18
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Shell.close("session")
        }
    }

    Item {
        id: keys

        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Shell.close("session")
        Keys.onLeftPressed: root.current = (root.current + root.actions.length - 1) % root.actions.length
        Keys.onRightPressed: root.current = (root.current + 1) % root.actions.length
        Keys.onTabPressed: root.current = (root.current + 1) % root.actions.length
        Keys.onReturnPressed: root.actions[root.current].run()
        Keys.onEnterPressed: root.actions[root.current].run()
    }

    Surface {
        puffy: true
        id: card

        anchors.centerIn: parent
        width: row.implicitWidth + Tokens.space.xxl * 2
        height: col.implicitHeight + Tokens.space.xxl * 2
        radius: Tokens.radius.xl
        pattern: "gingham"
        patternOpacity: 0.12
        opacity: Math.min(1, root.progress * 1.5)
        scale: 0.8 + 0.2 * root.progress

        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: col

            anchors.centerIn: parent
            spacing: Tokens.space.l

            Display {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: Tokens.space.l
                text: "leaving so soon?"
                size: Tokens.font.heading + 4
            }

            RowLayout {
                id: row

                spacing: Tokens.space.l

                Repeater {
                    model: root.actions

                    ColumnLayout {
                        id: action

                        required property var modelData
                        required property int index
                        readonly property bool current: root.current === index

                        spacing: Tokens.space.s

                        Surface {
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: 76
                            implicitHeight: 76
                            radius: Tokens.radius.full
                            shadow: action.current
                            color: action.current ? Tokens.color.candy : Tokens.color.surfaceRaised
                            borderColor: action.current ? Tokens.color.pink : Tokens.color.line
                            pattern: action.current ? "dots" : ""
                            patternOpacity: 0.3
                            scale: action.current ? 1.08 : 1

                            Behavior on scale {
                                Anim {}
                            }

                            Icon {
                                anchors.centerIn: parent
                                name: action.modelData.icon
                                size: 30
                                filled: action.current
                                color: action.index === 4 ? Tokens.color.strawberry : Tokens.color.text
                            }

                            overlay: Sparkles {
                                active: action.current
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.current = action.index
                                onClicked: action.modelData.run()
                            }
                        }

                        Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: action.modelData.label
                            color: action.current ? Tokens.color.text : Tokens.color.textSoft
                            font.weight: Font.ExtraBold
                        }
                    }
                }
            }
        }

        overlay: [
            Sticker {
                anchors.horizontalCenter: parent.horizontalCenter
                y: -62
                name: "bunny-plush"
                size: 92
                wobble: true
            },
            Sticker {
                anchors.right: parent.left
                anchors.rightMargin: -18
                anchors.verticalCenter: parent.verticalCenter
                name: "wing.gif"
                size: 90
                mirror: true
            },
            Sticker {
                anchors.left: parent.right
                anchors.leftMargin: -18
                anchors.verticalCenter: parent.verticalCenter
                name: "wing.gif"
                size: 90
            }
        ]
    }
}
