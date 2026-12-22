// Standalone Quickshell overlay shown while hyprshutdown closes apps.
// Launched by ~/.config/ml4w/scripts/ml4w-power with:
//   PHME_SHUTDOWN_MODE=poweroff|reboot|logout
//   PHME_SHUTDOWN_LABEL="Shutting down..."
// hyprshutdown SIGTERMs every layer-surface pid when it starts, so the
// wrapper ignores SIGTERM. This process exits on its own once hyprshutdown's
// UI layer is mapped (or after a safety timeout), which lets hyprshutdown
// continue its shutdown sequence.

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property string mode: Quickshell.env("PHME_SHUTDOWN_MODE") || "poweroff"
    readonly property string message: Quickshell.env("PHME_SHUTDOWN_LABEL") || "Shutting down..."

    property color bgColor: "#141318"
    property color accent: "#cdbdff"
    property color text: "#e6e1e9"
    property color track: "#48454e"

    property real reveal: 0
    property bool closing: false

    function iconFor(m) {
        switch (m) {
        case "reboot": return "󰜉";
        case "logout": return "󰍃";
        default: return "󰐥";
        }
    }

    function closeOverlay() {
        if (closing)
            return;
        closing = true;
        reveal = 0;
        closeTimer.start();
    }

    Component.onCompleted: reveal = 1

    Behavior on reveal {
        NumberAnimation {
            duration: root.closing ? 220 : 280
            easing.type: Easing.OutCubic
        }
    }

    // Follow the active wallpaper-derived palette when available.
    FileView {
        path: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
        blockLoading: true
        printErrors: false
        onLoaded: {
            try {
                const c = JSON.parse(text());
                if (c.background) root.bgColor = c.background;
                if (c.primary) root.accent = c.primary;
                if (c.on_surface) root.text = c.on_surface;
                if (c.outline_variant) root.track = c.outline_variant;
            } catch (e) {}
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: win
            required property var modelData

            screen: modelData
            WlrLayershell.namespace: "phme-shutdown"
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.exclusiveZone: -1
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            color: "transparent"
            mask: Region {}

            Rectangle {
                anchors.fill: parent
                color: root.bgColor
                opacity: root.reveal
            }

            Column {
                anchors.centerIn: parent
                spacing: 14
                opacity: root.reveal
                scale: 0.96 + 0.04 * root.reveal
                transformOrigin: Item.Center

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.iconFor(root.mode)
                    color: root.accent
                    font.family: "FiraCode Nerd Font"
                    font.pixelSize: 44
                    font.bold: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.message
                    color: root.text
                    font.family: "FiraCode Nerd Font"
                    font.pixelSize: 18
                    font.bold: true
                }

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 150
                    height: 3
                    radius: 1.5
                    color: root.track
                    clip: true

                    Rectangle {
                        id: bar
                        width: 54
                        height: parent.height
                        radius: parent.radius
                        color: root.accent

                        NumberAnimation on x {
                            running: !root.closing
                            loops: Animation.Infinite
                            from: -bar.width
                            to: 150
                            duration: 1100
                            easing.type: Easing.InOutCubic
                        }
                    }
                }
            }
        }
    }

    // Wait for hyprshutdown's own UI (overlay layer) to appear, then leave
    // so hyprshutdown is not kept waiting on this process.
    Process {
        id: hsWatch
        command: [
            "sh", "-c",
            "i=0; while [ $i -lt 100 ]; do " +
            "if hyprctl layers 2>/dev/null | grep -q 'namespace: hyprshutdown'; then sleep 0.35; exit 0; fi; " +
            "i=$((i+1)); sleep 0.05; done; exit 1"
        ]
        running: true
        onExited: root.closeOverlay()
    }

    // Safety net: never linger even if hyprshutdown never maps a UI.
    Timer {
        interval: 4500
        running: true
        onTriggered: root.closeOverlay()
    }

    Timer {
        id: closeTimer
        interval: 240
        onTriggered: Qt.quit()
    }
}
