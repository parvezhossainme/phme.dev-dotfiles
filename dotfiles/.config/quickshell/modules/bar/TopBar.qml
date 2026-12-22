import QtQuick
import Quickshell
import qs.theme
import qs.components
import "widgets"

PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }

    margins {
        top: Theme.barTopGap
    }

    implicitHeight: Theme.barHeight
    color: Theme.base

    DebugFrame {
        label: "bar"
    }

    // Left and right sections live in clipped areas bounded by the centred
    // clock's animated edges, so a wide workspace row can never overlap the
    // clock or its hover-expanded date.
    Item {
        id: leftArea
        anchors.left: parent.left
        anchors.right: clock.left
        anchors.rightMargin: Theme.spacing
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        clip: true

        Row {
            id: leftSection
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing

            Workspaces {}
            TempStats {}
            RamStats {}
            CpuStats {}
        }
    }

    Item {
        id: rightArea
        anchors.left: clock.right
        anchors.leftMargin: Theme.spacing
        anchors.right: parent.right
        anchors.rightMargin: 2
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        clip: true

        Row {
            id: rightSection
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.spacing

            AgentIndicator {}
            // MediaPill {}
            Tray {}
            StatusIndicators {}
            NotificationBell {}
            Volume {}
            PowerProfilePill {
                barWindow: bar
            }
            MousePill {}
            Battery {}
            PowerButton {}
        }
    }

    Clock {
        id: clock
        anchors.centerIn: parent
    }

    BarTooltipWindow {
        barWindow: bar
    }
}
