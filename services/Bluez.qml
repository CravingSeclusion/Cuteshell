pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var devices: adapter ? [...adapter.devices.values].filter(d => d.name).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired)) : []
    readonly property var connected: devices.filter(d => d.connected)
    readonly property string label: !enabled ? "off" : connected.length === 1 ? connected[0].name : connected.length ? `${connected.length} devices` : "on"
    readonly property string icon: !enabled ? "bluetooth_disabled" : connected.length ? "bluetooth_connected" : "bluetooth"

    function setEnabled(on: bool): void {
        if (adapter)
            adapter.enabled = on;
    }

    function setScanning(on: bool): void {
        if (adapter && adapter.enabled)
            adapter.discovering = on;
    }

    function activate(device: var): void {
        if (device.connected)
            device.disconnect();
        else if (device.paired)
            device.connect();
        else
            device.pair();
    }
}
