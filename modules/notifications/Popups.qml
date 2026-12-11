import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.config
import qs.components
import qs.services

// Toasts stacked under the bar on the right. Hovering pauses their timers.
PanelWindow {
    id: root

    color: "transparent"
    visible: Notifs.popups.length > 0
    anchors.top: true
    anchors.right: true
    margins.top: Tokens.frame.top
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 380 + 40
    implicitHeight: Math.max(1, stack.implicitHeight + 40)

    WlrLayershell.namespace: "cuteshell-notifications"
    WlrLayershell.layer: WlrLayer.Overlay

    mask: Region {
        item: stack
    }

    Column {
        id: stack

        x: 20
        y: 14
        width: 360
        spacing: Tokens.space.s
        visible: Shell.panel !== "control"

        move: Transition {
            Anim { property: "y" }
        }

        Repeater {
            model: ScriptModel {
                values: Notifs.popups
            }

            NotifCard {
                id: card

                required property var modelData
                property bool shown: false

                width: 360
                notification: modelData
                popup: true
                opacity: shown ? 1 : 0
                transform: Translate {
                    x: card.shown ? 0 : 80
                    Behavior on x {
                        Anim { duration: Tokens.anim.slow }
                    }
                }
                Component.onCompleted: shown = true
                onDismissed: modelData.dismiss()

                Behavior on opacity {
                    SoftAnim {}
                }

                HoverHandler {
                    id: hover
                }

                Timer {
                    interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : Settings.s.notifTimeout
                    running: card.modelData.urgency !== NotificationUrgency.Critical && !hover.hovered
                    onTriggered: Notifs.dismissPopup(card.modelData)
                }

                overlay: Sticker {
                    x: -10
                    y: -10
                    name: card.modelData.urgency === NotificationUrgency.Critical ? "kitten-pacifier.gif" : "envelope.gif"
                    size: 30
                    tilt: -14
                }
            }
        }
    }
}
