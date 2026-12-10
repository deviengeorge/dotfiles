import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

QtObject {
    id: root

    property var monitors: []
    // ponytail: hardcoded path, no need for StandardPaths dependency
    property string configPath: Quickshell.env("HOME") + "/.config/quickshell/monitor-manager/config.json"

    signal newMonitorDetected(string monitorName, var monitorData)
    signal autoApplied(string monitorName, var profile)

    // ponytail: profiles keyed by "make:model" (serial often empty on projectors)
    property var profiles: ({})

    function monitorKey(mon) {
        // Use make+model+serial for unique ID, fall back to name
        var key = (mon.make || "") + ":" + (mon.model || "")
        if (mon.serial) key += ":" + mon.serial
        return key || mon.name
    }

    function refresh() {
        queryMonitors.running = true
    }

    function applyConfig(name, resolution, scale, mode, position, mirrorOf) {
        var cmd = name + ","
        if (mode === "disable") {
            cmd = name + ",disable"
        } else if (mode === "mirror") {
            cmd += resolution + "," + "auto" + "," + scale + ",mirror," + mirrorOf
        } else {
            // extend: compute position from primary monitor
            var primary = monitors.find(m => m.name !== name)
            var px = 0, py = 0
            if (primary) {
                var pw = primary.width / primary.scale
                var ph = primary.height / primary.scale
                switch (position) {
                    case "right": px = pw; py = 0; break
                    case "left":
                        var res = resolution.split("x")
                        var rw = parseInt(res[0]) || 800
                        px = -rw / scale; py = 0; break
                    case "above":
                        var resA = resolution.split("x")
                        var rh = parseInt(resA[1]) || 600
                        px = 0; py = -rh / scale; break
                    case "below": px = 0; py = ph; break
                    default: px = pw; py = 0
                }
            }
            cmd += resolution + "," + Math.round(px) + "x" + Math.round(py) + "," + scale
        }
        applyProcess.command = ["hyprctl", "keyword", "monitor", cmd]
        applyProcess.running = true
    }

    function saveProfile(monitorData, mode, resolution, scale, position, mirrorOf) {
        var key = monitorKey(monitorData)
        profiles[key] = {
            mode: mode,
            resolution: resolution,
            scale: scale,
            position: position,
            mirrorOf: mirrorOf
        }
        saveConfig()
    }

    function loadConfig() {
        configReader.running = true
    }

    function saveConfig() {
        // ponytail: escape JSON into a shell-safe printf to avoid stdin complexity
        var json = JSON.stringify(profiles, null, 2)
        var escaped = json.replace(/\\/g, "\\\\").replace(/'/g, "'\\''")
        configWriter.command = ["sh", "-c", "printf '%s' '" + escaped + "' > " + root.configPath]
        configWriter.running = true
    }

    function tryAutoApply(monitorName, monitorData) {
        var key = monitorKey(monitorData)
        if (profiles[key]) {
            var p = profiles[key]
            applyConfig(monitorName, p.resolution, p.scale, p.mode, p.position, p.mirrorOf)
            root.autoApplied(monitorName, p)
        } else {
            root.newMonitorDetected(monitorName, monitorData)
        }
    }

    // Query monitors
    property var queryMonitors: Process {
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monitors = JSON.parse(this.text)
                } catch (e) {
                    console.error("[MonitorManager] Failed to parse monitors:", e)
                }
                // monitors property change signal fires automatically
            }
        }
    }

    // Apply command
    property var applyProcess: Process {
        onExited: (code, status) => {
            if (code !== 0) console.error("[MonitorManager] hyprctl failed, code:", code)
            // Refresh after apply
            root.refresh()
        }
    }

    // Read config.json
    property var configReader: Process {
        command: ["cat", root.configPath]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    if (this.text.trim())
                        root.profiles = JSON.parse(this.text)
                } catch (e) {
                    console.log("[MonitorManager] No saved config or parse error:", e)
                }
            }
        }
    }

    // Write config.json
    property var configWriter: Process {
        onExited: (code, status) => {
            if (code !== 0) console.error("[MonitorManager] Failed to save config, code:", code)
        }
    }

    // Listen for Hyprland monitor events
    property var eventListener: Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "monitoraddedv2" || event.name === "monitorremoved") {
                // Small delay to let Hyprland settle
                eventDebounce.monitorName = event.name === "monitoraddedv2" ? event.parse(3)[0] : ""
                eventDebounce.wasAdded = event.name === "monitoraddedv2"
                eventDebounce.restart()
            }
        }
    }

    property var eventDebounce: Timer {
        property string monitorName: ""
        property bool wasAdded: false
        interval: 500
        repeat: false
        onTriggered: {
            root.refresh()
            if (wasAdded && monitorName) {
                // After refresh completes, try auto-apply
                autoApplyTimer.pendingName = monitorName
                autoApplyTimer.restart()
            }
        }
    }

    // Second timer: wait for refresh to complete before auto-apply
    property var autoApplyTimer: Timer {
        property string pendingName: ""
        interval: 800
        repeat: false
        onTriggered: {
            var mon = root.monitors.find(m => m.name === pendingName)
            if (mon) root.tryAutoApply(pendingName, mon)
        }
    }

    Component.onCompleted: {
        loadConfig()
        refresh()
    }
}
