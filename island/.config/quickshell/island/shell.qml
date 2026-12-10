import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Bluetooth
import Quickshell.Hyprland

// Shape borrowed from k4 (github.com/k4ditano/k4, MIT): inverted "wing"
// corners that melt into the screen edge. Motion is all springs, so a change
// mid-animation keeps its velocity instead of restarting (that is the "fluid").
ShellRoot {
    // one spring feel everywhere; tweak here
    component Spring: SpringAnimation { spring: 3.0; damping: 0.30; epsilon: 0.25 }

    // odometer digit: a 0-9 strip that rolls to `value`
    component Digit: Item {
        property int value: 0
        property alias font: tm.font
        property color color: "white"
        TextMetrics { id: tm; text: "0"; font.family: "Adwaita Sans" }
        width: tm.advanceWidth
        height: tm.height
        clip: true
        Column {
            y: -parent.value * parent.height
            Behavior on y { SpringAnimation { spring: 3.5; damping: 0.32; epsilon: 0.25 } }
            Repeater {
                model: 10
                Text { text: index; font: tm.font; color: parent.parent.color; height: tm.height }
            }
        }
    }

    PanelWindow {
        id: win
        anchors.top: true
        // wide enough for the side bubble next to an open page
        implicitWidth: 1000
        implicitHeight: 160
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "island"
        // ponytail: clicks pass through everything except the island
        mask: Region { item: island; Region { item: side } }

        // idle | compact | full
        property string mode: "idle"
        property string kind: "reminder"
        property string title: ""
        property string body: ""
        property real level: -1          // 0..1 shows a meter, -1 hides it
        // ignore the burst of "changed" signals while everything loads
        property bool ready: false
        Timer { interval: 1500; running: true; onTriggered: win.ready = true }
        readonly property bool hovered: tap.containsMouse && mode === "idle"

        // kind -> icon, accent, size. Add a line to add a case.
        readonly property var kinds: ({
            // Claude Code (from ~/.local/bin/claude-island-hook)
            claude:   { icon: "✳", color: "#d97757", mode: "full", cat: "CLAUDE CODE", glyph: "✳" },
            claudeask:{ icon: "✳", color: "#ff9f0a", mode: "full", cat: "CLAUDE CODE", glyph: "✳" },
            reminder: { icon: "⏰", color: "#ff9f0a", mode: "full" , cat: "REMINDER", g: 0xF0020 },
            copy:     { icon: "📋", color: "#0a84ff", mode: "compact" },
            charging: { icon: "⚡", color: "#30d158", mode: "compact" },
            unplug:   { icon: "🔌", color: "#8e8e93", mode: "compact" },
            music:    { icon: "🎵", color: "#ff375f", mode: "full" , cat: "NOW PLAYING", g: 0xF075A },
            done:     { icon: "✅", color: "#30d158", mode: "full" , cat: "DONE", g: 0xF012C },
            error:    { icon: "⚠️", color: "#ff453a", mode: "full" , cat: "ERROR", g: 0xF0026 },
            workspace:{ icon: "", color: "#ffb691", mode: "compact" },
            lang:     { icon: "🌐", color: "#64d2ff", mode: "compact" },
            volume:   { icon: "🔊", color: "#ffffff", mode: "compact" },
            muted:    { icon: "🔇", color: "#8e8e93", mode: "compact" },
            brightness:{ icon: "☀️", color: "#ffd60a", mode: "compact" },
            micon:    { icon: "🎙", color: "#30d158", mode: "compact" },
            micoff:   { icon: "🎙", color: "#ff453a", mode: "compact" },
            special:  { icon: "✦", color: "#ffb691", mode: "compact" },
            data:     { icon: "📊", color: "#64d2ff", mode: "compact" },
            online:   { icon: "📶", color: "#30d158", mode: "compact" },
            offline:  { icon: "📵", color: "#ff453a", mode: "full" , cat: "NETWORK", g: 0xF05AA },
            hot:      { icon: "🔥", color: "#ff453a", mode: "full" , cat: "SYSTEM", g: 0xF0238 },
            focus:    { icon: "🎯", color: "#30d158", mode: "full" , cat: "FOCUS", g: 0xF04FE },
            battery:  { icon: "🪫", color: "#ff453a", mode: "full" , cat: "BATTERY", g: 0xF0083 }
        })
        readonly property string ff: "Adwaita Sans"
        // clock only: geometric, round Apple-like digits. It's a variable font: Qt ignores
        // font.weight for it, so the clock sets the weight with font.variableAxes { "wght" }
        readonly property string clockFont: "Red Hat Display"
        // monochrome Material icons (Nerd Font), crisper than emoji in small cards
        readonly property string iconFont: "MesloLGM Nerd Font Propo"
        function ic(cp) { return String.fromCodePoint(cp) }
        readonly property var k: kinds[kind] ?? kinds.reminder

        function pop(kind, title, body, level) {
            if (!win.ready) return
            // a toggle you just pressed echoes back as an event (mic muted, wifi offline):
            // the pill already shows it, so don't let the popup replace the page
            // slider changes echo back as volume/brightness events; also right after the page folds
            const soundEcho = ["volume", "muted", "brightness"].includes(kind)
            if (soundEcho && ((win.inApp && win.kind === "sound") || win.dragging || Date.now() - win.soundTouched < 1500)) return
            if (Date.now() - win.selfChange < 6000 && ["micon", "micoff", "online", "offline"].includes(kind)) return
            // you're using the island (a page or the hover card): the event slides out beside it instead
            if (win.inApp || win.hovered) { win.showSide(kind, title, body); return }
            // repeat of what's showing (volume ticks): update, don't re-bump
            const fresh = win.mode === "idle" || win.kind !== kind
            win.kind = kind; win.title = title; win.body = body
            win.level = level ?? -1
            win.mode = win.k.mode
            hideTimer.interval = win.mode === "full" ? 6000 : 2200
            win.eventEnd = Date.now() + hideTimer.interval
            if (win.mode === "full") { win.eventAt = new Date(); lifeAnim.restart(); arrive.restart() }
            hideTimer.restart()
            if (fresh) ["error", "offline", "hot", "battery"].includes(kind) ? island.shake() : island.nudge(win.mode === "full" ? 1 : 0.6)
        }

        // k4-style resting view: the playing app sits on the left with live bars
        readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? null
        readonly property string playerIcon: {
            if (!player) return ""
            const e = DesktopEntries.heuristicLookup(player.desktopEntry || player.identity)
            return e ? Quickshell.iconPath(e.icon, true) : ""
        }

        IpcHandler {
            target: "island"
            function notify(kind: string, title: string, body: string): void { win.pop(kind, title, body) }
            function meter(kind: string, title: string, value: real): void { win.pop(kind, title, "", value) }
            function dismiss(): void { win.mode = "idle" }
            // focus timer: the idle ring becomes a countdown
            function focus(minutes: int): void { win.startFocus(minutes) }
            function focusStop(): void { win.stopFocus() }
            function picker(): void { win.openPicker() }
            function hub(): void { win.openView("picker") }
            function app(name: string): void { win.openView(name) }
        }

        // card countdown 1 -> 0 over its auto-hide time (drawn as the ring around the close button)
        property real life: 1
        property date eventAt: new Date()
        NumberAnimation { id: lifeAnim; target: win; property: "life"; from: 1; to: 0; duration: hideTimer.interval }
        Timer { id: hideTimer; onTriggered: islandHover.hovered || win.dragging ? restart() : win.mode = "idle" }
        // a slider drag can wander outside the island; don't fold the page under it
        property bool dragging: false
        property real soundTouched: 0

        // real trigger: clipboard
        Process {
            id: clip
            property bool primed: false
            running: true
            command: ["wl-paste", "--watch", "sh", "-c",
                "t=$(wl-paste -n -t text 2>/dev/null | head -c 80 | tr '\\n' ' '); echo \"${t:-[image]}\""]
            stdout: SplitParser {
                onRead: line => {
                    // first event is the existing clipboard at startup
                    if (!clip.primed) { clip.primed = true; return }
                    win.pop("copy", "Copied", line)
                }
            }
        }

        // real trigger: charger
        Connections {
            target: UPower
            function onOnBatteryChanged() {
                const pct = Math.round(UPower.displayDevice.percentage * 100) + "%"
                UPower.onBattery ? win.pop("unplug", "On battery", pct)
                                 : win.pop("charging", "Charging", pct)
            }
        }

        // real trigger: workspace switch (replaces the bar's workspace widget visually)
        Connections {
            target: Hyprland
            function onFocusedWorkspaceChanged() {
                // k4: dots replace the idle clock for 1.8s (the big workspace popup stays off)
                if (win.ready) { win.showWs = true; wsTimer.restart() }
            }
            // real trigger: keyboard language ("keyboard-name,Layout name")
            function onRawEvent(event) {
                // "special:whatsapp,eDP-1" when shown, ",eDP-1" when hidden
                if (event.name === "activespecial") {
                    const name = event.data.split(",")[0].replace("special:", "")
                    if (name) win.pop("special", win.prettySpecial(name), "special workspace")
                    else if (win.kind === "special") win.mode = "idle"
                    return
                }
                if (event.name === "activelayout")
                    win.pop("lang", event.data.split(",").slice(1).join(","), "")
            }
        }
        property bool showWs: false
        Timer { id: wsTimer; interval: 1800; onTriggered: win.showWs = false }
        readonly property var specialIcons: ({ whatsapp: "💬", telegram: "✈️", music: "🎵", term: "⌨️", magic: "✦" })
        function prettySpecial(n) {
            const known = { whatsapp: "WhatsApp", telegram: "Telegram" }
            return known[n] ?? n.charAt(0).toUpperCase() + n.slice(1)
        }
        readonly property var wsIds: Hyprland.workspaces.values
            .map(w => w.id).filter(id => id > 0).sort((a, b) => a - b)

        // real trigger: volume / mute
        PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
        Connections {
            target: Pipewire.defaultAudioSource?.audio ?? null
            function onMutedChanged() {
                Pipewire.defaultAudioSource.audio.muted ? win.pop("micoff", "Microphone off", "")
                                                        : win.pop("micon", "Microphone on", "")
            }
        }

        // real trigger: internet up / down (NetworkManager connectivity check)
        Process {
            running: true
            command: ["nmcli", "monitor"]
            stdout: SplitParser {
                onRead: line => {
                    const m = line.match(/Connectivity is now '(\w+)'/)
                    if (!m) return
                    if (m[1] === "full") win.pop("online", "Connected", "internet is back")
                    else if (m[1] === "none") win.pop("offline", "No internet", "network is down")
                    else win.pop("offline", "No internet", "connected, but no internet (" + m[1] + ")")
                }
            }
        }

        // real triggers: CPU temperature (every 10s) + data used today (every 60s)
        property int gbSeen: -1           // whole GB already announced today
        // system page reads these (same 10s loop)
        property int cpuTemp: 0
        property real memUsed: 0          // kB
        property real memTotal: 0
        property real dataToday: 0        // bytes
        function hm(sec) { return sec >= 3600 ? Math.floor(sec / 3600) + "h " + Math.round(sec % 3600 / 60) + "m" : Math.round(sec / 60) + "m" }

        // toggles page: wifi/bluetooth read from the system; DND and keep-awake go through Noctalia
        property bool wifiOn: false
        readonly property bool btOn: Bluetooth.defaultAdapter?.enabled ?? false
        // ponytail: Noctalia exposes no getter for these two, so the island remembers what it set
        property bool dndOn: false
        property bool awakeOn: false
        Process {
            id: radios
            command: ["nmcli", "radio", "wifi"]
            stdout: StdioCollector { onStreamFinished: win.wifiOn = text.trim() === "enabled" }
        }
        Timer { id: radiosLater; interval: 700; onTriggered: radios.running = true }
        onKindChanged: if (kind === "toggles") radios.running = true
        function noctalia(target, fn) {
            Quickshell.execDetached(["sh", "-c", "qs ipc --pid \"$(systemctl --user show -p MainPID --value noctalia-shell.service)\" call " + target + " " + fn])
        }
        property real selfChange: 0

        // side bubble: events that arrive while you're using the island
        property bool sideOn: false
        property string sideKind: "reminder"
        property string sideTitle: ""
        property string sideBody: ""
        function showSide(kind, title, body, ms) {
            sideKind = kind; sideTitle = title; sideBody = body
            sideOn = true
            sideTimer.interval = ms ?? ((kinds[kind]?.mode === "full") ? 5000 : 3000)
            sideTimer.restart()
            sideEnd = Date.now() + sideTimer.interval
        }
        Timer { id: sideTimer; onTriggered: sideHover.hovered ? restart() : win.sideOn = false }

        // event <-> hover handoff: hovering an event splits it out to the side and opens the
        // island for you; leaving the island pulls the event back into the centre for its remaining time
        property real eventEnd: 0
        property real sideEnd: 0
        function splitEvent() {
            showSide(kind, title, body, Math.max(2500, eventEnd - Date.now()))
            mode = "idle"                       // still hovered, so the hover card opens
        }
        function mergeEvent() {
            const left = Math.max(1500, sideEnd - Date.now())
            kind = sideKind; title = sideTitle; body = sideBody; level = -1
            sideOn = false                      // the bubble sinks back under the island...
            mode = k.mode                       // ...while the island swells into the event
            hideTimer.interval = left; hideTimer.restart()
            eventEnd = Date.now() + left
            island.nudge(0.3)
        }
        // small delay so moving between the island and the bubble doesn't count as leaving
        Timer {
            id: leaveCheck; interval: 280
            onTriggered: {
                if (islandHover.hovered || sideHover.hovered) return
                if (win.sideOn) win.mergeEvent()
                else if (win.inApp) { hideTimer.interval = 900; hideTimer.restart() }
            }
        }

        // sound page: brightness level (udev watcher keeps it fresh), outputs, throttled brightnessctl
        property real bright: 0
        Process {
            running: true
            command: ["brightnessctl", "-m"]
            stdout: StdioCollector { onStreamFinished: win.bright = parseInt(text.split(",")[3]) / 100 }
        }
        property real brightWant: -1
        // ponytail: one brightnessctl per 60ms while dragging, not one per mouse move
        Timer {
            id: brightApply; interval: 60
            onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "set", Math.max(1, Math.round(win.brightWant * 100)) + "%"])
        }
        function setBright(v) { bright = v; brightWant = v; if (!brightApply.running) brightApply.start() }
        readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
        function sinkName(n) { return n ? (n.description || n.nickname || n.name).replace(/ (Analog|Digital) Stereo$/, "") : "No output" }
        function nextSink() {
            if (sinks.length < 2) return
            const i = sinks.indexOf(Pipewire.defaultAudioSink)
            Pipewire.preferredDefaultAudioSink = sinks[(i + 1) % sinks.length]
        }
        function toggle(name) {
            selfChange = Date.now()
            hideTimer.restart()
            if (name === "wifi") { Quickshell.execDetached(["nmcli", "radio", "wifi", wifiOn ? "off" : "on"]); radiosLater.restart() }
            else if (name === "bt") { if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !btOn }
            else if (name === "mic") { const a = Pipewire.defaultAudioSource?.audio; if (a) a.muted = !a.muted }
            else if (name === "dnd") { dndOn = !dndOn; noctalia("notifications", dndOn ? "enableDND" : "disableDND") }
            else if (name === "awake") { awakeOn = !awakeOn; noctalia("idleInhibitor", awakeOn ? "enable" : "disable") }
        }
        property bool hotArmed: true      // re-arms once the CPU cools down
        Process {
            running: true
            command: ["sh", "-c",
                "t=$(grep -l '^coretemp$' /sys/class/hwmon/*/name | head -1); t=${t%/name}/temp1_input; i=0; " +
                "while :; do echo \"temp $(( $(cat $t) / 1000 ))\"; " +
                "awk '/MemTotal/{t=$2}/MemAvailable/{a=$2}END{print \"mem\", t-a, t}' /proc/meminfo; " +
                "[ $((i % 6)) -eq 0 ] && echo \"data $(vnstat -i wlan0 --oneline b 2>/dev/null | cut -d';' -f6)\"; " +
                "i=$((i + 1)); sleep 10; done"]
            stdout: SplitParser {
                onRead: line => {
                    const [what, raw, raw2] = line.split(" ")
                    if (what === "mem") { win.memUsed = +raw; win.memTotal = +raw2; return }
                    const v = +raw
                    if (!raw || isNaN(v)) return
                    if (what === "temp") {
                        win.cpuTemp = v
                        if (v >= 95 && win.hotArmed) { win.hotArmed = false; win.pop("hot", "CPU is hot", v + "°C") }
                        else if (v < 85) win.hotArmed = true
                    } else if (what === "data") {
                        win.dataToday = v
                        const gb = Math.floor(v / 1e9)
                        // first reading (or a new day) only sets the baseline
                        if (win.gbSeen < 0 || gb < win.gbSeen) win.gbSeen = gb
                        else if (gb > win.gbSeen) {
                            win.gbSeen = gb
                            win.pop("data", gb + " GB used today", (v / 1e9).toFixed(2) + " GB")
                        }
                    }
                }
            }
        }

        // real trigger: brightness (sysfs has no inotify, udev does)
        Process {
            running: true
            command: ["sh", "-c", "d=$(echo /sys/class/backlight/* | cut -d' ' -f1); " +
                "stdbuf -oL udevadm monitor --udev --subsystem-match=backlight | while read -r l; do " +
                "case $l in *change*) echo $(( $(cat $d/brightness) * 100 / $(cat $d/max_brightness) ));; esac; done"]
            stdout: SplitParser { onRead: v => { win.bright = (+v) / 100; win.pop("brightness", "Brightness", "", win.bright) } }
        }
        Connections {
            target: Pipewire.defaultAudioSink?.audio ?? null
            function onVolumeChanged() { win.showVolume() }
            function onMutedChanged() { win.showVolume() }
        }
        function showVolume() {
            const a = Pipewire.defaultAudioSink.audio
            a.muted ? pop("muted", "Muted", "", 0) : pop("volume", "Volume", "", Math.min(1, a.volume))
        }

        // real trigger: new song on any playing player
        Instantiator {
            model: Mpris.players
            Connections {
                required property var modelData
                target: modelData
                function onTrackTitleChanged() {
                    if (modelData.isPlaying && modelData.trackTitle)
                        win.pop("music", modelData.trackTitle, modelData.trackArtist || modelData.identity)
                }
            }
        }

        function startFocus(minutes) {
            focusTotal = minutes * 60
            focusEnd = Date.now() + minutes * 60000
            focusTick()
            pop("focus", "Focus · " + minutes + " min", "go — the ring counts down")
        }
        function stopFocus() {
            focusEnd = 0; focusLeft = 0
            pop("focus", "Focus stopped", "")
        }
        // hover the island, two-finger swipe sideways to page: clock -> timer -> weather -> media -> sound -> system -> toggles -> power
        readonly property var pages: ["clock", "picker", "weather", "media", "sound", "system", "toggles", "power"]
        readonly property var apps: pages.slice(1)
        readonly property int page: inApp ? pages.indexOf(kind) : 0
        property int swipeDir: 1          // +1 next page (enters from the right), -1 previous
        function goPage(i) {
            i = Math.max(0, Math.min(pages.length - 1, i))
            if (i === page) return
            swipeDir = i > page ? 1 : -1
            if (i === 0) { mode = "idle"; return }   // still hovered, so the clock card shows
            openView(pages[i])
        }
        readonly property bool inApp: mode === "full" && apps.includes(kind)
        function openView(k) {
            kind = k; title = ""; body = ""; level = -1
            mode = "full"
            hideTimer.interval = 10000
            hideTimer.restart()
            island.nudge(0.3)
        }
        function openPicker() { openView("picker") }

        // media: the playing player, else whichever one exists (so paused music stays controllable)
        readonly property var media: player ?? Mpris.players.values[0] ?? null

        // weather: read Noctalia's cache (Cairo, refreshed by Noctalia), no extra network calls
        property var wx: null
        FileView {
            path: Quickshell.env("HOME") + "/.cache/noctalia/location.json"
            watchChanges: true
            onFileChanged: reload()
            onLoaded: { try { win.wx = JSON.parse(text()).weather } catch (e) { win.wx = null } }
        }
        // WMO weather code -> [icon, words]
        function wmo(c, day) {
            if (c === 0) return [day ? "☀️" : "🌙", "Clear"]
            if (c <= 2) return [day ? "⛅" : "☁️", "Partly cloudy"]
            if (c === 3) return ["☁️", "Cloudy"]
            if (c <= 48) return ["🌫", "Fog"]
            if (c <= 57) return ["🌦", "Drizzle"]
            if (c <= 67) return ["🌧", "Rain"]
            if (c <= 77) return ["❄️", "Snow"]
            if (c <= 82) return ["🌦", "Showers"]
            return ["⛈", "Thunderstorm"]
        }
        readonly property var wNow: wx ? wmo(wx.current_weather.weathercode, wx.current_weather.is_day) : ["–", "No data"]
        readonly property string wTemp: wx ? Math.round(wx.current_weather.temperature) + "°" : "–"

        // focus timer state (seconds); ring + label in the idle view read these
        property real focusEnd: 0
        property int focusTotal: 0
        property int focusLeft: 0
        readonly property bool focusing: focusLeft > 0
        function focusTick() {
            if (!focusEnd) return
            focusLeft = Math.max(0, Math.round((focusEnd - Date.now()) / 1000))
            if (focusLeft === 0) {
                focusEnd = 0
                pop("focus", "Focus done", Math.round(focusTotal / 60) + " min — take a break")
            }
        }
        // ponytail: 1s tick only while a focus session runs
        Timer { interval: 1000; repeat: true; running: win.focusEnd > 0; onTriggered: win.focusTick() }

        // real trigger: low battery at 20 / 10 / 5 %, once each per discharge
        property int batWarned: 100
        Connections {
            target: UPower.displayDevice
            function onPercentageChanged() {
                const p = Math.round(UPower.displayDevice.percentage * 100)
                if (!UPower.onBattery) { win.batWarned = 100; return }
                const th = [5, 10, 20].find(t => p <= t)
                if (th && th < win.batWarned) {
                    win.batWarned = th
                    win.pop("battery", "Battery " + p + "%", th === 5 ? "plug in now" : "find a charger")
                }
            }
        }

        // ponytail: seconds only while hovered, minutes otherwise (battery)
        SystemClock { id: clock; precision: win.hovered ? SystemClock.Seconds : SystemClock.Minutes }

        Item {
            id: island
            readonly property int wing: 16
            // body = the visible black part, without the wings
            readonly property real bodyW: win.mode === "full" ? 440
                                        : win.mode === "compact" ? 290
                                        : win.hovered ? 330
                                        : 136
            readonly property real bodyH: win.mode === "full" ? (["weather", "system", "toggles", "sound", "power"].includes(win.kind) || !win.inApp ? 100 : 86)
                                        : win.mode === "compact" ? 48
                                        : win.hovered ? 84 : 34

            // at rest the content sits level with the capsules (10px below the edge)
            property real contentTop: 0
            Behavior on contentTop { Spring {} }
            // gestures (k4 timing): push stretches the body down, sway shakes it sideways
            property real push: 0
            property real sway: 0

            // event card tint (see the silhouette's fillGradient)
            readonly property color tint: win.k.color
            property real tintAmt: win.mode === "full" && !win.inApp ? 1 : 0
            Behavior on tintAmt { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }

            // liquid size: springs keep momentum when the target changes mid-move
            property real bw: bodyW
            property real bh: bodyH
            Behavior on bw { SpringAnimation { spring: 4.2; damping: 0.42; epsilon: 0.2 } }
            Behavior on bh { SpringAnimation { spring: 4.6; damping: 0.45; epsilon: 0.2 } }
            // a lazier copy of the size; the difference is the "speed" that squashes the drop
            property real bwLag: bodyW
            property real bhLag: bodyH
            Behavior on bwLag { SpringAnimation { spring: 2.4; damping: 0.6; epsilon: 0.2 } }
            Behavior on bhLag { SpringAnimation { spring: 2.4; damping: 0.6; epsilon: 0.2 } }
            // growing wide -> a bit flatter, growing tall -> a bit narrower (volume stays, like liquid)
            readonly property real squishX: Math.max(-0.06, Math.min(0.06, (bw - bwLag) / 900 - (bh - bhLag) / 500))

            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            width: bw + wing * 2
            height: bh + push
            transform: [
                Translate { x: island.sway },
                // hangs from the top edge, so squash from the top-centre
                Scale { origin.x: island.width / 2; origin.y: 0; xScale: 1 + island.squishX; yScale: 1 - island.squishX * 0.8 }
            ]

            function nudge(f) { shakeAnim.stop(); sway = 0; nudgeAnim.f = f; nudgeAnim.restart() }
            function shake() { nudgeAnim.stop(); push = 0; shakeAnim.restart() }
            SequentialAnimation {
                id: nudgeAnim
                property real f: 1
                NumberAnimation { target: island; property: "push"; to: 26 * nudgeAnim.f; duration: 150; easing.type: Easing.OutQuad }
                NumberAnimation { target: island; property: "push"; to: 0; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.4 }
            }
            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: island; property: "sway"; to: -8; duration: 40 }
                NumberAnimation { target: island; property: "sway"; to: 7; duration: 70 }
                NumberAnimation { target: island; property: "sway"; to: -5; duration: 70 }
                NumberAnimation { target: island; property: "sway"; to: 3; duration: 60 }
                NumberAnimation { target: island; property: "sway"; to: 0; duration: 60; easing.type: Easing.OutQuad }
            }

            // silhouette: wing ⌒ body ⌒ wing, flush with the top edge
            Shape {
                anchors.fill: parent
                // GPU curve renderer: no re-tessellation + MSAA layer per frame (that was the stutter)
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    id: p
                    // event cards tint the island itself (a separate overlay left black wedges at the curves)
                    fillGradient: LinearGradient {
                        x1: 0; y1: 0; x2: p.w * 0.6; y2: 0
                        GradientStop { position: 0; color: Qt.rgba(island.tint.r * 0.3 * island.tintAmt, island.tint.g * 0.3 * island.tintAmt, island.tint.b * 0.3 * island.tintAmt, 1) }
                        GradientStop { position: 1; color: "black" }
                    }
                    strokeWidth: 0
                    strokeColor: "transparent"
                    readonly property real w: island.width
                    readonly property real h: island.height
                    // clamp so arcs never cross on tiny sizes
                    readonly property real g: Math.min(island.wing, h / 2, w / 6)
                    readonly property real r: Math.max(0, Math.min(32, h / 2, w / 3 - g))

                    startX: 0; startY: 0
                    PathArc { x: p.g; y: p.g; radiusX: p.g; radiusY: p.g; direction: PathArc.Clockwise }
                    PathLine { x: p.g; y: p.h - p.r }
                    PathArc { x: p.g + p.r; y: p.h; radiusX: p.r; radiusY: p.r; direction: PathArc.Counterclockwise }
                    PathLine { x: p.w - p.g - p.r; y: p.h }
                    PathArc { x: p.w - p.g; y: p.h - p.r; radiusX: p.r; radiusY: p.r; direction: PathArc.Counterclockwise }
                    PathLine { x: p.w - p.g; y: p.g }
                    PathArc { x: p.w; y: 0; radiusX: p.g; radiusY: p.g; direction: PathArc.Clockwise }
                    PathLine { x: 0; y: 0 }
                }
            }

            // passive: stays hovered over chips and buttons too (keeps the page open)
            HoverHandler {
                id: islandHover
                // leaving a page: fold back soon instead of waiting the full 10s
                onHoveredChanged: {
                    if (hovered) { if (win.mode !== "idle" && !win.inApp) win.splitEvent() }
                    else leaveCheck.restart()
                }
            }

            MouseArea {
                id: tap
                anchors.fill: parent
                anchors.leftMargin: island.wing; anchors.rightMargin: island.wing
                hoverEnabled: true
                // two-finger horizontal swipe: one page per swipe, fires on the 1st-2nd event.
                // angleDelta (~80 per touchpad event) not pixelDelta (~7): pixel needed 6+ events = lag
                property real acc: 0
                property bool stepped: false
                onWheel: wheel => {
                    const dx = wheel.angleDelta.x
                    if (dx === 0 || (win.mode !== "idle" && !win.inApp)) return
                    swipeEnd.restart()
                    if (stepped) return
                    acc += dx
                    if (Math.abs(acc) < 70) return
                    win.goPage(win.page + (acc < 0 ? 1 : -1))
                    stepped = true
                }
                // fingers lifted (no events for 160ms): next swipe may turn a page again
                Timer { id: swipeEnd; interval: 160; onTriggered: { tap.acc = 0; tap.stepped = false } }
                // no click-to-open; a click only dismisses a notification
                onClicked: if (win.mode !== "idle" && !win.inApp) win.mode = "idle"
            }

            // content lives inside the body, never under the wings
            Item {
                id: content
                anchors.fill: parent
                anchors.leftMargin: island.wing; anchors.rightMargin: island.wing
                anchors.bottomMargin: island.push
                anchors.topMargin: island.contentTop
                clip: true

                // each view: spring scale + blur-to-sharp, Apple style
                component View: Item {
                    id: viewRoot
                    property bool on: false
                    anchors.fill: parent
                    opacity: on ? 1 : 0
                    scale: on ? 1 : 0.82
                    visible: opacity > 0.01
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: on ? 80 : 0 }
                            NumberAnimation { duration: on ? 240 : 110; easing.type: Easing.OutCubic }
                        }
                    }
                    Behavior on scale { SpringAnimation { spring: 3.2; damping: 0.32; epsilon: 0.005 } }
                    // pages flow in from the swipe side and out the other, blurred while moving
                    transform: Translate { x: (1 - viewRoot.opacity) * 36 * win.swipeDir * (viewRoot.on ? 1 : -1) }
                    layer.enabled: opacity < 1
                    layer.effect: MultiEffect { blurEnabled: true; blurMax: 24; blur: 1 - parent.opacity }
                }

                readonly property string t: Qt.formatTime(clock.date, "hhmmss")
                readonly property real day: (clock.hours * 3600 + clock.minutes * 60 + clock.seconds) / 86400

                // idle: one pulsing dot left, clock centre (clock is `morph`). Nothing else.
                View {
                    on: win.mode === "idle" && !win.hovered
                    Item {
                        id: dot
                        x: 15; anchors.verticalCenter: parent.verticalCenter
                        width: 7; height: 7
                        // colour says what's going on: music, focus timer, or just alive
                        readonly property color c: win.focusing ? "#30d158" : win.player ? "#ff375f" : "#ffb691"
                        readonly property int beat: win.player ? 900 : 1800
                        // ripple: a ring that grows out of the dot and fades
                        Rectangle {
                            anchors.centerIn: parent
                            width: 7; height: 7; radius: 3.5
                            color: "transparent"; border.color: dot.c; border.width: 1.2
                            ParallelAnimation on scale {
                                running: win.mode === "idle"; loops: Animation.Infinite
                                NumberAnimation { from: 1; to: 2.8; duration: dot.beat; easing.type: Easing.OutCubic }
                            }
                            NumberAnimation on opacity {
                                running: win.mode === "idle"; loops: Animation.Infinite
                                from: 0.8; to: 0; duration: dot.beat; easing.type: Easing.OutCubic
                            }
                        }
                        Rectangle {
                            anchors.fill: parent; radius: 3.5; color: dot.c
                            Behavior on color { ColorAnimation { duration: 300 } }
                            SequentialAnimation on opacity {
                                running: win.mode === "idle"; loops: Animation.Infinite
                                NumberAnimation { to: 0.55; duration: dot.beat / 2; easing.type: Easing.InOutSine }
                                NumberAnimation { to: 1; duration: dot.beat / 2; easing.type: Easing.InOutSine }
                            }
                        }
                    }
                    // workspace dots stand in for the clock for a moment after a switch
                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        opacity: win.showWs ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Repeater {
                            model: win.wsIds
                            Rectangle {
                                readonly property bool active: modelData === Hyprland.focusedWorkspace?.id
                                anchors.verticalCenter: parent.verticalCenter
                                height: 5; radius: 2.5
                                width: active ? 16 : 5
                                color: active ? "white" : "#3a3a3c"
                                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                                Behavior on color { ColorAnimation { duration: 200 } }
                            }
                        }
                    }
                }

                // ONE clock for idle and hover: it flies from small+centered
                // to big+left instead of crossfading. m: 0 idle .. 1 hover.
                Row {
                    id: morph
                    property real m: win.hovered ? 1 : 0
                    Behavior on m { SpringAnimation { spring: 3.0; damping: 0.30; epsilon: 0.002 } }
                    readonly property real small: 16 / 38   // idle size / hover size
                                        readonly property color ink: "white"
                    readonly property real s: small + (1 - small) * m
                    transformOrigin: Item.TopLeft
                    // gone: 0 showing .. 1 pushed away by a notification
                    property real gone: win.mode === "idle" ? 0 : 1
                    Behavior on gone { SpringAnimation { spring: 4; damping: 0.4; epsilon: 0.002 } }
                    scale: s * (1 - 0.35 * gone)
                    readonly property real restX: (content.width - width * scale) / 2 * (1 - m) + 22 * m
                    x: restX + (44 - restX) * gone
                    y: (content.height - height * scale) / 2
                    opacity: win.mode === "idle" && !(win.showWs && !win.hovered) ? 1 : 0
                    Behavior on opacity {
                        SequentialAnimation {
                            PauseAnimation { duration: win.mode === "idle" ? 40 : 0 }
                            NumberAnimation { duration: win.mode === "idle" ? 240 : 200; easing.type: Easing.OutCubic }
                        }
                    }
                    layer.enabled: opacity < 1
                    layer.effect: MultiEffect { blurEnabled: true; blurMax: 20; blur: 1 - morph.opacity }
                    spacing: -2   // Red Hat digits sit in wide "0"-sized boxes; pull them together

                    Digit { value: +content.t[0]; font.family: win.clockFont; font.pixelSize: 38; font.variableAxes: { "wght": 900 } ; color: morph.ink }
                    Digit { value: +content.t[1]; font.family: win.clockFont; font.pixelSize: 38; font.variableAxes: { "wght": 900 } ; color: morph.ink }
                    Text {
                        text: ":"; font.family: win.clockFont; font.pixelSize: 38; font.variableAxes: { "wght": 900 }
                        color: win.hovered ? "#ff9f0a" : "#ffb691"
                        Behavior on color { ColorAnimation { duration: 300 } }
                        // colon breathes once a second (only ticks while hovered)
                        opacity: win.hovered && clock.seconds % 2 ? 0.35 : 1
                        Behavior on opacity { NumberAnimation { duration: 400; easing.type: Easing.InOutSine } }
                    }
                    Digit { value: +content.t[2]; font.family: win.clockFont; font.pixelSize: 38; font.variableAxes: { "wght": 900 } ; color: morph.ink }
                    Digit { value: +content.t[3]; font.family: win.clockFont; font.pixelSize: 38; font.variableAxes: { "wght": 900 } ; color: morph.ink }
                }

                // hover: seconds + date card + day progress (clock is `morph`)
                View {
                    on: win.hovered
                    readonly property real day: content.day

                    Row {
                        x: 22 + morph.width + 6
                        y: (content.height - morph.height) / 2 + morph.height - height - 6
                        Digit { value: +content.t[4]; color: "#ff9f0a"; font.family: win.clockFont; font.pixelSize: 16; font.variableAxes: { "wght": 650 } }
                        Digit { value: +content.t[5]; color: "#ff9f0a"; font.family: win.clockFont; font.pixelSize: 16; font.variableAxes: { "wght": 650 } }
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right; anchors.rightMargin: 22
                        spacing: 3
                        Text {
                            anchors.right: parent.right
                            text: Qt.formatDate(clock.date, "dddd").toUpperCase()
                            color: "#ff9f0a"; font.family: win.ff; font.pixelSize: 11; font.weight: Font.Bold
                            font.letterSpacing: 2.5
                        }
                        Text {
                            anchors.right: parent.right
                            text: Qt.formatDate(clock.date, "d MMMM")
                            color: "white"; font.family: win.ff; font.pixelSize: 18; font.weight: Font.DemiBold
                        }
                        // how much of today is gone
                        Item {
                            anchors.right: parent.right
                            width: 110; height: 4
                            Rectangle { anchors.fill: parent; radius: 2; color: "#2c2c2e" }
                            Rectangle {
                                height: parent.height; radius: 2
                                width: parent.width * parent.parent.parent.day
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0; color: "#ff375f" }
                                    GradientStop { position: 1; color: "#ff9f0a" }
                                }
                            }
                        }
                        Text {
                            anchors.right: parent.right
                            text: Math.round(parent.parent.day * 100) + "% of today"
                            color: "#8e8e93"; font.family: win.ff; font.pixelSize: 10
                        }
                    }
                }

                // compact: icon left, text right (like AirPods / charging)
                View {
                    id: cview
                    on: win.mode === "compact"
                    scale: 1
                    // distance from the clock's spot (centre) to the left slot
                    readonly property real fromClock: width / 2 - 70
                    property real p: on ? 1 : 0
                    Behavior on p { SpringAnimation { spring: 3.4; damping: 0.34; epsilon: 0.002 } }
                    Text {
                        anchors.left: parent.left; anchors.leftMargin: 14
                        transform: Translate { x: (1 - cview.p) * cview.fromClock }
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.kind === "volume" ? (win.level < 0.34 ? "🔈" : win.level < 0.67 ? "🔉" : "🔊")
                            : win.kind === "special" ? (win.specialIcons[win.title.toLowerCase()] ?? "✦")
                            : win.k.icon
                        font.family: win.ff; font.pixelSize: 16
                        visible: win.kind !== "workspace"
                    }
                    readonly property bool rich: win.level >= 0 || win.kind === "workspace"
                    // rich: title left, widget right
                    Text {
                        visible: win.level >= 0
                        transform: Translate { x: (1 - cview.p) * cview.fromClock }
                        anchors.left: parent.left; anchors.leftMargin: 44
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.title
                        color: win.k.color; font.family: win.ff; font.pixelSize: 13; font.weight: Font.DemiBold
                    }
                    // meter (volume, brightness, ...)
                    Row {
                        visible: win.level >= 0
                        anchors.right: parent.right; anchors.rightMargin: 16
                        transform: Translate { x: -(1 - cview.p) * 22 }
                        // right side waits until the title has passed
                        opacity: Math.max(0, Math.min(1, (cview.p - 0.55) / 0.45))
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Item {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 110; height: 6
                            Rectangle { anchors.fill: parent; radius: 3; color: "#2c2c2e" }
                            Rectangle {
                                height: parent.height; radius: 3; color: win.k.color
                                width: parent.width * Math.max(0, win.level)
                                Behavior on width { Spring {} }
                            }
                        }
                        Text {
                            width: 34; horizontalAlignment: Text.AlignRight
                            text: Math.round(win.level * 100) + "%"
                            color: "#a1a1a6"; font.family: win.ff; font.pixelSize: 12; font.features: { "tnum": 1 }
                        }
                    }
                    // workspace: big rolling number left, quiet dots right
                    Row {
                        visible: win.kind === "workspace"
                        anchors.left: parent.left; anchors.leftMargin: 16
                        transform: Translate { x: (1 - cview.p) * cview.fromClock }
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            Repeater {
                                model: win.body.split("")
                                Digit { value: +modelData; color: "#ffb691"; font.pixelSize: 22; font.weight: Font.Bold }
                            }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 0
                            Text {
                                text: "WORKSPACE"
                                color: "#8e8e93"; font.family: win.ff; font.pixelSize: 10
                                font.weight: Font.DemiBold; font.letterSpacing: 1.6
                            }
                        }
                    }
                    Row {
                        visible: win.kind === "workspace"
                        anchors.right: parent.right; anchors.rightMargin: 18
                        transform: Translate { x: -(1 - cview.p) * 22 }
                        // right side waits until the title has passed
                        opacity: Math.max(0, Math.min(1, (cview.p - 0.55) / 0.45))
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Repeater {
                            model: win.wsIds.includes(+win.body) ? win.wsIds
                                 : win.wsIds.concat([+win.body]).sort((a, b) => a - b)
                            Rectangle {
                                readonly property bool active: modelData === +win.body
                                anchors.verticalCenter: parent.verticalCenter
                                height: 6; radius: 3
                                width: active ? 22 : 6
                                color: active ? "#ffb691" : "#3a3a3c"
                                Behavior on width { Spring {} }
                                Behavior on color { ColorAnimation { duration: 220 } }
                            }
                        }
                    }
                    Text {
                        visible: !parent.rich
                        anchors.left: parent.left; anchors.leftMargin: 44
                        anchors.right: parent.right; anchors.rightMargin: 16
                        transform: Translate { x: (1 - cview.p) * cview.fromClock }
                        anchors.verticalCenter: parent.verticalCenter
                        elide: Text.ElideRight
                        textFormat: Text.StyledText
                        text: win.body ? win.title + "  <font color='#8e8e93'>" + win.body.replace(/</g, "&lt;") + "</font>" : win.title
                        color: win.k.color; font.family: win.ff; font.pixelSize: 13; font.weight: Font.DemiBold
                    }
                }

                // page dots: where you are in the swipe
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom; anchors.bottomMargin: 6
                    spacing: 4
                    opacity: win.hovered || win.inApp ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 200 } }
                    Repeater {
                        model: win.pages.length
                        Rectangle {
                            required property int index
                            height: 4; radius: 2
                            width: index === win.page ? 12 : 4
                            color: index === win.page ? "white" : "#48484a"
                            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        }
                    }
                }

                // weather: now on the left, next three days on the right
                View {
                    on: win.mode === "full" && win.kind === "weather"
                    Row {
                        x: 22; anchors.verticalCenter: parent.verticalCenter
                        spacing: 12
                        Text { anchors.verticalCenter: parent.verticalCenter; text: win.wNow[0]; font.pixelSize: 34 }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            Text { text: win.wTemp; color: "white"; font.family: win.ff; font.pixelSize: 28; font.weight: Font.Bold }
                            Text {
                                text: win.wNow[1] + (win.wx ? "  ·  ↑" + Math.round(win.wx.daily.temperature_2m_max[0]) + "° ↓" + Math.round(win.wx.daily.temperature_2m_min[0]) + "°" : "")
                                color: "#a1a1a6"; font.family: win.ff; font.pixelSize: 12
                            }
                        }
                    }
                    Row {
                        anchors.right: parent.right; anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 14
                        Repeater {
                            model: win.wx ? [1, 2, 3] : []
                            Column {
                                required property int modelData
                                spacing: 2
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Qt.formatDate(new Date(win.wx.daily.time[modelData]), "ddd").toUpperCase()
                                    color: "#8e8e93"; font.family: win.ff; font.pixelSize: 10; font.weight: Font.DemiBold; font.letterSpacing: 1.2
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: win.wmo(win.wx.daily.weathercode[modelData], 1)[0]; font.pixelSize: 18
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: Math.round(win.wx.daily.temperature_2m_max[modelData]) + "°"
                                    color: "white"; font.family: win.ff; font.pixelSize: 12; font.weight: Font.DemiBold
                                }
                            }
                        }
                    }
                }

                // media: art + track left, controls right
                View {
                    on: win.mode === "full" && win.kind === "media"
                    Row {
                        x: 22; anchors.verticalCenter: parent.verticalCenter
                        spacing: 12
                        Rectangle {
                            width: 50; height: 50; radius: 12; color: "#1c1c1e"; clip: true
                            anchors.verticalCenter: parent.verticalCenter
                            Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; source: win.media?.trackArtUrl ?? "" }
                            IconImage {
                                anchors.centerIn: parent; implicitSize: 26
                                source: win.playerIcon; visible: !win.media?.trackArtUrl
                            }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text {
                                width: 190; elide: Text.ElideRight
                                text: win.media?.trackTitle ?? ""; color: "white"
                                font.family: win.ff; font.pixelSize: 15; font.weight: Font.Bold
                            }
                            Text {
                                width: 190; elide: Text.ElideRight
                                text: win.media ? (win.media.trackArtist || win.media.identity) : ""
                                color: "#a1a1a6"; font.family: win.ff; font.pixelSize: 12
                            }
                        }
                    }
                    Row {
                        anchors.right: parent.right; anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Repeater {
                            model: [
                                { t: "⏮", go: () => win.media?.previous(), ok: win.media?.canGoPrevious ?? false },
                                { t: win.media?.isPlaying ? "⏸" : "▶", go: () => win.media?.togglePlaying(), ok: true, big: true },
                                { t: "⏭", go: () => win.media?.next(), ok: win.media?.canGoNext ?? false }
                            ]
                            Rectangle {
                                id: mb
                                required property var modelData
                                width: modelData.big ? 42 : 34; height: width; radius: width / 2
                                anchors.verticalCenter: parent.verticalCenter
                                color: modelData.big ? "white" : mh.hovered ? "#2c2c2e" : "#1c1c1e"
                                opacity: modelData.ok ? 1 : 0.35
                                scale: ma.pressed ? 0.9 : 1
                                Behavior on scale { Spring {} }
                                Text {
                                    anchors.centerIn: parent; text: mb.modelData.t
                                    color: mb.modelData.big ? "black" : "white"
                                    font.family: win.ff; font.pixelSize: mb.modelData.big ? 16 : 13
                                }
                                HoverHandler { id: mh }
                                MouseArea { id: ma; anchors.fill: parent; enabled: mb.modelData.ok; onClicked: mb.modelData.go() }
                            }
                        }
                    }
                }

                // system + toggles share one card: icon + label on top, big value, thin meter
                component Card: Rectangle {
                    id: card
                    property string icon
                    property string label
                    property string value
                    property real frac: -1          // 0..1 shows the meter
                    property color accent: "white"
                    width: 98; height: 66; radius: 16; color: "#1c1c1e"
                    Row {
                        x: 11; y: 10; spacing: 5
                        Text { text: card.icon; color: card.accent; font.family: win.iconFont; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
                        Text {
                            text: card.label; color: "#8e8e93"; anchors.verticalCenter: parent.verticalCenter
                            font.family: win.ff; font.pixelSize: 9; font.weight: Font.DemiBold; font.letterSpacing: 1.1
                        }
                    }
                    Text {
                        x: 11; y: 27; width: parent.width - 22; elide: Text.ElideRight
                        text: card.value; color: "white"
                        font.family: win.ff; font.pixelSize: 17; font.weight: Font.Bold; font.features: { "tnum": 1 }
                    }
                    Rectangle {
                        visible: card.frac >= 0
                        x: 11; y: 53; width: parent.width - 22; height: 3; radius: 1.5; color: "#3a3a3c"
                        Rectangle {
                            height: parent.height; radius: 1.5; color: card.accent
                            width: parent.width * Math.max(0, Math.min(1, card.frac))
                            Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                        }
                    }
                }

                // system: four live numbers
                View {
                    on: win.mode === "full" && win.kind === "system"
                    Row {
                        anchors.centerIn: parent; anchors.verticalCenterOffset: -5
                        spacing: 8
                        Card {
                            icon: win.ic(0xF0EE0); label: "CPU"
                            value: win.cpuTemp ? win.cpuTemp + "°C" : "–"
                            frac: win.cpuTemp / 100
                            accent: win.cpuTemp >= 85 ? "#ff453a" : win.cpuTemp >= 70 ? "#ff9f0a" : "#30d158"
                        }
                        Card {
                            icon: win.ic(0xF035B); label: "RAM"
                            value: win.memTotal ? (win.memUsed / 1048576).toFixed(1) + " GB" : "–"
                            frac: win.memTotal ? win.memUsed / win.memTotal : 0
                            accent: "#0a84ff"
                        }
                        Card {
                            readonly property real pct: UPower.displayDevice.percentage
                            icon: win.ic(UPower.onBattery ? 0xF0079 : 0xF0084)
                            label: UPower.onBattery ? (UPower.displayDevice.timeToEmpty > 0 ? win.hm(UPower.displayDevice.timeToEmpty) + " LEFT" : "BATTERY")
                                                    : (UPower.displayDevice.timeToFull > 0 ? "FULL " + win.hm(UPower.displayDevice.timeToFull) : "CHARGING")
                            value: Math.round(pct * 100) + "%"
                            frac: pct
                            accent: UPower.onBattery && pct <= 0.2 ? "#ff453a" : "#30d158"
                        }
                        Card {
                            icon: win.ic(0xF06F3); label: "TODAY"
                            value: (win.dataToday / 1e9).toFixed(2) + " GB"
                            accent: "#64d2ff"
                        }
                    }
                }

                // toggles: control-centre pills, filled with the accent when on
                View {
                    on: win.mode === "full" && win.kind === "toggles"
                    Row {
                        anchors.centerIn: parent; anchors.verticalCenterOffset: -5
                        spacing: 8
                        Repeater {
                            // Bluetooth pill only when a bluez adapter exists (the service is off on purpose)
                            model: [
                                { id: "wifi", i: win.wifiOn ? 0xF05A9 : 0xF05AA, l: "Wi-Fi", on: win.wifiOn, c: "#0a84ff" },
                                { id: "bt", i: win.btOn ? 0xF00AF : 0xF00B2, l: "Bluetooth", on: win.btOn, c: "#0a84ff" },
                                { id: "mic", i: Pipewire.defaultAudioSource?.audio?.muted ? 0xF036D : 0xF036C, l: "Mic",
                                  on: !(Pipewire.defaultAudioSource?.audio?.muted ?? true), c: "#30d158" },
                                { id: "dnd", i: 0xF0F65, l: "Silent", on: win.dndOn, c: "#5e5ce6" },
                                { id: "awake", i: 0xF0176, l: "Awake", on: win.awakeOn, c: "#ff9f0a" }
                            ].filter(t => t.id !== "bt" || Bluetooth.defaultAdapter)
                            Rectangle {
                                id: tg
                                required property var modelData
                                width: 78; height: 66; radius: 18
                                color: modelData.on ? modelData.c : th.hovered ? "#2c2c2e" : "#1c1c1e"
                                Behavior on color { ColorAnimation { duration: 180 } }
                                scale: tp.pressed ? 0.93 : 1
                                Behavior on scale { Spring {} }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter; y: 11
                                    text: win.ic(tg.modelData.i)
                                    color: tg.modelData.on ? "white" : "#a1a1a6"
                                    font.family: win.iconFont; font.pixelSize: 22
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter; y: 42
                                    text: tg.modelData.l
                                    color: tg.modelData.on ? "white" : "#8e8e93"
                                    font.family: win.ff; font.pixelSize: 10; font.weight: Font.DemiBold
                                }
                                HoverHandler { id: th }
                                MouseArea { id: tp; anchors.fill: parent; onClicked: win.toggle(tg.modelData.id) }
                            }
                        }
                    }
                }

                // slider: icon, track you can drag or click, percent
                component Slider: Item {
                    id: sl
                    property string icon
                    property real value: 0
                    property color accent: "white"
                    property bool dim: false        // muted: keep the level, grey it out
                    signal moved(real v)
                    signal iconClicked()
                    onMoved: win.soundTouched = Date.now()
                    onIconClicked: win.soundTouched = Date.now()
                    width: 280; height: 26
                    Text {
                        id: slIcon
                        anchors.verticalCenter: parent.verticalCenter
                        width: 22; text: sl.icon; color: sl.dim ? "#ff453a" : "#a1a1a6"
                        font.family: win.iconFont; font.pixelSize: 15
                        MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: sl.iconClicked() }
                    }
                    Item {
                        id: track
                        anchors.left: slIcon.right; anchors.leftMargin: 6
                        anchors.right: slPct.left; anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        height: drag.pressed ? 10 : 8
                        Behavior on height { NumberAnimation { duration: 120 } }
                        Rectangle { anchors.fill: parent; radius: height / 2; color: "#2c2c2e" }
                        Rectangle {
                            height: parent.height; radius: height / 2; color: sl.dim ? "#48484a" : sl.accent
                            width: Math.max(height, parent.width * Math.max(0, Math.min(1, sl.value)))
                        }
                        MouseArea {
                            id: drag
                            anchors.fill: parent; anchors.margins: -8
                            function at(x) { return Math.max(0, Math.min(1, (x - 8) / track.width)) }
                            onPressed: m => sl.moved(at(m.x))
                            onPositionChanged: m => { if (pressed) sl.moved(at(m.x)) }
                            onPressedChanged: win.dragging = pressed
                        }
                    }
                    Text {
                        id: slPct
                        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                        width: 36; horizontalAlignment: Text.AlignRight
                        text: Math.round(sl.value * 100) + "%"; color: "#a1a1a6"
                        font.family: win.ff; font.pixelSize: 12; font.features: { "tnum": 1 }
                    }
                }

                // sound: volume + brightness on the left, output switch on the right
                View {
                    on: win.mode === "full" && win.kind === "sound"
                    Column {
                        x: 20; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -5
                        spacing: 10
                        Slider {
                            readonly property var a: Pipewire.defaultAudioSink?.audio ?? null
                            icon: win.ic(a?.muted ? 0xF075F : 0xF057E)
                            value: a ? Math.min(1, a.volume) : 0
                            dim: a?.muted ?? false
                            accent: "white"
                            onMoved: v => { if (a) { a.muted = false; a.volume = v } }
                            onIconClicked: if (a) a.muted = !a.muted
                        }
                        Slider {
                            icon: win.ic(0xF00E0)
                            value: win.bright
                            accent: "#ffd60a"
                            onMoved: v => win.setBright(v)
                        }
                    }
                    Rectangle {
                        id: outBtn
                        anchors.right: parent.right; anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: -5
                        width: 100; height: 62; radius: 16
                        color: oh.hovered && win.sinks.length > 1 ? "#2c2c2e" : "#1c1c1e"
                        scale: op.pressed ? 0.94 : 1
                        Behavior on scale { Spring {} }
                        readonly property string nm: win.sinkName(Pipewire.defaultAudioSink)
                        Text {
                            x: 11; y: 9
                            text: win.ic(/head|bluez|airpod|buds/i.test(outBtn.nm + (Pipewire.defaultAudioSink?.name ?? "")) ? 0xF02CB : 0xF04C3)
                            color: "#0a84ff"; font.family: win.iconFont; font.pixelSize: 16
                        }
                        Text {
                            x: 11; y: 30; width: parent.width - 22; elide: Text.ElideRight
                            text: outBtn.nm; color: "white"
                            font.family: win.ff; font.pixelSize: 11; font.weight: Font.DemiBold
                        }
                        Text {
                            x: 11; y: 45
                            text: win.sinks.length > 1 ? "TAP TO SWITCH" : "OUTPUT"
                            color: "#8e8e93"; font.family: win.ff; font.pixelSize: 8; font.weight: Font.DemiBold; font.letterSpacing: 1
                        }
                        HoverHandler { id: oh }
                        MouseArea { id: op; anchors.fill: parent; onClicked: win.nextSink() }
                    }
                }

                // power: the three profiles as pills, the active one filled
                View {
                    on: win.mode === "full" && win.kind === "power"
                    Row {
                        anchors.centerIn: parent; anchors.verticalCenterOffset: -5
                        spacing: 8
                        Repeater {
                            model: [
                                { p: PowerProfile.PowerSaver, i: 0xF032A, l: "Saver", d: "longer battery", c: "#30d158" },
                                { p: PowerProfile.Balanced, i: 0xF05D1, l: "Balanced", d: "default", c: "#0a84ff" },
                                { p: PowerProfile.Performance, i: 0xF04C5, l: "Performance", d: "fans + heat", c: "#ff453a" }
                            ].filter(x => x.p !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
                            Rectangle {
                                id: pp
                                required property var modelData
                                readonly property bool on: PowerProfiles.profile === modelData.p
                                width: 128; height: 66; radius: 18
                                color: on ? modelData.c : ph.hovered ? "#2c2c2e" : "#1c1c1e"
                                Behavior on color { ColorAnimation { duration: 180 } }
                                scale: pt.pressed ? 0.94 : 1
                                Behavior on scale { Spring {} }
                                Text {
                                    x: 12; y: 10; text: win.ic(pp.modelData.i)
                                    color: pp.on ? "white" : pp.modelData.c
                                    font.family: win.iconFont; font.pixelSize: 18
                                }
                                Text {
                                    x: 12; y: 32; text: pp.modelData.l
                                    color: "white"; font.family: win.ff; font.pixelSize: 13; font.weight: Font.Bold
                                }
                                Text {
                                    x: 12; y: 48; text: pp.modelData.d
                                    color: pp.on ? Qt.rgba(1, 1, 1, 0.75) : "#8e8e93"
                                    font.family: win.ff; font.pixelSize: 10
                                }
                                HoverHandler { id: ph }
                                MouseArea { id: pt; anchors.fill: parent; onClicked: { hideTimer.restart(); PowerProfiles.profile = pp.modelData.p } }
                            }
                        }
                    }
                }

                // picker: focus timer presets
                View {
                    on: win.mode === "full" && win.kind === "picker"
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 22
                        spacing: 8
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 96
                            Text {
                                text: "FOCUS"
                                color: "#30d158"; font.family: win.ff; font.pixelSize: 10
                                font.weight: Font.Bold; font.letterSpacing: 1.6
                            }
                            Text {
                                text: win.focusing ? Math.ceil(win.focusLeft / 60) + "m left" : "Timer"
                                color: "white"; font.family: win.ff; font.pixelSize: 18; font.weight: Font.DemiBold
                            }
                        }
                        Repeater {
                            model: win.focusing ? [15, 25, 45, -1] : [5, 15, 25, 45, 60]
                            Rectangle {
                                id: chip
                                required property int modelData
                                readonly property bool stop: modelData < 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: stop ? 58 : 50; height: 34; radius: 17
                                color: hh.hovered ? (stop ? "#ff453a" : "#30d158")
                                     : (stop ? "#3a1d1c" : "#1c1c1e")
                                Behavior on color { ColorAnimation { duration: 140 } }
                                scale: ta.pressed ? 0.9 : 1
                                Behavior on scale { Spring {} }
                                Text {
                                    anchors.centerIn: parent
                                    text: chip.stop ? "Stop" : chip.modelData + "m"
                                    color: hh.hovered ? "black" : (chip.stop ? "#ff453a" : "white")
                                    font.family: win.ff; font.pixelSize: 13; font.weight: Font.DemiBold
                                }
                                HoverHandler { id: hh }
                                MouseArea {
                                    id: ta
                                    anchors.fill: parent
                                    onClicked: chip.stop ? win.stopFocus() : win.startFocus(chip.modelData)
                                }
                            }
                        }
                    }
                }

                // full: event card. Accent wash from the left, glowing badge, category / title / body,
                // and on the right the time plus a close button whose ring counts down to auto-hide
                View {
                    id: cardView
                    on: win.mode === "full" && !win.inApp
                    readonly property color ac: win.k.color

                    // badge: glow, ripple on arrival, gradient disc, glyph
                    Item {
                        id: badge
                        x: 20; anchors.verticalCenter: parent.verticalCenter
                        width: 50; height: 50
                        Rectangle {
                            anchors.centerIn: parent; width: 50; height: 50; radius: 25
                            color: cardView.ac; opacity: 0.35
                            layer.enabled: true
                            layer.effect: MultiEffect { blurEnabled: true; blurMax: 24; blur: 1 }
                        }
                        Rectangle {
                            id: ripple
                            anchors.centerIn: parent; width: 50; height: 50; radius: 25
                            color: "transparent"; border.color: cardView.ac; border.width: 2
                            opacity: 0
                        }
                        Rectangle {
                            id: disc
                            anchors.centerIn: parent; width: 46; height: 46; radius: 23
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.lighter(cardView.ac, 1.25) }
                                GradientStop { position: 1; color: Qt.darker(cardView.ac, 1.25) }
                            }
                            // Claude spark: 12 rounded rays around the exact centre of the disc
                            Item {
                                visible: !!win.k.glyph
                                anchors.centerIn: parent
                                width: 28; height: 28
                                Repeater {
                                    model: 12
                                    Item {
                                        required property int index
                                        anchors.fill: parent
                                        rotation: index * 30
                                        Rectangle {
                                            // uneven ray lengths, meeting at the centre: Claude's spark
                                            readonly property real len: [13, 10, 12, 9][index % 4]
                                            x: 14 - 1.25; y: 14 - len
                                            width: 2.5; height: len; radius: 1.25
                                            antialiasing: true
                                            color: "white"
                                        }
                                    }
                                }
                            }
                            Text {
                                visible: !win.k.glyph
                                anchors.centerIn: parent
                                text: win.k.g ? win.ic(win.k.g) : win.k.icon
                                color: "white"
                                font.family: win.k.g ? win.iconFont : win.ff
                                font.pixelSize: 22
                            }
                        }
                    }
                    // arrival: the disc pops in, a ring rolls out of it once
                    ParallelAnimation {
                        id: arrive
                        NumberAnimation { target: disc; property: "scale"; from: 0.5; to: 1; duration: 520; easing.type: Easing.OutBack; easing.overshoot: 2.2 }
                        NumberAnimation { target: ripple; property: "scale"; from: 1; to: 1.7; duration: 900; easing.type: Easing.OutCubic }
                        NumberAnimation { target: ripple; property: "opacity"; from: 0.9; to: 0; duration: 900; easing.type: Easing.OutCubic }
                    }

                    Column {
                        anchors.left: badge.right; anchors.leftMargin: 14
                        anchors.right: side2.left; anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1
                        Text {
                            text: win.k.cat ?? win.kind.toUpperCase()
                            color: cardView.ac; font.family: win.ff; font.pixelSize: 10
                            font.weight: Font.Bold; font.letterSpacing: 1.6
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            text: win.title; color: "white"
                            font.family: win.ff; font.pixelSize: 17; font.weight: Font.Bold
                        }
                        Text {
                            width: parent.width; elide: Text.ElideRight
                            visible: text !== ""
                            text: win.body; color: "#a1a1a6"; font.family: win.ff; font.pixelSize: 12
                        }
                    }

                    // right: when it happened + close button with the countdown ring
                    Column {
                        id: side2
                        anchors.right: parent.right; anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: Qt.formatTime(win.eventAt, "hh:mm")
                            color: "#636366"; font.family: win.ff; font.pixelSize: 10; font.weight: Font.DemiBold
                        }
                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 30; height: 30
                            Shape {
                                anchors.fill: parent
                                preferredRendererType: Shape.CurveRenderer
                                ShapePath {
                                    fillColor: "transparent"; strokeColor: "#2c2c2e"; strokeWidth: 2.5
                                    PathAngleArc { centerX: 15; centerY: 15; radiusX: 13; radiusY: 13; startAngle: 0; sweepAngle: 360 }
                                }
                                ShapePath {
                                    fillColor: "transparent"; strokeColor: cardView.ac; strokeWidth: 2.5
                                    capStyle: ShapePath.RoundCap
                                    PathAngleArc { centerX: 15; centerY: 15; radiusX: 13; radiusY: 13; startAngle: -90; sweepAngle: 360 * win.life }
                                }
                            }
                            Text {
                                anchors.centerIn: parent; text: win.ic(0xF0156)
                                color: xh.hovered ? "white" : "#8e8e93"
                                font.family: win.iconFont; font.pixelSize: 13
                            }
                            HoverHandler { id: xh }
                            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: win.mode = "idle" }
                        }
                    }
                }
            }
        }
        // side bubble, liquid: it swells out from under the island, a neck of "ink" stretches
        // between them and pinches off, then the spring wobbles it into place (Apple split-island style)
        Item {
            id: side
            z: -1                                   // emerges from UNDER the island
            readonly property var k: win.kinds[win.sideKind] ?? win.kinds.reminder
            property real out: win.sideOn ? 1 : 0
            Behavior on out { SpringAnimation { spring: 3.2; damping: 0.40; epsilon: 0.002 } }
            readonly property int wing: 12
            readonly property real bodyW: Math.min(280, sideRow.implicitWidth + 28)
            readonly property real islandEdge: island.x + island.width - island.wing
            // body-to-body distance: -bodyW (hidden under the island) .. 30 (resting, detached)
            readonly property real gap: -bodyW + (bodyW + 30) * out
            x: islandEdge + gap - wing
            y: 0
            width: bodyW + wing * 2
            // droplet swells as it leaves
            height: 20 + 14 * Math.max(0, Math.min(1, out))
            visible: out > 0.005

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    id: sp
                    fillColor: "black"; strokeWidth: 0; strokeColor: "transparent"
                    readonly property real w: side.width
                    readonly property real h: side.height
                    readonly property real g: Math.min(side.wing, h / 2)
                    readonly property real r: Math.max(0, Math.min(17, h / 2, (w - 2 * g) / 2))
                    startX: 0; startY: 0
                    PathArc { x: sp.g; y: sp.g; radiusX: sp.g; radiusY: sp.g; direction: PathArc.Clockwise }
                    PathLine { x: sp.g; y: sp.h - sp.r }
                    PathArc { x: sp.g + sp.r; y: sp.h; radiusX: sp.r; radiusY: sp.r; direction: PathArc.Counterclockwise }
                    PathLine { x: sp.w - sp.g - sp.r; y: sp.h }
                    PathArc { x: sp.w - sp.g; y: sp.h - sp.r; radiusX: sp.r; radiusY: sp.r; direction: PathArc.Counterclockwise }
                    PathLine { x: sp.w - sp.g; y: sp.g }
                    PathArc { x: sp.w; y: 0; radiusX: sp.g; radiusY: sp.g; direction: PathArc.Clockwise }
                    PathLine { x: 0; y: 0 }
                }
            }
            Row {
                id: sideRow
                anchors.verticalCenter: parent.verticalCenter
                x: side.wing + 14
                spacing: 7
                // text arrives last, once the drop has settled out
                opacity: Math.max(0, Math.min(1, (side.out - 0.75) * 4))
                Text { anchors.verticalCenter: parent.verticalCenter; text: side.k.icon; font.family: win.ff; font.pixelSize: 13 }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 220); elide: Text.ElideRight
                    textFormat: Text.StyledText
                    text: win.sideBody ? win.sideTitle + "  <font color='#8e8e93'>" + win.sideBody.replace(/</g, "&lt;") + "</font>" : win.sideTitle
                    color: side.k.color; font.family: win.ff; font.pixelSize: 12; font.weight: Font.DemiBold
                }
            }
            HoverHandler { id: sideHover; onHoveredChanged: if (!hovered) leaveCheck.restart() }
            MouseArea { anchors.fill: parent; onClicked: win.sideOn = false }
        }

        // the neck: fills the gap while it's small, thins in the middle first, then snaps
        Shape {
            id: neck
            z: -1
            readonly property real reach: 30          // gap at which it pinches off
            readonly property real t: Math.max(0, Math.min(1, 1 - side.gap / reach))
            readonly property real base: Math.min(island.height, side.height) - 4
            visible: side.visible && side.gap > 0 && t > 0.02
            x: side.islandEdge - 1
            y: 0
            width: Math.max(0, side.gap) + 2
            height: base
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                id: np
                fillColor: "black"; strokeWidth: 0; strokeColor: "transparent"
                readonly property real w: neck.width
                // edges stay thick, the middle pinches: liquid surface tension look
                readonly property real edge: neck.base * Math.pow(neck.t, 0.5)
                readonly property real mid: neck.base * Math.pow(neck.t, 2.2) - neck.base * 0.15 * (1 - neck.t)
                startX: 0; startY: 0
                PathLine { x: 0; y: np.edge }
                PathQuad { x: np.w; y: np.edge; controlX: np.w / 2; controlY: np.mid }
                PathLine { x: np.w; y: 0 }
                PathLine { x: 0; y: 0 }
            }
        }
    }
}
