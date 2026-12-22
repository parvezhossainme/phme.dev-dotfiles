import QtQuick
import Quickshell
import qs.theme
import qs.config
import qs.services
import qs.components

BarPill {
    id: root

    readonly property bool expanded: hovered

    interactive: true
    spacing: 0
    onClicked: Quickshell.execDetached(["qs", "ipc", "call", "calendar", "toggle"])

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.format(Config.clock24h ? "HH:mm" : "h:mm")
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: Config.clockSeconds
        text: Time.format(":ss")
        color: Theme.subtext
        font.weight: Theme.fontWeightBold
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        visible: !Config.clock24h
        text: Time.format(" AP")
        color: Theme.subtext
        font.weight: Theme.fontWeightBold
    }

    Item {
        anchors.verticalCenter: parent.verticalCenter
        height: dateText.implicitHeight
        width: root.expanded ? dateText.implicitWidth + 12 : 0
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: Theme.animSlow
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curveEmphasized
            }
        }

        StyledText {
            id: dateText
            x: 12
            text: I18n.date(Time.now, "ddd, d MMMM")
            color: Theme.accent
            font.weight: Theme.fontWeightBold
            opacity: root.expanded ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.animNormal
                }
            }
        }
    }
}
