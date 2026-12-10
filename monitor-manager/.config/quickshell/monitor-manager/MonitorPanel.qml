import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root

    property var monitorService
    property var targetMonitor: null
    // ponytail: "visible" stays true to keep QuickShell alive; "showing" controls the UI
    property bool showing: false

    // Theme — matches noctalia dark
    readonly property color bgColor: "#070722"
    readonly property color borderColor: "#21215F"
    readonly property color textColor: "#f3edf7"
    readonly property color accentColor: "#fff59b"
    readonly property color activeColor: "#9BFECE"
    readonly property color dimText: "#8a8a9e"
    readonly property color buttonBg: "#0e0e43"

    // State
    property string currentMode: "mirror"
    property string currentResolution: ""
    property real currentScale: 1.0
    property string currentPosition: "right"
    property string primaryName: "eDP-1"

    visible: true
    color: "transparent"

    WlrLayershell.namespace: "quickshell:monitor-manager"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: showing ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
    }
    // ponytail: no left/right anchor — float centered, don't span full width
    implicitWidth: 420
    implicitHeight: showing ? content.height + 80 : 1
    exclusionMode: ExclusionMode.Ignore

    // Pass-through input when hidden
    mask: Region {
        item: showing ? dismissArea : null
    }

    // Auto-dismiss timer
    Timer {
        id: autoDismiss
        interval: 30000
        running: root.showing
        onTriggered: root.showing = false
    }

    // Escape to close
    Shortcut {
        sequence: "Escape"
        enabled: root.showing
        onActivated: root.showing = false
    }

    // Click outside to close
    MouseArea {
        id: dismissArea
        anchors.fill: parent
        visible: root.showing
        onClicked: root.showing = false

        // Block clicks on the panel itself
        MouseArea {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 20
            width: content.width + 2
            height: content.height + 2
            onClicked: (mouse) => mouse.accepted = true
        }
    }

    function show(monitorData) {
        targetMonitor = monitorData
        if (!monitorData) return

        var primary = monitorService.monitors.find(m => m.name !== monitorData.name && !m.disabled)
        if (primary) primaryName = primary.name

        if (monitorData.availableModes && monitorData.availableModes.length > 0) {
            currentResolution = bestResolution(monitorData.availableModes)
        }
        currentScale = monitorData.scale || 1.0

        var key = monitorService.monitorKey(monitorData)
        if (monitorService.profiles[key]) {
            var p = monitorService.profiles[key]
            currentMode = p.mode || "mirror"
            currentResolution = p.resolution || currentResolution
            currentScale = p.scale || 1.0
            currentPosition = p.position || "right"
        }

        showing = true
        autoDismiss.restart()
    }

    function bestResolution(modes) {
        var best = modes[0]
        var bestPixels = 0
        for (var i = 0; i < modes.length; i++) {
            var parts = modes[i].split("@")[0].split("x")
            var pixels = parseInt(parts[0]) * parseInt(parts[1])
            if (pixels > bestPixels) {
                bestPixels = pixels
                best = modes[i].split("@")[0]
            }
        }
        return best
    }

    function resolutionList() {
        if (!targetMonitor || !targetMonitor.availableModes) return []
        var seen = {}
        var result = []
        for (var i = 0; i < targetMonitor.availableModes.length; i++) {
            var res = targetMonitor.availableModes[i].split("@")[0]
            if (!seen[res]) {
                seen[res] = true
                result.push(res)
            }
        }
        return result
    }

    Rectangle {
        id: content
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 20
        width: 380
        implicitHeight: col.implicitHeight + 40
        radius: 20
        color: root.bgColor
        border.color: root.borderColor
        border.width: 1
        visible: root.showing

        scale: root.showing ? 1.0 : 0.85
        opacity: root.showing ? 1.0 : 0
        Behavior on scale { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

        ColumnLayout {
            id: col
            anchors.fill: parent
            anchors.margins: 20
            spacing: 16

            // Header
            Text {
                Layout.fillWidth: true
                text: targetMonitor ? ("Monitor: " + (targetMonitor.model || targetMonitor.name)) : "Monitor Manager"
                font.pixelSize: 14
                font.bold: true
                color: root.textColor
            }

            Text {
                Layout.fillWidth: true
                text: targetMonitor ? targetMonitor.name : ""
                font.pixelSize: 11
                color: root.dimText
                visible: targetMonitor !== null
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }

            // Mode picker
            Text { text: "Mode"; font.pixelSize: 11; color: root.dimText }
            Row {
                spacing: 8
                Repeater {
                    model: ["mirror", "extend", "disable"]
                    delegate: Rectangle {
                        required property string modelData
                        width: 90; height: 32; radius: 8
                        color: root.currentMode === modelData ? root.activeColor : root.buttonBg
                        border.color: root.borderColor; border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                            font.pixelSize: 12
                            color: root.currentMode === modelData ? "#070722" : root.textColor
                            font.bold: root.currentMode === modelData
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.currentMode = modelData; autoDismiss.restart() }
                        }
                    }
                }
            }

            // Resolution
            Text {
                text: "Resolution"
                font.pixelSize: 11; color: root.dimText
                visible: root.currentMode !== "disable"
            }
            ComboBox {
                id: resCombo
                Layout.fillWidth: true
                visible: root.currentMode !== "disable"
                model: root.resolutionList()
                currentIndex: {
                    var list = root.resolutionList()
                    var idx = list.indexOf(root.currentResolution)
                    return idx >= 0 ? idx : 0
                }
                onActivated: (index) => {
                    root.currentResolution = resCombo.model[index]
                    autoDismiss.restart()
                }

                background: Rectangle {
                    radius: 8; color: root.buttonBg
                    border.color: root.borderColor; border.width: 1
                    implicitHeight: 32
                }
                contentItem: Text {
                    leftPadding: 10
                    text: resCombo.displayText
                    font.pixelSize: 12; color: root.textColor
                    verticalAlignment: Text.AlignVCenter
                }
                popup: Popup {
                    y: resCombo.height
                    width: resCombo.width
                    implicitHeight: contentItem.implicitHeight + 2
                    contentItem: ListView {
                        clip: true
                        implicitHeight: contentHeight
                        model: resCombo.popup.visible ? resCombo.delegateModel : null
                    }
                    background: Rectangle { radius: 8; color: root.bgColor; border.color: root.borderColor; border.width: 1 }
                }
                delegate: ItemDelegate {
                    required property int index
                    required property string modelData
                    width: resCombo.width
                    height: 30
                    contentItem: Text {
                        text: modelData
                        font.pixelSize: 12; color: root.textColor
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: highlighted ? root.buttonBg : "transparent"
                        property bool highlighted: resCombo.highlightedIndex === index
                    }
                    onClicked: resCombo.activated(index)
                }
            }

            // Scale
            Text {
                text: "Scale: " + root.currentScale.toFixed(1)
                font.pixelSize: 11; color: root.dimText
                visible: root.currentMode !== "disable"
            }
            Slider {
                Layout.fillWidth: true
                visible: root.currentMode !== "disable"
                from: 0.5; to: 3.0; stepSize: 0.1
                value: root.currentScale
                onMoved: { root.currentScale = value; autoDismiss.restart() }

                background: Rectangle {
                    x: parent.leftPadding; y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    width: parent.availableWidth; height: 4; radius: 2; color: root.buttonBg
                    Rectangle {
                        width: parent.parent.visualPosition * parent.width; height: parent.height
                        radius: 2; color: root.accentColor
                    }
                }
                handle: Rectangle {
                    x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                    y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    width: 16; height: 16; radius: 8; color: root.accentColor
                }
            }

            // Position (extend mode only)
            Text {
                text: "Position"
                font.pixelSize: 11; color: root.dimText
                visible: root.currentMode === "extend"
            }
            Grid {
                columns: 2; spacing: 8
                visible: root.currentMode === "extend"
                Repeater {
                    model: ["left", "right", "above", "below"]
                    delegate: Rectangle {
                        required property string modelData
                        width: 80; height: 28; radius: 8
                        color: root.currentPosition === modelData ? root.activeColor : root.buttonBg
                        border.color: root.borderColor; border.width: 1
                        Text {
                            anchors.centerIn: parent
                            text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                            font.pixelSize: 11
                            color: root.currentPosition === modelData ? "#070722" : root.textColor
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: { root.currentPosition = modelData; autoDismiss.restart() }
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }

            // Action buttons
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true; height: 36; radius: 10
                    color: root.accentColor
                    Text {
                        anchors.centerIn: parent; text: "Apply"
                        font.pixelSize: 12; font.bold: true; color: "#070722"
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.targetMonitor) return
                            var mirrorOf = root.currentMode === "mirror" ? root.primaryName : ""
                            monitorService.applyConfig(
                                root.targetMonitor.name,
                                root.currentResolution,
                                root.currentScale,
                                root.currentMode,
                                root.currentPosition,
                                mirrorOf
                            )
                            root.showing = false
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true; height: 36; radius: 10
                    color: root.buttonBg
                    border.color: root.borderColor; border.width: 1
                    Text {
                        anchors.centerIn: parent; text: "Save Default"
                        font.pixelSize: 12; color: root.textColor
                    }
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!root.targetMonitor) return
                            var mirrorOf = root.currentMode === "mirror" ? root.primaryName : ""
                            monitorService.saveProfile(
                                root.targetMonitor,
                                root.currentMode,
                                root.currentResolution,
                                root.currentScale,
                                root.currentPosition,
                                mirrorOf
                            )
                            monitorService.applyConfig(
                                root.targetMonitor.name,
                                root.currentResolution,
                                root.currentScale,
                                root.currentMode,
                                root.currentPosition,
                                mirrorOf
                            )
                            root.showing = false
                        }
                    }
                }
            }
        }
    }
}
