//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import "WelcomeApp"
import "PowerApp"
import "SidebarApp"
import "CalendarApp"
import "WallpaperApp"
import "StatusbarApp"
import "DockApp"
import "CustomTheme"
import qs.modules.bar
import qs.modules.frame
import qs.state

ShellRoot {
    // Test IPC tools: qs ipc show

    IpcHandler {
        target: "theme-manager" 
        function reload(): void {
            Theme.reloadTheme()
        }
    }

    WelcomeWindow {}
    PowerWindow {}
    SidebarWindow {}
    CalendarWindow {}
    WallpaperWindow {}
    StatusbarWindow {}
    // Kasumi-style status bar + screen frame, shown when statusbar.json has
    // bar.enabled = true and bar.style = "kasumi" (the default).
    TopBar { visible: KasumiBarState.visible }
    BottomEdge { visible: KasumiBarState.visible }
    LeftEdge { visible: KasumiBarState.visible }
    RightEdge { visible: KasumiBarState.visible }
    ScreenCorners { visible: KasumiBarState.visible }
    // Creates the dock window only while the dock is enabled in dock.json.
    DockLoader {}
}