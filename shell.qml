//@ pragma UseQApplication
//@ pragma DefaultEnv QS_NO_RELOAD_POPUP=1

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.background
import qs.modules.bar
import qs.modules.dock
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.controlcenter
import qs.modules.media
import qs.modules.session
import qs.modules.lock
import qs.modules.shortcuts

ShellRoot {
    Component.onCompleted: Theme.refresh()

    Instantiator {
        model: ["Fredoka-Regular", "Fredoka-Medium", "Fredoka-SemiBold", "Fredoka-Bold", "Quicksand-Regular", "Quicksand-Medium", "Quicksand-SemiBold", "Quicksand-Bold"]

        FontLoader {
            required property string modelData

            source: Settings.asset(`fonts/${modelData}.ttf`)
        }
    }

    Background {}

    Variants {
        model: Quickshell.screens

        Scope {
            id: perScreen

            required property ShellScreen modelData

            Bar {
                id: bar

                modelData: perScreen.modelData

                IdleInhibitor {
                    window: bar.window
                    enabled: Shell.stayAwake
                }
            }

            Dock {
                modelData: perScreen.modelData
            }
        }
    }

    CalendarPopout {}
    ControlCenter {}
    MediaPopout {}
    Launcher {}
    Popups {}
    Osd {}
    Session {}
    Lock {}
    Shortcuts {}

    Connections {
        target: Power
        function onLowChanged() {
            if (Power.low)
                Quickshell.execDetached(["notify-send", "-u", "critical", "-a", "battery", "battery is low", `${Math.round(Power.percent * 100)}% left, plug me in please ♡`]);
        }
    }

    IdleMonitor {
        enabled: Settings.s.lockAfterMinutes > 0 && !Shell.stayAwake
        timeout: Settings.s.lockAfterMinutes * 60
        onIsIdleChanged: if (isIdle) Shell.locked = true
    }
}
