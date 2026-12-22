pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Kasumi colour tokens, bridged from ML4W's wallpaper-derived Material You
// palette (~/.config/ml4w/colors/colors.json) so the bar follows the same
// theme as the sidebar, calendar and wallpaper selector.
Singleton {
    id: root

    property color background: "#1E1E2E"
    property color foreground: "#D2ECEB"
    property color color0: "#38383D"
    property color color1: "#F8516F"
    property color color2: "#7194F9"
    property color color3: "#ECB699"
    property color color4: "#ECB3EF"
    property color color5: "#AFEB75"
    property color color6: "#B5EAE8"
    property color color7: "#D2ECEB"
    property color color8: "#93A5A4"
    property color color9: "#F8516F"
    property color color10: "#7194F9"
    property color color11: "#ECB699"
    property color color12: "#ECB3EF"
    property color color13: "#AFEB75"
    property color color14: "#B5EAE8"
    property color color15: "#D2ECEB"

    readonly property int fadeDuration: 700

    Behavior on background {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on foreground {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color1 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color2 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color3 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color4 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color5 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color6 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }
    Behavior on color8 {
        ColorAnimation {
            duration: root.fadeDuration
            easing.type: Easing.InOutQuad
        }
    }

    function apply(raw) {
        if (!raw)
            return;
        try {
            const data = JSON.parse(raw);
            const pick = (keys, fallback) => {
                for (let i = 0; i < keys.length; i++) {
                    const v = data[keys[i]];
                    if (typeof v === "string" && v !== "")
                        return v;
                }
                return fallback;
            };
            const bg = pick(["background", "surface"], root.background);
            const fg = pick(["on_background", "on_surface", "foreground"], root.foreground);
            const accent = pick(["primary"], root.color4);
            const accentAlt = pick(["secondary", "tertiary"], root.color5);
            const cyan = pick(["tertiary", "primary"], root.color6);
            const danger = pick(["error"], root.color1);
            const warn = pick(["secondary", "tertiary"], root.color3);
            const success = pick(["tertiary", "primary"], root.color2);
            const subtext = pick(["on_surface_variant", "outline"], root.color8);
            const outline = pick(["outline_variant", "outline"], root.color0);
            const text = pick(["on_surface", "on_background"], root.color7);

            root.background = bg;
            root.foreground = fg;
            root.color0 = outline;
            root.color1 = danger;
            root.color2 = success;
            root.color3 = warn;
            root.color4 = accent;
            root.color5 = accentAlt;
            root.color6 = cyan;
            root.color7 = text;
            root.color8 = subtext;
            root.color9 = danger;
            root.color10 = success;
            root.color11 = warn;
            root.color12 = accent;
            root.color13 = accentAlt;
            root.color14 = cyan;
            root.color15 = text;
        } catch (e) {
            console.warn("WallustColors: failed to parse colors.json:", e);
        }
    }

    FileView {
        id: file
        path: Quickshell.env("HOME") + "/.config/ml4w/colors/colors.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }

    Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: file.reload()
    }
}
