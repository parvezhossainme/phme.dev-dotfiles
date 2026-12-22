import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components

// Notification pill for ML4W. Uses swaync-client (same daemon as the ML4W
// SwayncModule) instead of Kasumi's own notification server, so swaync
// remains the single org.freedesktop.Notifications owner.
BarPill {
    id: root

    property int count: 0
    readonly property int unread: count

    interactive: true
    spacing: Theme.spacing - 4
    onClicked: button => {
        if (button === Qt.RightButton)
            Quickshell.execDetached(["swaync-client", "-d", "-sw"])
        else
            Quickshell.execDetached(["swaync-client", "-t", "-sw"])
    }

    Process {
        id: swayncProc
        command: ["swaync-client", "-swb"]
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    const parsed = JSON.parse(data)
                    const n = parseInt(parsed.text, 10)
                    root.count = isNaN(n) || n < 0 ? 0 : n
                } catch (e) {
                    // Ignore malformed lines.
                }
            }
        }
    }

    StyledText {
        id: icon
        anchors.verticalCenter: parent.verticalCenter
        text: ""
        color: root.unread > 0 ? Theme.warning : Theme.accent
        font.pixelSize: Theme.fontSizeNormal + 1
        font.weight: Theme.fontWeightBold

        Behavior on color {
            ColorAnimation {
                duration: Theme.animNormal
            }
        }
    }

    StyledText {
        visible: root.count > 0
        anchors.verticalCenter: parent.verticalCenter
        text: root.count
        font.weight: Theme.fontWeightBold
    }

    SequentialAnimation {
        id: shake
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 18
            duration: 80
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: -18
            duration: 120
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 10
            duration: 100
        }
        NumberAnimation {
            target: icon
            property: "rotation"
            to: 0
            duration: 80
        }
    }

    onCountChanged: {
        if (count > 0)
            shake.restart()
    }
}
