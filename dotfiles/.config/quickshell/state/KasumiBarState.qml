pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Lightweight view of the ML4W statusbar master file for the Kasumi bar
// windows, which live outside StatusbarApp/StatusbarWindow.qml.
//
// Master precedence matches StatusbarWindow: ~/.config/ml4w-statusbar/statusbar.json
// (user override) when present, otherwise ~/.config/ml4w/settings/statusbar.json.
Singleton {
    id: root

    property bool overrideExists: false
    property bool enabled: false
    property string style: "kasumi"

    readonly property bool visible: enabled && style === "kasumi"

    function parseSettings(src) {
        if (!src)
            return undefined;
        let raw = src.replace(/\/\*[\s\S]*?\*\//g, "");
        if (raw.trim() === "")
            return undefined;
        try {
            return JSON.parse(raw);
        } catch (e) {
            try {
                return JSON.parse(raw.replace(/,(\s*[}\]])/g, "$1"));
            } catch (e2) {
                return undefined;
            }
        }
    }

    function apply() {
        const file = overrideExists ? overrideFile : settingsFile;
        const parsed = parseSettings(file.text());
        const bar = parsed && parsed.bar ? parsed.bar : {};
        root.enabled = bar.enabled !== undefined ? bar.enabled === true : true;
        root.style = (typeof bar.style === "string" && bar.style !== "") ? bar.style : "kasumi";
    }

    FileView {
        id: overrideFile
        path: Quickshell.env("HOME") + "/.config/ml4w-statusbar/statusbar.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            root.overrideExists = true;
            root.apply();
        }
        onLoadFailed: {
            root.overrideExists = false;
            root.apply();
        }
    }

    FileView {
        id: settingsFile
        path: Quickshell.env("HOME") + "/.config/ml4w/settings/statusbar.json"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply()
    }
}
