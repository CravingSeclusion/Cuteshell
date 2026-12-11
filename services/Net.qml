pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired) ?? null
    readonly property bool wiredUp: wired?.connected ?? false
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var networks: wifi ? [...wifi.networks.values].sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength)) : []
    readonly property var active: networks.find(n => n.connected) ?? null
    readonly property real strength: active?.signalStrength ?? 0
    readonly property bool connected: wiredUp || active !== null
    readonly property string label: wiredUp ? "wired" : active ? active.name : wifiEnabled ? "not connected" : "wi-fi off"
    readonly property string icon: wiredUp ? "lan" : !wifiEnabled ? "wifi_off" : !active ? "wifi_find" : strength > 0.66 ? "wifi" : strength > 0.33 ? "wifi_2_bar" : "wifi_1_bar"

    property string error: ""

    function setWifi(on: bool): void {
        Networking.wifiEnabled = on;
    }

    function setScanning(on: bool): void {
        if (wifi)
            wifi.scannerEnabled = on;
    }

    // Known or open networks go through NetworkManager directly, new secured ones through nmcli with the password.
    function connectTo(network: var, password: string): void {
        error = "";
        if (!password) {
            network.connect();
            return;
        }
        nmcli.command = ["nmcli", "device", "wifi", "connect", network.name, "password", password];
        nmcli.running = true;
    }

    Process {
        id: nmcli

        stderr: StdioCollector {
            onStreamFinished: root.error = text.trim()
        }
    }
}
