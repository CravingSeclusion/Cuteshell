pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    readonly property var device: UPower.displayDevice
    readonly property bool hasBattery: device?.isLaptopBattery ?? false
    readonly property real percent: device?.percentage ?? 0
    readonly property bool charging: device?.state === UPowerDeviceState.Charging || device?.state === UPowerDeviceState.FullyCharged
    readonly property bool low: hasBattery && !charging && percent <= 0.15
    readonly property string icon: charging ? "battery_charging_full" : percent > 0.9 ? "battery_full" : percent > 0.6 ? "battery_5_bar" : percent > 0.3 ? "battery_3_bar" : percent > 0.15 ? "battery_2_bar" : "battery_alert"
}
