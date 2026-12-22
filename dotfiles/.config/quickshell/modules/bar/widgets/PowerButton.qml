import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

// Rightmost power button, matching Waybar's custom/exit action.
BarPill {
    id: root

    interactive: true
    spacing: 0
    hPadding: 10
    tooltip: I18n.tr("binds.action.power")
    onClicked: Quickshell.execDetached(["qs", "ipc", "call", "power", "toggle"])

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: "󰐥"
        color: Theme.accent
        font.pixelSize: Theme.fontSizeNormal + 3
        font.bold: true
    }
}
