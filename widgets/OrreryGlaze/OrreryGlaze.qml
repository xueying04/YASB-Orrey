pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtWebSockets
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../OrreryHub"

Item {
    id: root

    component Settings: QtObject {
        required property Theme theme

        // The size of a dot, and the length of the pill of the desktop in view
        property int dotSize: 8
        property int activeLength: 24
        property int spacing: 9
        // Milliseconds the pill takes to move
        property int duration: 260
        // Scrolling over the trail steps through the desktops
        property bool scrollToSwitch: true
        property bool tooltip: true
        property color activeColor: Qt.tint("#f5b552",Qt.alpha(theme.colors.accent,0.09))
        property color hoverColor: theme.colors.text
        property real popupGap: theme.popup.gap
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }
    readonly property bool vertical: bar.vertical
    readonly property var offered: bar.workspaceDrag ?? null
    readonly property string taskFormat: "application/x-yasb-taskbar-button"
    onOfferedChanged: if (offered) previewName = ""

    // Resolve the GlazeWM container at drop time. Never move the focused
    // window implicitly: it can be a different app from the one dragged.
    function findWindow(node, hwnd) {
        if (node.type === "window" && Number(node.handle) === Number(hwnd)) return node
        for (const child of node.children || []) {
            const found = findWindow(child, hwnd)
            if (found) return found
        }
        return null
    }
    function moveTo(hwnd, destination) {
        if (transfer.job || !hwnd || !names.includes(destination) || destination === currentName) return
        transfer.job = { hwnd:hwnd, from:currentName, to:destination }
        transfer.active = true
        deadline.restart()
    }
    WebSocket {
        id: transfer
        property var job: null
        property string command: ""
        url: desktops.serverUri
        active: false
        function finish(error) {
            deadline.stop()
            job = null
            command = ""
            active = false
            if (error) {
                feedback.text = error
                feedback.show()
            }
        }
        onStatusChanged: state => {
            if (!job) return
            if (state === WebSocket.Open) sendTextMessage("query workspaces")
            else if (state === WebSocket.Error || state === WebSocket.Closed) finish("GlazeWM 连接失败")
        }
        onTextMessageReceived: message => {
            if (!job) return
            let result
            try { result = JSON.parse(message) } catch (e) { finish("未能读取工作区"); return }
            if (!result.success) { finish("窗口移动失败"); return }
            if (command) { finish(""); return }
            const space = result.data.workspaces.find(s => s.name === job.from && s.isDisplayed)
            const win = space && root.findWindow(space,job.hwnd)
            if (!win || !/^[0-9a-f-]{36}$/i.test(win.id)) {
                finish("此窗口不在当前工作区或未由 GlazeWM 管理")
                return
            }
            command = "command --id " + win.id + " move --workspace " + job.to
            sendTextMessage(command)
        }
    }
    Timer { id: deadline; interval: 2500; onTriggered: transfer.finish("工作区操作超时") }
    ToolTip {
        id: feedback
        popupType: Popup.Window
        timeout: 2000
        y: root.height + root.settings.popupGap
    }

    implicitWidth: vertical ? settings.activeLength : trail.implicitWidth + 4
    implicitHeight: vertical ? trail.implicitHeight + 8 : settings.activeLength
    Accessible.role: Accessible.PageTabList
    Accessible.name: "GlazeWM"

    GlazewmWorkspaceList {
        id: desktops
        serverUri: "ws://127.0.0.1:6123"
        screenName: root.bar.screenName
        monitorExclusive: true
        appIcons: ({enabledPopulated: true, enabledActive: true, enabledFocused: true,
                    maxIcons: 100, hideDuplicates: false, hideFloating: false})
    }

    // GlazeWM reports absolute coordinates, including windows in nested splits.
    property var layouts: ({})
    property string previewName: ""
    property bool unavailable: false

    function mapWorkspace(space) {
        const tiles = []
        let minimized = 0
        function walk(node) {
            if (node.type !== "window") {
                for (const child of node.children || []) walk(child)
                return
            }
            const kind = node.state?.type || "tiling"
            if (kind === "minimized") { minimized++; return }
            const full = kind === "fullscreen"
            const x = full ? 0 : (node.x-space.x)/space.width
            const y = full ? 0 : (node.y-space.y)/space.height
            const right = full ? 1 : x + node.width/space.width
            const bottom = full ? 1 : y + node.height/space.height
            const left = Math.max(0,x), top = Math.max(0,y)
            const w = Math.min(1,right)-left, h = Math.min(1,bottom)-top
            if (!(w>0 && h>0)) return
            tiles.push({hwnd:node.handle, x:left, y:top, w:w, h:h, focus:!!node.hasFocus,
                        order:(node.hasFocus ? 8 : 0) + (full ? 4 : kind === "floating" ? 2 : 0)})
        }
        walk(space)
        return {tiles:tiles, minimized:minimized, aspect:space.width/space.height}
    }

    WebSocket {
        id: lookup
        url: desktops.serverUri
        active: false
        onStatusChanged: state => {
            if (state === WebSocket.Open) lookup.sendTextMessage("query workspaces")
            if (state === WebSocket.Error) { root.unavailable = true; lookup.active = false }
        }
        onTextMessageReceived: message => {
            timeout.stop()
            lookup.active = false
            try {
                const data = JSON.parse(message).data
                const next = {}
                for (const space of data.workspaces)
                    if (space.width > 0 && space.height > 0)
                        next[space.name] = root.mapWorkspace(space)
                root.layouts = next
                root.unavailable = false
            } catch (e) { root.unavailable = true }
        }
    }
    Timer {
        id: timeout
        interval: 1600
        onTriggered: { lookup.active = false; root.unavailable = true }
    }
    Timer {
        id: debounce
        interval: 90
        onTriggered: {
            if (!root.previewName || !desktops.connected) return
            if (lookup.status === WebSocket.Open) lookup.sendTextMessage("query workspaces")
            else lookup.active = true
            timeout.restart()
        }
    }
    onPreviewNameChanged: {
        if (previewName) debounce.restart()
        else debounce.stop()
    }
    Connections {
        target: desktops
        function onWorkspacesChanged() { if (root.previewName) debounce.restart() }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: wheel => {
            if (root.settings.scrollToSwitch && wheel.angleDelta.y !== 0) {
                const index = root.names.indexOf(root.currentName)
                const step = wheel.angleDelta.y > 0 ? -1 : 1
                desktops.activateWorkspace(root.names[(index + step + root.names.length) % root.names.length])
            }
        }
    }

    readonly property var names: ["1", "2", "3", "4"]
    readonly property string currentName: {
        const current = desktops.workspaces.find(workspace => workspace.displayed)
        return current ? current.name : ""
    }

    Grid {
        id: trail

        anchors.centerIn: parent
        columns: root.vertical ? 1 : Math.max(1, root.names.length)
        spacing: root.settings.spacing

        Repeater {
            model: root.names

            delegate: Item {
                id: dot

                required property var modelData
                readonly property bool active: modelData === root.currentName
                readonly property real length: active ? root.settings.activeLength : root.settings.dotSize

                width: root.vertical ? root.settings.dotSize : length
                height: root.vertical ? length : root.settings.dotSize
                Accessible.role: Accessible.PageTab
                readonly property var space: desktops.workspaces.find(w => w.name === dot.modelData)
                readonly property int total: space?.windowCount ?? 0
                Accessible.name: "工作区 " + dot.modelData + "，" + total + " 个窗口"
                Accessible.onPressAction: desktops.activateWorkspace(dot.modelData)

                Behavior on width {
                    NumberAnimation { duration: root.settings.duration; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                }
                Behavior on height {
                    NumberAnimation { duration: root.settings.duration; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
                }

                Rectangle {
                    anchors.fill: parent
                    visible: !root.offered
                    scale: area.pressed ? 0.88 : area.containsMouse ? (dot.active ? 1.05 : 1.22) : 1
                    Behavior on scale { NumberAnimation { duration: area.pressed ? 65 : 165; easing.type: Easing.OutCubic } }
                    radius: root.settings.dotSize / 2
                    color: dot.active ? root.settings.activeColor
                        : area.containsMouse ? root.settings.hoverColor
                        : "#5e5c62"

                    Behavior on color {
                        ColorAnimation { duration: 160 }
                    }
                }

                Rectangle {
                    anchors.centerIn: parent
                    visible: !!root.offered
                    width: dot.active || target.containsDrag ? 16 : 14
                    height: width
                    radius: width / 2
                    color: target.containsDrag ? root.theme.colors.accent
                        : dot.active ? root.settings.activeColor : Qt.alpha(root.theme.colors.accent,0.12)
                    Behavior on color { ColorAnimation { duration: 80 } }
                    Text {
                        anchors.centerIn: parent
                        text: dot.modelData
                        font.pixelSize: 10
                        font.weight: 650
                        color: target.containsDrag ? root.theme.colors.textOnAccent
                            : dot.active ? "#292338" : root.theme.colors.text
                    }
                }
                DropArea {
                    id: target
                    anchors.centerIn: parent
                    width: root.vertical ? root.width : dot.width + root.settings.spacing
                    height: root.vertical ? dot.height + root.settings.spacing : root.height
                    enabled: !!root.offered && !dot.active && !transfer.job
                    keys: [root.taskFormat]
                    onEntered: drag => {
                        if (!root.offered || !drag.formats.includes(root.taskFormat)) drag.accepted = false
                    }
                    onDropped: drop => {
                        const offered = root.offered
                        if (!offered || drop.getDataAsString(root.taskFormat) !== offered.key) return
                        drop.accept(Qt.MoveAction)
                        root.moveTo(offered.hwnd,dot.modelData)
                    }
                }

                MouseArea {
                    id: area

                    // A larger target than the dot itself
                    anchors.fill: parent
                    anchors.margins: -Math.ceil(root.settings.spacing / 2)
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: if (!root.offered && root.settings.tooltip) root.previewName = dot.modelData
                    onExited: if (root.previewName === dot.modelData) root.previewName = ""
                    onClicked: {
                        root.previewName = ""
                        desktops.activateWorkspace(dot.modelData)
                    }
                }

                ToolTip {
                    id: card
                    popupType: Popup.Window
                    visible: root.settings.tooltip && area.containsMouse && root.previewName === dot.modelData
                    delay: 230
                    timeout: -1
                    padding: 9
                    width: 306
                    readonly property var desk: root.layouts[dot.modelData]
                    readonly property var entries: visible || root.previewName === dot.modelData ? desk?.tiles || [] : []
                    background: Rectangle {
                        color: Qt.alpha(root.theme.colors.background,0.99)
                        radius: 15
                        border.color: root.theme.popup.border
                    }
                    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 105 } }
                    exit: Transition { NumberAnimation { property: "opacity"; to: 0; duration: 65 } }
                    contentItem: Column {
                        spacing: 6
                        Rectangle {
                            id: screenMap
                            width: parent.width
                            height: Math.round(width / (card.desk?.aspect || root.layouts[root.currentName]?.aspect || 1.78))
                            radius: 9
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.alpha(root.theme.colors.accent,0.14) }
                                GradientStop { position: 1; color: Qt.alpha(root.theme.colors.text,0.055) }
                            }
                            Text {
                                visible: !card.entries.length
                                anchors.centerIn: parent
                                text: !desktops.connected ? "GlazeWM 未连接"
                                    : root.unavailable ? "预览暂不可用"
                                    : card.desk?.minimized ? "窗口已最小化"
                                    : dot.total ? "正在获取布局…" : "空工作区"
                                font.family: "Microsoft YaHei UI"
                                font.pixelSize: 12
                                color: root.theme.colors.textSecondary
                            }
                            Repeater {
                                model: card.entries
                                delegate: Rectangle {
                                    id: tile
                                    required property var modelData
                                    readonly property var icon: dot.space?.icons?.find(i => i.hwnd === modelData.hwnd)
                                    x: Math.round(modelData.x * screenMap.width) + 2
                                    y: Math.round(modelData.y * screenMap.height) + 2
                                    width: Math.max(0, Math.round((modelData.x+modelData.w)*screenMap.width)-x-2)
                                    height: Math.max(0, Math.round((modelData.y+modelData.h)*screenMap.height)-y-2)
                                    z: modelData.order
                                    radius: 7
                                    color: root.theme.colors.background
                                    border.color: modelData.focus ? root.settings.activeColor : root.theme.popup.border
                                    border.width: modelData.focus ? 2 : 1
                                    Image {
                                        anchors.centerIn: parent
                                        width: Math.max(0,Math.min(30,parent.width-8,parent.height-8))
                                        height: width
                                        source: tile.icon?.source || ""
                                        sourceSize: Qt.size(48,48)
                                        fillMode: Image.PreserveAspectFit
                                    }
                                    Loader {
                                        active: card.visible && tile.width > 12 && tile.height > 12
                                        anchors.fill: parent
                                        anchors.margins: 3
                                        sourceComponent: WindowThumbnail {
                                            hwnd: tile.modelData.hwnd
                                        }
                                    }
                                }
                            }
                        }
                        Item {
                            width: parent.width
                            height: 21
                            Rectangle {
                                x: 4
                                anchors.verticalCenter: parent.verticalCenter
                                width: dot.active ? 16 : 7
                                height: 7
                                radius: 4
                                color: dot.active ? root.settings.activeColor : root.theme.colors.textTertiary
                            }
                            Text {
                                x: dot.active ? 27 : 18
                                anchors.verticalCenter: parent.verticalCenter
                                text: "工作区 " + dot.modelData
                                font.family: "Microsoft YaHei UI"
                                font.pixelSize: 12
                                font.weight: 600
                                color: root.theme.colors.text
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.rightMargin: 4
                                anchors.verticalCenter: parent.verticalCenter
                                text: (dot.active ? "当前  ·  " : "") + dot.total + " 个窗口"
                                    + (card.desk?.minimized ? "  ·  " + card.desk.minimized + " 已最小化" : "")
                                font.family: "Microsoft YaHei UI"
                                font.pixelSize: 11
                                color: root.theme.colors.textSecondary
                            }
                        }
                    }
                    x: root.bar.edge === "left" ? dot.width + root.settings.popupGap + 16
                        : root.bar.edge === "right" ? -implicitWidth - root.settings.popupGap - 16
                        : (dot.width - implicitWidth) / 2
                    y: root.vertical ? (dot.height - implicitHeight) / 2
                        : root.bar.edge === "bottom" ? -implicitHeight - root.settings.popupGap - 16
                        : dot.height + root.settings.popupGap + 16
                }
            }
        }
    }
}
