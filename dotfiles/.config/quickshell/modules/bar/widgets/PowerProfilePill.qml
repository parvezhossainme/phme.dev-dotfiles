import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.components

// Power profile pill for the Kasumi bar: compact icon only. Click opens a
// dropdown below the bar to switch power-saver / balanced / performance and
// shows live CPU and GPU fan speeds.
BarPill {
    id: root

    property bool menuOpen: false
    property var barWindow: null
    property real popupAnchorX: 0

    readonly property int current: PowerProfiles.profile
    readonly property bool hasPerformance: PowerProfiles.hasPerformanceProfile

    readonly property var profiles: {
        let list = [
            { value: PowerProfile.PowerSaver, label: I18n.tr("settings.power.saver") },
            { value: PowerProfile.Balanced, label: I18n.tr("settings.power.balanced") }
        ];
        if (hasPerformance)
            list.push({ value: PowerProfile.Performance, label: I18n.tr("settings.power.performance") });
        return list;
    }

    function iconFor(value) {
        switch (value) {
        case PowerProfile.PowerSaver: return "󰌪";
        case PowerProfile.Performance: return "󱐋";
        default: return "󰊚";
        }
    }

    function labelFor(value) {
        switch (value) {
        case PowerProfile.PowerSaver: return I18n.tr("settings.power.saver");
        case PowerProfile.Performance: return I18n.tr("settings.power.performance");
        default: return I18n.tr("settings.power.balanced");
        }
    }

    function setProfile(value) {
        PowerProfiles.profile = value;
        root.menuOpen = false;
    }

    function updateAnchor() {
        if (root.barWindow)
            root.popupAnchorX = Math.round(root.mapToItem(null, root.width / 2, 0).x);
    }

    onMenuOpenChanged: {
        if (menuOpen)
            updateAnchor();
    }
    onXChanged: if (menuOpen)
        updateAnchor();
    onWidthChanged: if (menuOpen)
        updateAnchor();

    interactive: true
    spacing: 0
    hPadding: 10
    tooltip: root.labelFor(root.current) + "\n" + I18n.tr("bar.profileHint")
    onClicked: root.menuOpen = !root.menuOpen

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.iconFor(root.current)
        color: Theme.accent
        font.pixelSize: Theme.fontSizeNormal + 3
        font.bold: true
    }

    IpcHandler {
        target: "powerprofile"
        function toggle(): void {
            root.menuOpen = !root.menuOpen;
        }
        function close(): void {
            root.menuOpen = false;
        }
    }

    PopupWindow {
        id: popup

        anchor.window: root.barWindow
        anchor.rect.x: Math.round(root.popupAnchorX - popup.implicitWidth / 2)
        anchor.rect.y: Theme.barHeight + 6
        anchor.adjustment: PopupAdjustment.Slide

        visible: root.menuOpen
        implicitWidth: 236
        implicitHeight: menuColumn.implicitHeight + 16
        color: "transparent"

        HyprlandFocusGrab {
            windows: [popup]
            active: root.menuOpen
            onCleared: root.menuOpen = false
        }

        FocusScope {
            id: keyScope
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.menuOpen = false
        }

        onVisibleChanged: {
            if (visible)
                keyScope.forceActiveFocus();
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.tileRadius
            color: Theme.base
            border.width: 1
            border.color: Theme.outline
        }

        ColumnLayout {
            id: menuColumn
            anchors.fill: parent
            anchors.margins: 8
            spacing: 2

            Repeater {
                model: root.profiles

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    readonly property bool selected: modelData.value === root.current
                    readonly property bool hovered: rowMouse.containsMouse

                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: 8
                    color: hovered || selected ? Theme.accent : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.animFast
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        StyledText {
                            Layout.alignment: Qt.AlignVCenter
                            text: root.iconFor(row.modelData.value)
                            color: row.hovered || row.selected ? Theme.base : Theme.accent
                            font.pixelSize: Theme.fontSizeNormal + 2
                            font.bold: true
                        }

                        StyledText {
                            Layout.alignment: Qt.AlignVCenter
                            Layout.fillWidth: true
                            text: row.modelData.label
                            color: row.hovered || row.selected ? Theme.base : Theme.text
                            font.bold: row.selected
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.setProfile(row.modelData.value)
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.outline
                Layout.topMargin: 4
                Layout.bottomMargin: 4
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                spacing: 8

                StyledText {
                    Layout.fillWidth: true
                    text: I18n.tr("bar.fanCpu")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 1
                }

                StyledText {
                    text: SystemStats.cpuFan >= 0 ? I18n.tr("bar.rpm", { n: SystemStats.cpuFan }) : "--"
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeSmall - 1
                    font.bold: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 10
                Layout.rightMargin: 10
                Layout.bottomMargin: 2
                spacing: 8

                StyledText {
                    Layout.fillWidth: true
                    text: I18n.tr("bar.fanGpu")
                    color: Theme.subtext
                    font.pixelSize: Theme.fontSizeSmall - 1
                }

                StyledText {
                    text: SystemStats.gpuFan >= 0 ? I18n.tr("bar.rpm", { n: SystemStats.gpuFan }) : "--"
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeSmall - 1
                    font.bold: true
                }
            }
        }
    }
}
