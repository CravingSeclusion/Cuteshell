pragma Singleton

import QtQuick
import Quickshell
import qs.config

Singleton {
    readonly property date now: clock.date
    readonly property string time: Qt.formatTime(now, Settings.s.clock24h ? "HH:mm" : "h:mm")
    readonly property string ampm: Settings.s.clock24h ? "" : Qt.formatTime(now, "AP").toLowerCase()
    readonly property string weekday: Qt.formatDate(now, "dddd").toLowerCase()
    readonly property string shortDate: Qt.formatDate(now, "ddd d MMM").toLowerCase()
    readonly property string greeting: {
        const h = now.getHours();
        return h < 5 ? "sweet dreams" : h < 12 ? "good morning" : h < 18 ? "good afternoon" : "good evening";
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }
}
