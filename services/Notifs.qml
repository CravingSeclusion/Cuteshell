pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root

    readonly property var list: [...server.trackedNotifications.values].reverse()
    property var popups: []
    property var arrived: ({})
    readonly property bool dnd: Settings.s.doNotDisturb

    signal received(var notification)

    function dismissPopup(n: var): void {
        popups = popups.filter(p => p !== n);
    }

    function clearAll(): void {
        popups = [];
        for (const n of [...server.trackedNotifications.values])
            n.dismiss();
    }

    function setDnd(on: bool): void {
        Settings.s.doNotDisturb = on;
    }

    function ago(n: var): string {
        const t = arrived[n.id];
        if (!t)
            return "";
        const mins = Math.floor((Time.now - t) / 60000);
        return mins < 1 ? "just now" : mins < 60 ? `${mins}m ago` : `${Math.floor(mins / 60)}h ago`;
    }

    NotificationServer {
        id: server

        keepOnReload: false
        actionsSupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            root.arrived = Object.assign({}, root.arrived, {
                [n.id]: new Date()
            });
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups].slice(0, 5);
            n.closed.connect(() => root.dismissPopup(n));
            root.received(n);
        }
    }
}
