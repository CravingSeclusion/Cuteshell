import QtQuick
import Quickshell
import Quickshell.Services.Pam
import Quickshell.Wayland
import qs.config
import qs.services

// Session lock. `Shell.lockPreview` shows the same screen in a normal layer window
// so the look can be checked without actually locking.
Scope {
    id: root

    property string pending: ""
    property string status: ""
    property bool failed: false

    function submit(password: string): void {
        if (!password || pam.active)
            return;
        pending = password;
        status = "checking…";
        failed = false;
        pam.start();
    }

    PamContext {
        id: pam

        configDirectory: Quickshell.shellPath("assets/pam")
        config: "cuteshell"

        onResponseRequiredChanged: {
            if (responseRequired && root.pending) {
                respond(root.pending);
                root.pending = "";
            }
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.status = "";
                Shell.locked = false;
                Shell.lockPreview = false;
            } else {
                root.status = result === PamResult.MaxTries ? "too many tries, wait a little" : "that's not it, try again ♡";
                root.failed = true;
            }
        }

        onError: err => {
            root.status = "something went wrong with pam";
            root.failed = true;
        }
    }

    WlSessionLock {
        locked: Shell.locked

        WlSessionLockSurface {
            color: Tokens.color.cream

            LockScreen {
                anchors.fill: parent
                lock: root
            }
        }
    }

    LazyLoader {
        active: Shell.lockPreview && !Shell.locked

        PanelWindow {
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "cuteshell-lock-preview"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            LockScreen {
                anchors.fill: parent
                lock: root
            }
        }
    }
}
