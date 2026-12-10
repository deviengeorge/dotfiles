import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

ShellRoot {
    MonitorService {
        id: monitorService
        onNewMonitorDetected: (name, data) => {
            panel.show(data)
        }
        onAutoApplied: (name, profile) => {
            console.log("[MonitorManager] Auto-applied profile for", name, "mode:", profile.mode)
        }
    }

    MonitorPanel {
        id: panel
        monitorService: monitorService
    }

    // IPC handler: `qs msg -c monitor-manager show` or `qs msg -c monitor-manager toggle`
    IpcHandler {
        target: "monitor-manager"

        function show() {
            // Show panel for first external monitor found
            var ext = monitorService.monitors.find(m => m.name !== "eDP-1" && !m.disabled)
            if (ext) {
                panel.show(ext)
            } else {
                // No external monitor — show for primary as fallback
                var primary = monitorService.monitors.find(m => m.name === "eDP-1")
                if (primary) panel.show(primary)
            }
        }

        function toggle() {
            if (panel.showing) {
                panel.showing = false
            } else {
                show()
            }
        }

        function hide() {
            panel.showing = false
        }
    }
}
