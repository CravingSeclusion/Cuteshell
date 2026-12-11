import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// The cloud frame around the screen, with the whole bar drawn onto it.
Scope {
    id: root

    required property ShellScreen modelData
    readonly property alias window: frame

    FrameZone {
        screen: root.modelData
        anchors { top: true; left: true; right: true }
        exclusiveZone: Tokens.frame.top
    }
    FrameZone {
        screen: root.modelData
        anchors { left: true; top: true; bottom: true }
        exclusiveZone: Tokens.frame.left
    }
    FrameZone {
        screen: root.modelData
        anchors { right: true; top: true; bottom: true }
        exclusiveZone: Tokens.frame.right
    }
    FrameZone {
        screen: root.modelData
        anchors { bottom: true; left: true; right: true }
        exclusiveZone: Tokens.frame.bottom
    }

    PanelWindow {
        id: frame

        screen: root.modelData
        color: "transparent"
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "cuteshell-bar"
        // below windows: a window always covers the cloud, never the other way round
        WlrLayershell.layer: WlrLayer.Bottom

        mask: Region {
            Region { width: frame.width; height: Tokens.frame.top }
            Region { width: Tokens.frame.left; height: frame.height }
            Region { x: frame.width - Tokens.frame.right; width: Tokens.frame.right; height: frame.height }
            Region { y: frame.height - Tokens.frame.bottom; width: frame.width; height: Tokens.frame.bottom }
            Region { item: garland }
        }

        Component.onCompleted: Shell.registerGrabWindow(frame)

        CloudFrame {
            anchors.fill: parent
        }

        // stars and hearts resting on the cloud edges
        Star { x: Tokens.frame.left - 16 - size / 2; y: Tokens.frame.top - 6 - size / 2; size: 40; color: "#fff4c4"; outline: "#eab36a" }
        Star { x: parent.width - 34 - size / 2; y: parent.height * 0.26; size: 34; color: "#fff4c4"; outline: "#eab36a" }
        Heart { x: 78; y: parent.height - 216; size: 26 }
        Heart { x: parent.width - 48; y: parent.height * 0.5; size: 26 }

        // top left: the bunny opens the launcher, then whatever is playing
        Row {
            x: 22
            y: 8
            spacing: 14

            Item {
                width: bunny.implicitWidth
                height: bunny.implicitHeight

                Behavior on scale {
                    Anim { duration: Tokens.anim.fast + 80 }
                }

                Bunny {
                    id: bunny
                }

                Sparkles {
                    active: launch.containsMouse
                }

                Pressable {
                    id: launch

                    hoverScale: 1.08
                    onClicked: Shell.toggle("launcher")
                }
            }

            NowPlaying {
                anchors.verticalCenter: parent.verticalCenter
                visible: Media.hasPlayer
            }
        }

        // top centre: the clock between two hearts, the date underneath
        Column {
            id: clock

            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            spacing: 0

            Behavior on scale {
                Anim { duration: Tokens.anim.fast + 80 }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14

                Heart {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Display {
                    text: Time.time
                    size: 38
                    color: Tokens.color.rose
                    font.letterSpacing: 1
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Time.ampm !== ""
                    text: Time.ampm
                    color: Tokens.color.rose
                }

                Heart {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(Time.now, "ddd, MMM d")
                font.weight: Font.DemiBold
            }

        }

        MouseArea {
            x: clock.x
            y: clock.y
            width: clock.width
            height: clock.height
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: clock.scale = containsMouse ? 1.04 : 1
            onClicked: Shell.toggle("calendar")
        }

        Workspaces {
            id: garland

            anchors.horizontalCenter: parent.horizontalCenter
        }

        Rail {
            x: 42 - Tokens.size.puff / 2
            y: Tokens.frame.top + 6
        }

        // top right: tray, status and a crescent moon for power
        RowLayout {
            anchors.right: parent.right
            anchors.rightMargin: 36
            y: 10
            spacing: Tokens.space.s

            Tray {
                barWindow: frame
                visible: SystemTray.items.values.length > 0
            }

            StatusIcons {}


            Item {
                implicitWidth: Tokens.size.puff
                implicitHeight: Tokens.size.puff

                Behavior on scale {
                    Anim { duration: Tokens.anim.fast + 80 }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: Shell.panel === "session" ? Tokens.color.candy : power.containsMouse ? Tokens.color.petal : "transparent"
                }

                Moon {
                    anchors.centerIn: parent
                    size: 28
                }

                Sparkles {
                    active: power.containsMouse
                }

                Pressable {
                    id: power

                    hoverScale: 1.08
                    onClicked: Shell.toggle("session")
                }
            }
        }

        // bottom left bump: the focused window's title
        Row {
            x: 118
            y: parent.height - 22
            spacing: Tokens.space.s
            visible: Hypr.activeTitle !== ""

            Heart {
                anchors.verticalCenter: parent.verticalCenter
                size: 14
                outlineWidth: 0
            }

            Label {
                width: Math.min(implicitWidth, 520)
                text: Hypr.activeTitle
                color: Tokens.color.textSoft
            }
        }
    }
}
