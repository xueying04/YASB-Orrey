pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import Yasb
import "../OrreryTodo"
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../OrreryHub/Tones.js" as Tones

Item {
    id: center
    readonly property var hues: Tones.palette(theme.colors.accent,theme.colors.background)
    Binding {
        target: center.bar
        property: "mixerOpen"
        value: popup.visible && center.section === "mix"
    }
    Connections {
        target: center.bar
        function onMixerRequested() {
            if (popup.visible && !popup.closing && center.section === "mix") {
                popup.close()
                return
            }
            if (!popup.visible || popup.closing) center.openPanel()
            center.section = "mix"
        }
    }

    component Icons: QtObject {
        property string settings
        property string power
        // Tile details or settings
        property string chevron
        property string wifi
        property string ethernet
        property string bluetooth
        property string dnd
        property string microphone
        property string microphoneOff
    }

    component Settings: QtObject {
        required property Theme theme

        // The glyph on the bar
        property string icon: "\ue7e8"
        property int iconSize: 15
        property color textColor: theme.colors.text
        property font iconFont
        iconFont.family: theme.bar.iconFont.family
        iconFont.weight: theme.bar.iconFont.weight
        iconFont.variableAxes: theme.bar.iconFont.variableAxes
        // Hotkey that opens the popup, such as "alt+shift+c"
        property string hotkey: ""
        // What the do not disturb tile turns on: "priority" or "alarms"
        property string dndMode: "priority"
        readonly property Icons icons: Icons {
            settings: "\ue713"
            power: "\ue7e8"
            chevron: "\ue76c"
            wifi: "\ue701"
            ethernet: "\ue839"
            bluetooth: "\ue702"
            dnd: "\ue708"
            microphone: "\ue720"
            microphoneOff: "\uf781"
        }
        property int popupWidth: 416
        // The popup: the theme's, unless set here
        property color popupColor: theme.popup.background
        property color popupBorderColor: theme.popup.border
        property color popupTextColor: theme.colors.text
        property color popupSecondaryTextColor: theme.colors.textSecondary
        property color popupHoverColor: theme.colors.hover
        property color popupCardColor: theme.colors.card
        property real popupRadius: theme.popup.radius
        property real popupGap: theme.popup.gap
        property int popupOpenDuration: Math.min(175, theme.popup.openDuration)
        property int popupCloseDuration: Math.min(115, theme.popup.closeDuration)
        // Quick settings tiles
        property color controlColor: theme.colors.control
        property color controlHoverColor: theme.colors.controlHover
        property color controlBorderColor: theme.colors.controlBorder
        // Active controls
        property color accentColor: theme.colors.accent
        property color onAccentColor: theme.colors.textOnAccent
        property real tileRadius: 16
        // Text in the popup: the theme's font family, in this widget's sizes
        property font popupFont
        popupFont.family: "Microsoft YaHei UI"
        popupFont.pixelSize: 13
        property font popupSmallFont
        popupSmallFont.family: popupFont.family
        popupSmallFont.pixelSize: 12
        // Header and tile titles
        property font popupTitleFont
        popupTitleFont.family: popupFont.family
        popupTitleFont.pixelSize: 13
        popupTitleFont.weight: 600
        property font popupIconFont
        popupIconFont.family: theme.popup.iconFont.family
        popupIconFont.weight: theme.popup.iconFont.weight
        popupIconFont.variableAxes: theme.popup.iconFont.variableAxes
        // The power menu: the theme's, unless set here
        property int menuWidth: 160
        property color menuColor: theme.menu.background
        property color menuBorderColor: theme.menu.border
        property color menuTextColor: theme.colors.text
        property real menuRadius: theme.menu.radius
        property font menuFont: theme.menu.font
        property int menuOpenDuration: theme.menu.openDuration
    }

    component Glyph: Text {
        textFormat: Text.PlainText
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: center.settings.popupTextColor
        font.family: center.settings.popupIconFont.family
        font.weight: center.settings.popupIconFont.weight
        font.variableAxes: center.settings.popupIconFont.variableAxes
    }

    component IconButton: Item {
        id: button

        property string glyph
        property int iconSize: 14
        property bool highlighted: false
        property string tip
        property int padding: 16

        signal clicked

        implicitWidth: iconSize + padding
        implicitHeight: iconSize + 16
        opacity: enabled ? 1 : 0.4
        Accessible.role: Accessible.Button
        Accessible.name: tip
        Accessible.onPressAction: button.clicked()
        ToolTip.visible: buttonArea.containsMouse && tip !== ""
        ToolTip.delay: 500
        ToolTip.text: tip

        Rectangle {
            anchors.fill: parent
            radius: 9
            color: button.highlighted ? center.theme.colors.selected
                : buttonArea.containsMouse ? center.settings.popupHoverColor : "transparent"
            Behavior on color { ColorAnimation { duration: 100 } }
        }

        Glyph {
            anchors.centerIn: parent
            color: button.highlighted ? center.settings.accentColor : center.settings.popupTextColor
            text: button.glyph
            font.pixelSize: button.iconSize
        }

        MouseArea {
            id: buttonArea

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    AudioOutput { id: output }
    DisplayBrightness { id: display; window: center.Window.window }
    property bool composing: false
    property bool adjusting: false
    Timer {
        running: popup.visible && center.section === "mix" && !center.adjusting
        interval: 1800
        repeat: true
        triggeredOnStart: true
        onTriggered: output.refreshApps()
    }

    component Level: RowLayout {
        id: level
        required property string title
        required property real amount
        property string icon: "\ue767"
        property bool muted: false
        property bool light: false
        property bool app: false
        readonly property color tone: center.settings.accentColor
        signal changed(int percent)
        signal clicked()
        spacing: 8
        Layout.fillWidth: true
        IconButton {
            glyph: level.muted ? "\ue74f" : level.icon
            tip: level.light ? "显示设置" : level.muted ? "取消静音" : "静音"
            highlighted: level.muted
            onClicked: level.clicked()
        }
        Slider {
            id: control
            Layout.fillWidth: true
            Layout.preferredHeight: 28
            padding: 6
            from: 0
            to: 100
            stepSize: 1
            value: level.amount
            Accessible.name: level.title
            onMoved: level.changed(Math.round(value))
            onPressedChanged: center.adjusting = pressed
            handle: Rectangle {
                width: control.pressed || control.hovered ? 16 : 13
                height: width
                x: control.leftPadding + control.availableWidth * control.visualPosition - width/2
                y: (control.height-height)/2
                radius: width/2
                color: center.theme.colors.textOnAccent
                border.width: 3
                border.color: level.muted ? center.theme.colors.textTertiary : level.tone
                Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
            background: Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                x: control.leftPadding
                width: control.availableWidth
                height: control.pressed || control.hovered ? 7 : 5
                radius: height/2
                Behavior on height { NumberAnimation { duration: 125; easing.type: Easing.OutCubic } }
                color: Qt.alpha(center.settings.popupTextColor,0.085)
                Rectangle {
                    width: parent.width*control.visualPosition
                    height: parent.height
                    radius: height/2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: level.muted ? center.theme.colors.textTertiary : Qt.lighter(level.tone,1.22) }
                        GradientStop { position: 1; color: level.muted ? center.theme.colors.textTertiary : level.tone }
                    }
                }
            }
        }
        Text {
            Layout.preferredWidth: 39
            horizontalAlignment: Text.AlignRight
            text: Math.round(control.value)+"%"
            font.pixelSize: 12
            color: center.settings.popupSecondaryTextColor
        }
        IconButton {
            visible: !level.app
            glyph: center.settings.icons.chevron
            iconSize: 11
            padding: 10
            tip: level.light ? "显示设置" : "应用音量"
            onClicked: { if (level.light) center.openUrl("ms-settings:display"); else center.section="mix" }
        }
    }

    component LinkCard: Rectangle {
        id: card
        property bool wlan: false
        readonly property string ssid: {
            for(let i=0;i<accessPoints.count;i++){
                const ap=accessPoints.itemAt(i)
                if(ap?.connected) return ap.ssid
            }
            return ""
        }
        Repeater {
            id: accessPoints
            model: card.wlan && popup.visible && wifi.enabled ? wifi.networks : null
            delegate: Item {
                required property string ssid
                required property bool connected
                visible: false
            }
        }
        readonly property bool wired: wlan && !ssid && network.primary.kind === "ethernet"
        readonly property bool online: wlan ? network.primary.kind !== "none" : bluetooth.radioOn || bluetooth.connected.length > 0
        readonly property string detail: wlan ? wired ? "以太网" : ssid || network.primary.ssid || (wifi.scanning ? "正在读取…" : network.primary.name || "未连接")
            : bluetooth.connected[0] || (online ? "未连接设备" : btWarmup.running ? "正在读取…" : "已关闭")
        readonly property var device: {
            for(let i=0;i<devices.count;i++){
                const item=devices.itemAt(i)
                if(item && item.connected && item.name===card.detail) return item
            }
            return null
        }
        Repeater {
            id: devices
            model: !card.wlan && popup.visible && bluetooth.radioOn ? bluetooth.devices : null
            delegate: Item {
                required property bool connected
                required property string name
                required property int battery
                required property string kind
                visible: false
            }
        }
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 90
        radius: 14
        readonly property color tone: wlan ? center.hues.lake : center.hues.iris
        color: face.containsMouse ? Qt.alpha(tone,0.075) : "transparent"
        Behavior on color { ColorAnimation { duration: 145 } }
        scale: face.pressed ? 0.978 : 1
        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
        Accessible.role: Accessible.Button
        Accessible.name: (wlan ? "网络 " : "蓝牙 ") + detail
        Accessible.onPressAction: center.section = wlan ? "wifi" : "bt"
        MouseArea {
            id: face
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: center.section = card.wlan ? "wifi" : "bt"
        }
        RowLayout {
            x: 14; y: 10; width: parent.width-28
            spacing: 7
            Glyph {
                text: card.wlan ? (card.wired ? center.settings.icons.ethernet : center.settings.icons.wifi) : center.settings.icons.bluetooth
                font.pixelSize: 17
                color: card.online ? card.tone : center.settings.popupSecondaryTextColor
            }
            Text {
                Layout.fillWidth: true
                text: card.wlan ? card.wired ? "有线网络" : "Wi-Fi" : "蓝牙"
                font: center.settings.popupTitleFont
                color: center.settings.popupTextColor
            }
            Glyph { text: center.settings.icons.chevron; font.pixelSize: 10; color: center.settings.popupSecondaryTextColor }
        }
        Text {
            x: 14; y: 34; width: parent.width-28
            text: card.detail
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 13
            font.weight: 500
            color: center.settings.popupSecondaryTextColor
        }
        Row {
            visible: !card.wlan
            x: 14; y: 60; spacing: 6
            Glyph {
                text: connectionsPanel.deviceIcons[card.device?.kind] || center.settings.icons.bluetooth
                visible: bluetooth.connected.length > 0
                font.pixelSize: 14
                color: card.tone
            }
            Text {
                text: bluetooth.connected.length ? "已连接" + (card.device && card.device.battery >= 0 && card.device.battery <= 100 ? " · "+card.device.battery+"%" : "") : card.online ? "查找设备" : "设备管理"
                font.pixelSize: 12
                color: center.settings.popupSecondaryTextColor
            }
        }
        Rectangle {
            visible: card.wlan
            x: 8; y: 53; width: parent.width-16; height: 29; radius: 10
            color: graphHit.containsMouse ? center.theme.colors.selected : "transparent"
            Text {
                id: rate
                anchors.verticalCenter: parent.verticalCenter
                x: 6
                text: traffic.data.connected ? "↓ "+center.bytes(traffic.data.downloadRate)+"/s" : "网络监控"
                color: card.tone
                font.pixelSize: 12
                font.weight: 500
            }
            Canvas {
                id: spark
                anchors { left: rate.right; leftMargin: 10; right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                height: 14
                opacity: graphHit.containsMouse ? 1 : 0.58
                property var points: visible && popup.visible ? center.samples.slice(-28) : []
                property color ink: card.tone
                onPointsChanged: requestPaint()
                onInkChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const g=getContext("2d")
                    g.reset()
                    const peak=Math.max(256,...points.map(p=>p.down))
                    g.beginPath(); g.moveTo(0,height-2)
                    let previous=height-2
                    for(let i=0;i<points.length;i++){
                        const x=width*(28-points.length+i)/27
                        const y=height-2-(height-5)*Math.sqrt(points[i].down/peak)
                        g.bezierCurveTo(x-width/54,previous,x-width/54,y,x,y)
                        previous=y
                    }
                    g.lineJoin="round";g.strokeStyle=ink.toString();g.lineWidth=1.6;g.stroke()
                    g.lineTo(width,height);g.lineTo(0,height);g.closePath()
                    g.globalAlpha=0.12;g.fillStyle=ink.toString();g.fill()
                }
            }
            MouseArea {
                id: graphHit
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                Accessible.name: "网络监控"
                Accessible.role: Accessible.Button
                Accessible.onPressAction: center.section="traffic"
                onClicked: center.section="traffic"
                ToolTip.visible: containsMouse
                ToolTip.text: "查看网络监控"
                ToolTip.delay: 450
            }
        }
    }

    component Shortcut: Rectangle {
        id: key
        required property string title
        required property string glyph
        required property bool active
        property bool settingsLink: false
        readonly property color tone: settingsLink ? center.hues.iris : center.hues.mint
        signal tapped()
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 40
        radius: 14
        color: hit.containsMouse ? Qt.alpha(tone,0.08) : "transparent"
        Behavior on color { ColorAnimation { duration: 110 } }
        Accessible.role: Accessible.Button
        Accessible.name: title
        Accessible.onPressAction: tapped()
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14; anchors.rightMargin: 12
            spacing: 8
            Glyph { text: key.glyph; font.pixelSize: 15; color: key.active ? key.tone : center.settings.popupSecondaryTextColor }
            Text { Layout.fillWidth: true; text: key.title; color: center.settings.popupTextColor; font.pixelSize: 13 }
            Text { text: key.active ? "开" : "关"; font.pixelSize: 11; color: key.active ? key.tone : center.settings.popupSecondaryTextColor }
            Glyph { visible: !key.settingsLink; text: center.settings.icons.chevron; font.pixelSize: 9; color: center.settings.popupSecondaryTextColor }
            Item { visible: key.settingsLink; implicitWidth: 14 }
        }
        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.tapped()
        }
        IconButton {
            visible: key.settingsLink
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            glyph: center.settings.icons.settings
            iconSize: 12
            tip: "勿扰设置"
            onClicked: center.openUrl("ms-settings:notifications")
        }
    }


    // A menu in the widget's look
    component WidgetMenu: Menu {
        // A window of its own, so it shows whole even past the popup's edges
        popupType: Popup.Window
        // A press on the button that opened it is left to the button, which closes it again
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent
        // Its window is made once and reused, and Windows shows it again where it was, under the popup raised since;
        // raising it before it shows keeps it in front
        onAboutToShow: contentItem.Window.window?.raise()
        // Fades in when it opens, in place of the style's growing from a third of its height
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: center.settings.menuOpenDuration; easing.type: Easing.OutCubic }
        }
        topInset: 0
        leftInset: 0
        rightInset: 0
        bottomInset: 0
        font: center.settings.menuFont
        // Active and inactive only, so disabled controls keep the style's dimmed colours
        palette.active.text: center.settings.menuTextColor
        palette.inactive.text: center.settings.menuTextColor

        background: Rectangle {
            implicitWidth: center.settings.menuWidth
            radius: center.settings.menuRadius
            color: center.settings.menuColor
            border.color: center.settings.menuBorderColor
        }
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: center.theme
    }

    readonly property string edge: bar.edge
    function openUrl(url: string) {
        popup.close()
        Qt.openUrlExternally(url)
    }

    // Opens under the button with its right edge on the button's, so it stays inside the popup
    function toggleMenu(menu: Menu, button: Item) {
        if (menu.visible) {
            menu.close()
            return
        }
        menu.popup(button, button.width - menu.width, button.height)
    }

    function placePopup() {
        const start = mapToGlobal(0, 0)
        const gap = settings.popupGap
        let px = edge === "left" ? start.x + width + gap
            : edge === "right" ? start.x - popup.width - gap : start.x + (width - popup.width) / 2
        let py = edge === "top" ? start.y + height + gap
            : edge === "bottom" ? start.y - popup.height - gap : start.y + (height - popup.height) / 2
        const screen = center.Screen
        px = Math.max(screen.virtualX + 8, Math.min(px, screen.virtualX + screen.width - popup.width - 8))
        py = Math.max(screen.virtualY + 8, Math.min(py, screen.virtualY + screen.desktopAvailableHeight - popup.height - 8))
        popup.x = Math.round(px)
        popup.y = Math.round(py)
    }

    function openPanel() {
        center.section = ""
        placePopup()
        popup.open()
    }

    function quickAdd() {
        center.section = ""
        if (!popup.visible || popup.closing) openPanel()
        center.composing = true
        popup.window.requestActivate()
        Qt.callLater(() => entry.forceActiveFocus())
    }

    function togglePopup() {
        if (popup.visible && !popup.closing) {
            popup.close()
            return
        }
        openPanel()
    }

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "控制中心"
    Accessible.onPressAction: togglePopup()
    Keys.onReturnPressed: togglePopup()
    Keys.onSpacePressed: togglePopup()


    // The popup is a window of its own, so it goes when the widget does
    Component.onDestruction: popup.hide()

    property string section: ""
    property string selectedWifi: ""
    property real pageReveal: 1
    onSectionChanged: {
        center.selectedWifi = ""
        if (popup.visible && !popup.closing) {
            scrollToEditor.stop()
            connectionList.cancelFlick()
            connectionList.contentY = 0
            pageIn.restart()
        }
    }
    NumberAnimation {
        id: pageIn
        target: center
        property: "pageReveal"
        from: 0.2
        to: 1
        duration: 175
        easing.type: Easing.OutCubic
    }
    WifiNetworks {
        id: wifi
        watching: popup.visible && (center.section === "wifi" || center.section === "")
    }
    NetworkTrafficMonitor {
        id: traffic
        interfaceName: "auto"
        updateInterval: 1000
        onDataChanged: center.sampleRates()
    }
    property var samples: []
    property string sampledAdapter: ""
    function sampleRates() {
        const data = traffic.data
        const key = data.connected ? [data.adapterName, data.profileName, data.ipAddress].join("/") : ""
        if (key !== center.sampledAdapter) {
            center.sampledAdapter = key
            center.samples = []
        }
        if (!key) return
        const now = Date.now()
        const recent = center.samples.filter(s => now - s.time < 60000)
        if (recent.length && now - recent[recent.length - 1].time < 500) return
        recent.push({time: now, down: data.downloadRate, up: data.uploadRate})
        center.samples = recent
    }
    function bytes(value: real): string {
        const units = ["B", "KB", "MB", "GB", "TB"]
        let i = 0
        while (value >= 1000 && i < units.length - 1) {
            value /= 1000
            i++
        }
        return value.toFixed(i && value < 100 ? 1 : 0) + " " + units[i]
    }

    Process {
        id: latency
        command: [decodeURIComponent(Qt.resolvedUrl("GatewayLatency.exe").toString().replace(/^file:\/\//, "").replace(/^\/([A-Z]:)/i,"$1")),
                  traffic.data.ipAddress || ""]
        active: popup.visible && center.section === "traffic" && traffic.data.connected && !!traffic.data.ipAddress
        interval: 5000
        timeout: 2500
    }
    NetworkConnections { id: network }
    BluetoothMonitor { id: bluetooth; watching: popup.visible }
    Timer { id: btWarmup; interval: 1600 }
    DoNotDisturb { id: dnd }
    AudioInput { id: microphone }
    PowerSession { id: session }
    User { id: user }

    Hotkey {
        keys: center.settings.hotkey
        onActivated: center.togglePopup()
    }

    Connections {
        target: center.Window.window
        function onVisibleChanged() {
            if (!center.Window.window?.visible)
                popup.hide()
        }
        function onXChanged() { if (popup.visible) center.placePopup() }
        function onYChanged() { if (popup.visible) center.placePopup() }
    }

    Connections {
        target: popup
        function onHeightChanged() { if (popup.visible) center.placePopup() }
    }

    Text {
        id: label

        anchors.verticalCenter: parent.verticalCenter
        text: center.settings.icon
        textFormat: Text.PlainText
        color: center.settings.textColor
        font.family: center.settings.iconFont.family
        font.weight: center.settings.iconFont.weight
        font.variableAxes: center.settings.iconFont.variableAxes
        font.pixelSize: center.settings.iconSize
    }

    MouseArea {
        id: centerButton
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.RightButton) center.quickAdd()
            else center.togglePopup()
        }
    }

    BackdropPopup {
        id: popup

        property real reveal: 0

        objectName: "popup"
        title: "控制中心"
        width: center.settings.popupWidth
        height: Math.min(600, center.Screen.height - 96)
        anchor: centerButton
        // placePopup already positions the window relative to the bar.
        function sideOfAnchor(): string {
            return center.edge === "top" ? "below" : center.edge === "bottom" ? "above"
                : center.edge === "left" ? "right" : "left"
        }
        font: center.settings.popupFont
        theme: center.theme
        backdropItem: surface
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: center.settings.popupOpenDuration; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: center.settings.popupCloseDuration; easing.type: Easing.InCubic }
        onVisibleChanged: {
            if (visible) btWarmup.restart()
            if (!visible) {
                popup.reveal = 0
                popup.pinned = false
                center.composing = entry.text.length > 0
                center.adjusting = false
                center.section = ""
            }
        }

        Rectangle {
            id: surface

            anchors.fill: parent
            radius: center.settings.popupRadius
            color: center.settings.popupColor
            // Active and inactive only, so disabled controls keep the style's dimmed colours
            palette.active.accent: center.settings.accentColor
            palette.inactive.accent: center.settings.accentColor
            border.width: 1
            border.color: center.settings.popupBorderColor
            opacity: popup.reveal
            transform: Translate {
                y: (center.edge === "bottom" ? 8 : -8) * (1 - popup.reveal)
            }

            ColumnLayout {
                id: popupContent
                height: popup.height

                width: parent.width
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 14
                    Layout.rightMargin: 10
                    Layout.topMargin: 14
                    spacing: 10

                    Item {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32

                        // The first letter of your name, until your picture is loaded or when there is none
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: center.settings.popupHoverColor
                            visible: avatar.status !== Image.Ready

                            Text {
                                anchors.centerIn: parent
                                text: user.name.charAt(0).toUpperCase()
                                color: center.settings.popupTextColor
                                font: center.settings.popupTitleFont
                            }
                        }

                        Item {
                            anchors.fill: parent
                            visible: avatar.status === Image.Ready
                            layer.enabled: visible
                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: avatarMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1
                            }

                            Image {
                                id: avatar

                                anchors.fill: parent
                                source: user.picture
                                sourceSize: Qt.size(64, 64)
                                fillMode: Image.PreserveAspectCrop
                            }
                        }

                        Rectangle {
                            id: avatarMask

                            anchors.fill: parent
                            radius: width / 2
                            visible: false
                            layer.enabled: true
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: user.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: center.settings.popupTextColor
                        font: center.settings.popupTitleFont
                    }

                    IconButton {
                        glyph: popup.pinned ? "\ue77a" : "\ue840"
                        highlighted: popup.pinned
                        tip: popup.pinned ? "取消固定" : "固定控制中心"
                        onClicked: popup.pinned = !popup.pinned
                    }

                    IconButton {
                        glyph: center.settings.icons.settings
                        tip: "系统设置"
                        onClicked: center.openUrl("ms-settings:")
                    }

                    IconButton {
                        id: powerButton

                        glyph: center.settings.icons.power
                        tip: "电源"
                        onClicked: center.toggleMenu(powerMenu, powerButton)
                    }
                }

                ColumnLayout {
                    id: home
                    visible: center.section === ""
                    opacity: center.pageReveal
                    transform: Translate { y: 6*(1-center.pageReveal) }
                    Layout.fillWidth: true
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.preferredHeight: implicitHeight
                    spacing: 10
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: links.implicitHeight + 8
                        radius: 18
                        color: center.settings.popupCardColor
                        ColumnLayout {
                            id: links
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 0
                            RowLayout {
                                spacing: 0
                                LinkCard { wlan: true }
                                Rectangle { implicitWidth: 1; implicitHeight: 66; color: center.theme.colors.divider }
                                LinkCard {}
                            }
                            Rectangle { Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; implicitHeight: 1; color: center.theme.colors.divider }
                            RowLayout {
                                spacing: 1
                                Shortcut {
                                    enabled: dnd.available
                                    opacity: enabled ? 1 : 0.5
                                    title: "勿扰模式"
                                    glyph: center.settings.icons.dnd
                                    active: dnd.active
                                    settingsLink: true
                                    onTapped: dnd.toggle(center.settings.dndMode)
                                }
                                Shortcut {
                                    title: "麦克风"
                                    glyph: active ? center.settings.icons.microphone : center.settings.icons.microphoneOff
                                    active: microphone.available && !microphone.muted
                                    onTapped: center.section = "mic"
                        }
                    }
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        visible: output.available || display.available
                        implicitHeight: levels.implicitHeight + 16
                        radius: 18
                        color: center.settings.popupCardColor
                        ColumnLayout {
                            id: levels
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            anchors.topMargin: 8
                            anchors.bottomMargin: 8
                            spacing: 6
                            Level {
                                title: "音量"
                                visible: output.available
                                muted: output.muted
                                amount: output.volume
                                onClicked: output.toggleMute()
                                onChanged: percent => output.setVolume(percent)
                            }
                            Level {
                                title: "亮度"
                                visible: display.available
                                light: true
                                icon: "\ue706"
                                amount: Math.max(0,display.brightness)
                                onClicked: center.openUrl("ms-settings:display")
                                onChanged: percent => display.setBrightness(percent)
                            }
                        }
                    }
                }

                ColumnLayout {
                    visible: center.section === "mix"
                    opacity: center.pageReveal
                    transform: Translate { y: 7*(1-center.pageReveal) }
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 16
                    Layout.topMargin: 0
                    spacing: 12
                    RowLayout {
                        IconButton { glyph: "\ue72b"; tip: "返回控制中心"; onClicked: center.section="" }
                        Text { text: "应用音量"; color: center.settings.popupTextColor; font.pixelSize: 16; font.weight: 600; Layout.fillWidth: true }
                        IconButton { glyph: center.settings.icons.settings; tip: "声音设置"; onClicked: center.openUrl("ms-settings:sound") }
                    }
                    Text {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: output.deviceName || "系统音量"
                        color: center.settings.popupSecondaryTextColor
                        font.pixelSize: 13
                    }
                    Level {
                        title: "系统音量"
                        app: true
                        amount: output.volume
                        muted: output.muted
                        onClicked: output.toggleMute()
                        onChanged: percent => output.setVolume(percent)
                    }
                    ListView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: center.section === "mix" ? output.apps.length : 0
                        ScrollBar.vertical: ScrollBar {}
                        Text { anchors.centerIn: parent; visible: !parent.count; text: "应用播放声音后会显示在这里"; color: center.settings.popupSecondaryTextColor }
                        delegate: Rectangle {
                            id: appRow
                            required property int index
                            readonly property var itemData: output.apps[index] ?? null
                            width: ListView.view.width
                            height: 78
                            radius: 16
                            color: center.settings.popupCardColor
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 2
                                RowLayout {
                                    Image { source: appRow.itemData?.icon || ""; visible: status === Image.Ready; sourceSize: Qt.size(24,24); Layout.preferredWidth: 18; Layout.preferredHeight: 18 }
                                    Text { id: appName; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText; text: appRow.itemData?.name || appRow.itemData?.process || "系统声音"; color: center.settings.popupTextColor; font: center.settings.popupTitleFont }
                                }
                                Level {
                                    title: appName.text
                                    app: true
                                    amount: appRow.itemData?.volume ?? 0
                                    muted: !!appRow.itemData?.muted
                                    onClicked: if(appRow.itemData) output.setAppMuted(appRow.itemData.key,!muted)
                                    onChanged: percent => { if(appRow.itemData) output.setAppVolume(appRow.itemData.key,percent) }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: trafficPanel
                    visible: center.section === "traffic"
                    opacity: center.pageReveal
                    transform: Translate { y: 8 * (1 - center.pageReveal) }
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 12
                    Layout.topMargin: 0
                    radius: 14
                    color: Qt.alpha(center.settings.accentColor, 0.045)
                    readonly property var dataNow: traffic.data
                    readonly property color downColor: center.hues.lake
                    readonly property color upColor: todo.jade
                    readonly property color ink: center.settings.popupTextColor
                    readonly property color muted: center.settings.popupSecondaryTextColor
                    readonly property bool online: dataNow.connected && dataNow.internetAvailable === true
                    readonly property string delay: {
                        const reply = String(latency.output || "").trim()
                        if (!latency.active || !/^\d+$/.test(reply)) return "—"
                        return reply === "0" ? "< 1 ms" : reply + " ms"
                    }
                    component Rate: Rectangle {
                        required property bool download
                        readonly property color tint: download ? trafficPanel.downColor : trafficPanel.upColor
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: 68
                        radius: 11
                        color: center.settings.popupCardColor
                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3
                            Text {
                                text: parent.parent.download ? "↓  下载" : "↑  上传"
                                color: parent.parent.tint
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: !trafficPanel.dataNow.connected ? "—" :
                                    center.bytes(parent.parent.download ? trafficPanel.dataNow.downloadRate : trafficPanel.dataNow.uploadRate) + "/s"
                                color: trafficPanel.ink
                                font.pixelSize: 19
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            IconButton {
                                glyph: "\ue72b"
                                tip: "返回控制中心"
                                onClicked: center.section = ""
                            }
                            Text {
                                Layout.fillWidth: true
                                text: "网络监控"
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                                color: trafficPanel.ink
                            }
                            Rectangle {
                                implicitWidth: 7
                                implicitHeight: 7
                                radius: 4
                                color: trafficPanel.online ? trafficPanel.upColor : center.theme.colors.warning
                            }
                            Text {
                                text: !traffic.data.connected ? "未连接" : trafficPanel.online ? "网络正常" :
                                    traffic.data.internetAvailable === false ? "无互联网" : "已连接"
                                color: trafficPanel.muted
                                font.pixelSize: 12
                                Layout.rightMargin: 6
                            }
                        }
                        RowLayout {
                            spacing: 8
                            Rate { download: true }
                            Rate { download: false }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumHeight: 82
                            radius: 11
                            color: center.settings.popupCardColor
                            Text {
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.margins: 12
                                text: "最近 60 秒"
                                color: trafficPanel.muted
                                font.pixelSize: 12
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 12
                                text: center.bytes(plot.peak) + "/s"
                                color: trafficPanel.muted
                                font.pixelSize: 11
                            }
                            Canvas {
                                id: plot
                                anchors.fill: parent
                                anchors.margins: 13
                                anchors.topMargin: 38
                                readonly property var points: center.samples
                                readonly property real peak: points.reduce((max,s) => Math.max(max,s.down,s.up), 1000)
                                onPointsChanged: if (visible) requestPaint()
                                onVisibleChanged: if (visible) requestPaint()
                                onPaint: {
                                    const g = getContext("2d")
                                    g.reset()
                                    const base = height - 4
                                    g.strokeStyle = center.theme.colors.divider
                                    for (let i = 0; i <= 3; i++) {
                                        const y = 4 + (base - 4) * i / 3
                                        g.beginPath()
                                        g.moveTo(0,y)
                                        g.lineTo(width,y)
                                        g.stroke()
                                    }
                                    if (!points.length) return
                                    const last = points[points.length - 1].time
                                    function trace(key, tint) {
                                        g.beginPath()
                                        g.strokeStyle = tint
                                        g.lineWidth = 2
                                        g.lineJoin = "round"
                                        let y = base
                                        for (let i = 0; i < points.length; i++) {
                                            const x = 4 + (width - 8) * (1 - (last - points[i].time) / 60000)
                                            y = base - points[i][key] / peak * (base - 4)
                                            if (!i || points[i].time - points[i-1].time > 2500) g.moveTo(x,y)
                                            else g.lineTo(x,y)
                                        }
                                        g.stroke()
                                        g.beginPath()
                                        g.arc(width - 4,y,3,0,Math.PI*2)
                                        g.fillStyle = tint
                                        g.fill()
                                    }
                                    trace("down",trafficPanel.downColor)
                                    trace("up",trafficPanel.upColor)
                                }
                            }
                        }
                        RowLayout {
                            Layout.leftMargin: 5
                            Layout.rightMargin: 5
                            Glyph {
                                text: traffic.data.isWifi ? center.settings.icons.wifi : center.settings.icons.ethernet
                                font.pixelSize: 14
                                color: trafficPanel.downColor
                            }
                            Text {
                                Layout.fillWidth: true
                                text: traffic.data.profileName || traffic.data.adapterName || "暂无网络"
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: trafficPanel.ink
                                font.pixelSize: 13
                            }
                            Text {
                                text: "网关延迟  " + trafficPanel.delay
                                color: trafficPanel.muted
                                font.pixelSize: 12
                            }
                        }
                        RowLayout {
                            Layout.leftMargin: 5
                            Layout.rightMargin: 5
                            Layout.bottomMargin: 4
                            Text {
                                Layout.fillWidth: true
                                text: "本次流量"
                                color: trafficPanel.muted
                                font.pixelSize: 12
                            }
                            Text {
                                text: "↓ " + center.bytes(traffic.data.sessionDownloaded)
                                font.pixelSize: 12
                                color: trafficPanel.downColor
                            }
                            Text {
                                Layout.leftMargin: 10
                                text: "↑ " + center.bytes(traffic.data.sessionUploaded)
                                font.pixelSize: 12
                                color: trafficPanel.upColor
                            }
                        }
                    }
                }
                Rectangle {
                    id: connectionsPanel
                    opacity: center.pageReveal
                    transform: Translate { y: 8 * (1 - center.pageReveal) }
                    visible: ["wifi", "bt", "mic"].includes(center.section)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 12
                    Layout.topMargin: 0
                    radius: 14
                    color: Qt.alpha(accent, 0.045)
                    readonly property bool wlan: center.section === "wifi"
                    readonly property bool mic: center.section === "mic"
                    readonly property bool powered: mic ? microphone.available && !microphone.muted :
                        wlan ? wifi.available && wifi.enabled : bluetooth.radioOn
                    readonly property bool scanning: !mic && powered && (wlan ? wifi.scanning : bluetooth.busy)
                    readonly property color accent: mic ? center.hues.mint : wlan ? center.hues.lake : center.hues.iris
                    readonly property color onAccent: accent.hslLightness < 0.56 ? "#ffffff" : "#152238"
                    readonly property color ink: center.settings.popupTextColor
                    readonly property color muted: center.settings.popupSecondaryTextColor
                    readonly property var deviceIcons: ({
                        headphones: "\ue7f6", headset: "\ue95b", speaker: "\ue7f5", phone: "\ue8ea",
                        tablet: "\ue70a", laptop: "\ue7f8", computer: "\ue950", keyboard: "\ue765",
                        mouse: "\ue962", controller: "\ue7fc", watch: "\ue918", camera: "\ue722"
                    })
                    readonly property var wifiErrors: ({
                        accessDenied: "请在位置设置中允许访问 Wi-Fi 信息",
                        accessRevoked: "Wi-Fi 访问权限已撤销",
                        scanFailed: "未能搜索网络，请刷新重试",
                        invalidCredential: "密码有误，请重新输入",
                        connectFailed: "连接失败，请重试",
                        radioDenied: "无法切换 Wi-Fi，请打开系统设置",
                        networkNotAvailable: "该网络已不可用",
                        timeout: "连接超时，请重试",
                        unsupportedAuthenticationProtocol: "请在系统设置中连接此网络"
                    })
                    readonly property string errorText: mic ? "" : wlan ? (wifiErrors[wifi.error] || wifi.error) : bluetooth.error

                    component LinkRow: Rectangle {
                        id: link
                        required property string label
                        required property string detail
                        required property string glyph
                        required property string action
                        property bool active: false
                        property bool working: false
                        signal chosen()
                        width: rows.width
                        height: 54
                        radius: 11
                        readonly property color tint: connectionsPanel.accent
                        color: hit.pressed ? center.theme.colors.selected :
                            hit.containsMouse ? center.settings.controlHoverColor : center.settings.popupCardColor
                        border.color: active ? Qt.alpha(tint, 0.26) : "transparent"
                        Behavior on color { ColorAnimation { duration: 105 } }
                        Behavior on border.color { ColorAnimation { duration: 140 } }
                        Accessible.role: Accessible.Button
                        Accessible.name: [label, detail, action].join(" ")
                        Accessible.onPressAction: if (enabled && !working) chosen()
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 12
                            spacing: 10
                            Rectangle {
                                implicitWidth: 32
                                implicitHeight: 32
                                radius: 16
                                color: link.active ? link.tint : Qt.alpha(link.tint, 0.09)
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Glyph {
                                    anchors.centerIn: parent
                                    text: link.glyph
                                    font.pixelSize: 16
                                    color: link.active ? connectionsPanel.onAccent : link.tint
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 2
                                Text {
                                    Layout.fillWidth: true
                                    text: link.label
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: connectionsPanel.ink
                                    font: center.settings.popupTitleFont
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: link.detail
                                    textFormat: Text.PlainText
                                    elide: Text.ElideRight
                                    color: link.active ? link.tint : connectionsPanel.muted
                                    font.pixelSize: 11
                                }
                            }
                            Rectangle {
                                implicitHeight: 25
                                implicitWidth: Math.max(50, commandLabel.implicitWidth + 18)
                                radius: 12.5
                                color: Qt.alpha(link.tint, hit.containsMouse ? 0.15 : 0.07)
                                Behavior on color { ColorAnimation { duration: 110 } }
                                Text {
                                    id: commandLabel
                                    anchors.centerIn: parent
                                    text: link.action
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                    color: link.tint
                                }
                            }
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            enabled: !link.working
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: link.chosen()
                        }
                    }
                    component DeviceRow: LinkRow {
                        required property string address
                        required property string name
                        required property string kind
                        required property int battery
                        required property bool connected
                        required property bool known
                        required property bool canConnect
                        active: connected
                        working: bluetooth.pending === address
                        enabled: !bluetooth.pending || working
                        label: name || address
                        glyph: connectionsPanel.deviceIcons[kind] || center.settings.icons.bluetooth
                        detail: connected ? "已连接" + (battery >= 0 && battery <= 100 ? "  ·  电量 " + battery + "%" : "")
                            : known ? "已配对" : "可配对"
                        action: working ? "处理中…" : !known ? "配对" : !canConnect ? "管理" : connected ? "断开" : "连接"
                        onChosen: {
                            if (!known || !canConnect) center.openUrl("ms-settings:bluetooth")
                            else if (connected) bluetooth.disconnectDevice(address)
                            else bluetooth.connectDevice(address)
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 5
                            IconButton {
                                glyph: "\ue72b"
                                tip: "返回控制中心"
                                onClicked: center.section = ""
                            }
                            Text {
                                text: connectionsPanel.mic ? "麦克风" : connectionsPanel.wlan ? "Wi-Fi" : "蓝牙"
                                color: connectionsPanel.ink
                                font.pixelSize: 16
                                font.weight: Font.DemiBold
                            }
                            Text {
                                Layout.fillWidth: true
                                text: connectionsPanel.mic ? (!microphone.available ? "未连接" : microphone.muted ? "已静音" : "已开启") : connectionsPanel.scanning ? "搜索中…" : ""
                                color: connectionsPanel.muted
                                font.pixelSize: 11
                            }
                            IconButton {
                                glyph: "\ue72c"
                                visible: !connectionsPanel.mic
                                tip: "重新搜索"
                                enabled: connectionsPanel.powered && !connectionsPanel.scanning
                                RotationAnimator on rotation {
                                    from: 0; to: 360
                                    duration: 1150
                                    loops: Animation.Infinite
                                    running: connectionsPanel.visible && connectionsPanel.scanning
                                }
                                onClicked: {
                                    if (connectionsPanel.wlan) wifi.scan()
                                    else bluetooth.scan()
                                }
                            }
                            IconButton {
                                glyph: center.settings.icons.settings
                                tip: connectionsPanel.mic ? "声音设置" : connectionsPanel.wlan ? "Wi-Fi 设置" : "蓝牙设置"
                                onClicked: {
                                    if (connectionsPanel.mic) center.openUrl("ms-settings:sound")
                                    else if (!connectionsPanel.wlan) center.openUrl("ms-settings:bluetooth")
                                    else if (wifi.error === "accessDenied") center.openUrl("ms-settings:privacy-location")
                                    else center.openUrl("ms-settings:network-wifi")
                                }
                            }
                            Rectangle {
                                id: radioSwitch
                                Layout.leftMargin: 4
                                Layout.rightMargin: 4
                                implicitWidth: 38
                                implicitHeight: 22
                                radius: 11
                                enabled: connectionsPanel.mic ? microphone.available : !connectionsPanel.wlan || wifi.available
                                color: connectionsPanel.powered ? connectionsPanel.accent : Qt.alpha(connectionsPanel.ink,0.24)
                                Behavior on color { ColorAnimation { duration: 135 } }
                                Accessible.role: Accessible.CheckBox
                                Accessible.name: connectionsPanel.mic ? "麦克风输入" : connectionsPanel.wlan ? "Wi-Fi" : "蓝牙"
                                Accessible.checked: connectionsPanel.powered
                                Accessible.onPressAction: radioSwitch.toggleRadio()
                                function toggleRadio() {
                                    if (connectionsPanel.mic) microphone.toggleMute()
                                    else if (connectionsPanel.wlan) wifi.setEnabled(!wifi.enabled)
                                    else bluetooth.setRadio(!bluetooth.radioOn)
                                }
                                Rectangle {
                                    x: connectionsPanel.powered ? 19 : 3
                                    y: 3
                                    width: 16; height: 16; radius: 8
                                    color: connectionsPanel.powered ? connectionsPanel.onAccent : "white"
                                    Behavior on x { NumberAnimation { duration: 155; easing.type: Easing.OutCubic } }
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: radioSwitch.toggleRadio()
                                }
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            Layout.leftMargin: 6
                            text: connectionsPanel.errorText
                            visible: text !== ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            color: center.theme.colors.critical
                            font.pixelSize: 12
                        }
                        Rectangle {
                            visible: connectionsPanel.mic && microphone.available
                            Layout.fillWidth: true
                            implicitHeight: 52
                            radius: 11
                            color: center.settings.popupCardColor
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10
                                Text {
                                    text: "输入音量"
                                    color: connectionsPanel.ink
                                    font.pixelSize: 13
                                }
                                Level {
                                    title: "麦克风输入音量"
                                    icon: center.settings.icons.microphone
                                    app: true
                                    muted: microphone.muted
                                    amount: microphone.volume
                                    onClicked: microphone.toggleMute()
                                    onChanged: percent => microphone.setVolume(percent)
                                }
                            }
                        }
                        Flickable {
                            id: connectionList
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true
                            contentHeight: rows.implicitHeight
                            boundsBehavior: Flickable.StopAtBounds
                            flickableDirection: Flickable.VerticalFlick
                            onMovementStarted: scrollToEditor.stop()
                            onContentHeightChanged: {
                                if (!moving && contentY > contentHeight - height)
                                    contentY = Math.max(0, contentHeight - height)
                            }
                            ScrollBar.vertical: ScrollBar { width: 4 }
                            Column {
                                id: rows
                                width: connectionList.width - 4
                                spacing: 6
                                Text {
                                    visible: inputs.count > 0
                                    text: "输入设备"
                                    color: connectionsPanel.muted
                                    leftPadding: 6
                                    font.pixelSize: 12
                                }
                                Repeater {
                                    id: inputs
                                    model: connectionsPanel.mic ? microphone.devices : null
                                    delegate: LinkRow {
                                        required property var modelData
                                        active: modelData.current
                                        label: modelData.name
                                        glyph: active && microphone.muted ? center.settings.icons.microphoneOff : center.settings.icons.microphone
                                        detail: active ? "默认输入设备" : "可用输入设备"
                                        action: active ? "使用中" : "切换"
                                        onChosen: if (!active) microphone.setDevice(modelData.id)
                                    }
                                }
                                Repeater {
                                    id: networks
                                    model: connectionsPanel.wlan && wifi.enabled ? wifi.networks : null
                                    delegate: Item {
                                        id: ap
                                        required property int index
                                        required property string ssid
                                        required property bool hidden
                                        required property int quality
                                        required property bool secured
                                        required property bool known
                                        required property bool connected
                                        readonly property bool expanded: center.selectedWifi !== "" &&
                                            center.selectedWifi === ssid && !hidden && !connected && secured && !known
                                        readonly property int strength: Math.max(0, Math.min(3, Math.ceil(quality / 25) - 1))
                                        width: rows.width
                                        height: networkRow.height + editor.height
                                        LinkRow {
                                            id: networkRow
                                            active: ap.connected || ap.expanded
                                            working: wifi.connecting && wifi.connectingTo === ap.ssid
                                            enabled: !wifi.connecting || working
                                            label: ap.hidden ? "隐藏网络" : ap.ssid
                                            glyph: String.fromCharCode((ap.secured ? 0xe670 : 0xec3c) + ap.strength)
                                            detail: [ap.connected ? "已连接" : ap.known ? "已保存" : "",
                                                ap.secured ? "加密" : "开放", ap.quality >= 0 ? "信号 " + ap.quality + "%" : ""].filter(Boolean).join("  ·  ")
                                            action: working ? "连接中…" : ap.connected ? "断开" : ap.hidden ? "设置" : ap.expanded ? "收起" : "连接"
                                            onChosen: {
                                                if (ap.hidden) center.openUrl("ms-settings:network-wifi")
                                                else if (ap.connected) wifi.disconnectNetwork()
                                                else if (ap.secured && !ap.known) center.selectedWifi = ap.expanded ? "" : ap.ssid
                                                else wifi.connectTo(ap.ssid, "", false)
                                            }
                                        }
                                        Loader {
                                            id: editor
                                            anchors.top: networkRow.bottom
                                            width: parent.width
                                            active: ap.expanded
                                            height: active ? 46 : 0
                                            clip: true
                                            Behavior on height { NumberAnimation { duration: 155; easing.type: Easing.OutCubic } }
                                            onLoaded: {
                                                item.focusPassword()
                                                // The previous editor may still be collapsing above this row.
                                                const finalTop = ap.index * (networkRow.height + rows.spacing)
                                                const end = finalTop + networkRow.height + 46
                                                scrollToEditor.stop()
                                                if (end > connectionList.contentY + connectionList.height) {
                                                    scrollToEditor.to = end - connectionList.height
                                                    scrollToEditor.restart()
                                                }
                                            }
                                            sourceComponent: Component {
                                                Item {
                                                    function focusPassword() { password.forceActiveFocus() }
                                                    RowLayout {
                                                        width: parent.width
                                                        y: 6
                                                        height: 38
                                                        TextField {
                                                            id: password
                                                            Layout.fillWidth: true
                                                            Layout.fillHeight: true
                                                            leftPadding: 12
                                                            font.family: "Microsoft YaHei UI"
                                                            font.pixelSize: 13
                                                            color: connectionsPanel.ink
                                                            placeholderTextColor: connectionsPanel.muted
                                                            echoMode: TextInput.Password
                                                            placeholderText: "输入网络密码"
                                                            background: Rectangle {
                                                                radius: 9
                                                                color: center.settings.controlColor
                                                                border.color: password.activeFocus ? connectionsPanel.accent : center.settings.controlBorderColor
                                                            }
                                                            onAccepted: if (join.enabled) join.clicked()
                                                        }
                                                        Button {
                                                            id: join
                                                            Layout.fillHeight: true
                                                            Layout.preferredWidth: 64
                                                            enabled: password.text.length > 0 && !wifi.connecting
                                                            contentItem: Text {
                                                                text: "连接"
                                                                color: connectionsPanel.onAccent
                                                                verticalAlignment: Text.AlignVCenter
                                                                horizontalAlignment: Text.AlignHCenter
                                                            }
                                                            background: Rectangle {
                                                                color: connectionsPanel.accent
                                                                radius: 9
                                                                opacity: !join.enabled ? 0.45 : join.down ? 0.8 : 1
                                                            }
                                                            onClicked: {
                                                                const secret = password.text
                                                                password.clear()
                                                                wifi.connectTo(ap.ssid, secret, false)
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                                Text {
                                    visible: paired.count > 0
                                    text: "我的设备"
                                    color: connectionsPanel.muted
                                    leftPadding: 6
                                    font.pixelSize: 12
                                }
                                Repeater {
                                    id: paired
                                    model: center.section === "bt" && bluetooth.radioOn ? bluetooth.devices : null
                                    delegate: DeviceRow {}
                                }
                                Text {
                                    visible: nearby.count > 0
                                    text: "附近设备"
                                    color: connectionsPanel.muted
                                    leftPadding: 6
                                    topPadding: paired.count > 0 ? 5 : 0
                                    font.pixelSize: 12
                                }
                                Repeater {
                                    id: nearby
                                    model: center.section === "bt" && bluetooth.radioOn ? bluetooth.nearby : null
                                    delegate: DeviceRow {}
                                }
                            }
                            NumberAnimation {
                                id: scrollToEditor
                                target: connectionList
                                property: "contentY"
                                duration: 155
                                easing.type: Easing.OutCubic
                            }
                            Column {
                                anchors.centerIn: parent
                                visible: networks.count + paired.count + nearby.count + inputs.count === 0
                                spacing: 12
                                Glyph {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: connectionsPanel.mic ? center.settings.icons.microphoneOff : connectionsPanel.wlan ? center.settings.icons.wifi : center.settings.icons.bluetooth
                                    color: connectionsPanel.powered ? connectionsPanel.accent : center.theme.colors.textTertiary
                                    font.pixelSize: 28
                                }
                                Text {
                                    color: connectionsPanel.muted
                                    font.pixelSize: 13
                                    text: connectionsPanel.mic ? "未检测到输入设备" : connectionsPanel.wlan && !wifi.available ? "Wi-Fi 暂不可用"
                                        : !connectionsPanel.powered ? (connectionsPanel.wlan ? "Wi-Fi 已关闭" : "蓝牙已关闭")
                                        : connectionsPanel.scanning ? (connectionsPanel.wlan ? "正在查找网络…" : "正在查找设备…")
                                        : connectionsPanel.wlan ? "未发现可用网络" : "未发现蓝牙设备"
                                }
                            }
                        }
                    }
                }


                Rectangle {
                    id: todo
                    opacity: center.pageReveal
                    transform: Translate { y: 6 * (1 - center.pageReveal) }
                    visible: center.section === ''
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 16
                    Layout.topMargin: 0
                    implicitHeight: 120
                    radius: 14
                    color: "transparent"
                    readonly property color ink: center.theme.colors.text
                    readonly property color muted: center.settings.popupSecondaryTextColor
                    readonly property color blue: center.settings.accentColor
                    readonly property bool night: center.theme.colors.background.hslLightness < 0.5
                    readonly property color violet: todo.night ? "#bca6ff" : "#7955c4"
                    readonly property color coral: todo.night ? "#ff9a91" : "#c44246"
                    readonly property color amber: todo.night ? "#ffcc72" : "#b56a08"
                    readonly property color jade: todo.night ? "#72d9b7" : "#188163"

                    function taskColor(item) {
                        if (item.done) return jade
                        if (item.due && item.due < today) return coral
                        if (item.star) return amber
                        if (item.due === today) return violet
                        return Qt.alpha(ink,0.40)
                    }
                    readonly property color card: center.settings.popupCardColor
                    readonly property var tasks: TaskStore.tasks
                    property int tab: 0
                    onTabChanged: {
                        list.positionViewAtBeginning()
                        listIn.restart()
                    }
                    property bool star: false
                    property string due: ""
                    property string today: Qt.formatDate(new Date(), "yyyy-MM-dd")
                    Timer {
                        interval: 30000
                        running: popup.visible
                        repeat: true
                        triggeredOnStart: true
                        onTriggered: todo.today = Qt.formatDate(new Date(), "yyyy-MM-dd")
                    }
                    function matches(t, n) {
                        if (n === 4) return t.done
                        if (t.done) return false
                        if (n === 1) return t.due === today
                        if (n === 2) return !!t.due && t.due < today
                        if (n === 3) return t.star
                        return true
                    }
                    function add() {
                        const title = entry.text.trim()
                        if (!title) return
                        const task = {title: title, done: false, star: star, due: due}
                        if (!matches(task, tab)) tab = 0
                        TaskStore.add(task)
                        entry.clear()
                        star = tab === 3
                        due = tab === 1 ? today : ""
                        list.positionViewAtBeginning()
                        center.composing = false
                    }
                    component TodoGlyph: Canvas {
                        id: art
                        required property string symbol
                        property color tone: todo.blue
                        implicitWidth: 20
                        implicitHeight: 20
                        onToneChanged: requestPaint()
                        onSymbolChanged: requestPaint()
                        onPaint: {
                            const g = getContext("2d")
                            g.reset()
                            g.scale(width / 24, height / 24)
                            g.lineWidth = 1.9
                            g.lineCap = "round"
                            g.lineJoin = "round"
                            g.strokeStyle = art.tone.toString()
                            g.fillStyle = art.tone.toString()
                            function dot(x,y,r) {
                                g.beginPath()
                                g.arc(x,y,r,0,2*Math.PI)
                                g.fill()
                            }
                            function tick() {
                                g.beginPath()
                                g.moveTo(7.6,12.2)
                                g.lineTo(10.6,15.2)
                                g.lineTo(16.6,9)
                                g.stroke()
                            }
                            if (symbol === "journal") {
                                g.lineWidth = 1.65
                                g.beginPath()
                                g.moveTo(4.5,7.5); g.lineTo(6.4,9.4); g.lineTo(9.5,5.8)
                                g.moveTo(12.5,7.7); g.lineTo(20,7.7)
                                g.moveTo(12.5,16.3); g.lineTo(18,16.3)
                                g.stroke()
                                g.beginPath()
                                g.arc(7,16.3,1.85,0,Math.PI*2)
                                g.stroke()
                            } else if (symbol === "calendar") {
                                g.lineWidth = 1.7
                                g.beginPath()
                                g.roundedRect(3.5,5,17,16,3,3)
                                g.moveTo(4,10); g.lineTo(20,10)
                                g.moveTo(8,3); g.lineTo(8,7)
                                g.moveTo(16,3); g.lineTo(16,7)
                                g.stroke()
                                dot(9,15,1.35)
                            } else if (symbol === "plus") {
                                g.beginPath()
                                g.moveTo(5,12); g.lineTo(19,12)
                                g.moveTo(12,5); g.lineTo(12,19)
                                g.stroke()
                            } else if (symbol === "more") {
                                for (const x of [5,12,19]) dot(x,12,1.65)
                            } else if (symbol === "done" || symbol === "open") {
                                g.beginPath()
                                g.lineWidth = 1.65
                                g.arc(12,12,9.1,0,2*Math.PI)
                                if (symbol === "done") {
                                    g.fill()
                                    g.strokeStyle = todo.night ? "#102b25" : "#ffffff"
                                    tick()
                                } else g.stroke()
                            } else {
                                g.beginPath()
                                for (let i=0; i<10; i++) {
                                    const angle = Math.PI * i / 5 - Math.PI / 2
                                    const r = i % 2 ? 4.9 : 10
                                    if (i === 0) g.moveTo(12,2)
                                    else g.lineTo(12 + r*Math.cos(angle),12 + r*Math.sin(angle))
                                }
                                g.closePath()
                                if (symbol === "starred") g.fill()
                                else g.stroke()
                            }
                        }
                    }
                    component Action: Text {
                        id: action
                        signal tapped()
                        property string symbol: ""
                        property bool primary: false
                        property string hint: ""
                        color: todo.ink
                        font.pixelSize: 18
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        Accessible.role: Accessible.Button
                        Accessible.name: hint || text
                        Accessible.onPressAction: tapped()
                        Rectangle {
                            anchors.fill: parent
                            radius: 9
                            z: -1
                            color: action.primary ? todo.blue : pointer.containsMouse ? Qt.alpha(todo.blue,0.12) : "transparent"
                            opacity: pointer.pressed ? 0.68 : 1
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }
                        TodoGlyph {
                            anchors.centerIn: parent
                            visible: action.symbol !== ""
                            symbol: action.symbol
                            tone: action.primary ? center.settings.onAccentColor : pointer.containsMouse ? todo.blue : action.color
                        }
                        ToolTip.visible: pointer.containsMouse && hint !== ""
                        ToolTip.text: hint
                        ToolTip.delay: 500
                        MouseArea {
                            id: pointer
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: action.tapped()
                        }
                    }
                    component DateButton: Action {
                        id: dates
                        readonly property bool menuOpen: dateMenu.visible && dateMenu.owner === dates
                        required property string value
                        signal picked(string date)
                        text: value ? value.slice(5) : ""
                        symbol: value ? '' : 'calendar'
                        hint: value || '设置截止日期'
                        font.pixelSize: 12
                        Layout.preferredWidth: value ? 46 : 28
                        color: value && value < todo.today ? todo.coral : value === todo.today ? todo.violet : value ? todo.blue : todo.muted
                        onTapped: {
                            dateMenu.owner = dates
                            center.toggleMenu(dateMenu, dates)
                        }
                    }

                    // Reuse one menu across the input and all visible task rows.
                    WidgetMenu {
                        id: dateMenu
                        property var owner: null
                        MenuItem { text: "无日期"; onTriggered: dateMenu.owner?.picked("") }
                        Repeater {
                            model: 8
                            delegate: MenuItem {
                                required property int index
                                readonly property string day: {
                                    const date = new Date(todo.today + "T12:00:00")
                                    date.setDate(date.getDate() + index - 1)
                                    return Qt.formatDate(date, "yyyy-MM-dd")
                                }
                                text: ["昨天", "今天", "明天"][index] || day
                                onTriggered: dateMenu.owner?.picked(day)
                            }
                        }
                    }
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 0
                        spacing: 7
                        RowLayout {
                            spacing: 9
                            Text {
                                text: "待办"
                                font.pixelSize: 17
                                font.weight: Font.DemiBold
                                color: todo.ink
                            }
                            Rectangle {
                                implicitWidth: Math.max(21, pendingCount.implicitWidth + 12)
                                implicitHeight: 20
                                radius: 10
                                color: Qt.alpha(todo.blue,0.095)
                                Text {
                                    id: pendingCount
                                    anchors.centerIn: parent
                                    text: todo.tasks.filter(t => !t.done).length
                                    font.pixelSize: 12
                                    font.weight: 600
                                    color: todo.blue
                                }
                            }
                            Text {
                                text: Qt.formatDate(new Date(todo.today + "T12:00:00"), "M月d日")
                                font.pixelSize: 12
                                color: todo.muted
                                Layout.fillWidth: true
                            }
                            Action {
                                symbol: "plus"
                                hint: center.composing ? "收起输入框" : "添加待办"
                                color: todo.blue
                                onTapped: { if(center.composing) center.composing=false; else center.quickAdd() }
                            }
                            Action { symbol: "more"; hint: "更多操作"; onTapped: more.open()
                                Menu {
                                    id: more
                                    MenuItem {
                                        text: "清除已完成…"
                                        enabled: todo.tasks.some(t => t.done)
                                        onTriggered: confirmClear.open()
                                    }
                                }
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Repeater {
                                model: ["全部", "今天", "已逾期", "重要", "已完成"]
                                delegate: Rectangle {
                                    id: tabButton
                                    required property int index
                                    required property string modelData
                                    readonly property bool selected: todo.tab === index
                                    Layout.fillWidth: true
                                    implicitWidth: label.implicitWidth + 10
                                    implicitHeight: 32
                                    radius: 9
                                    color: tabHover.hovered ? center.settings.popupHoverColor : "transparent"
                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        width: tabButton.selected ? 20 : 0
                                        height: 3
                                        radius: 1.5
                                        color: todo.blue
                                        Behavior on width { NumberAnimation { duration: 145; easing.type: Easing.OutCubic } }
                                    }
                                    HoverHandler { id: tabHover; cursorShape: Qt.PointingHandCursor }
                                    Behavior on color { ColorAnimation { duration: 115 } }
                                    Text {
                                        id: label
                                        anchors.centerIn: parent
                                        text: tabButton.modelData
                                        color: tabButton.selected ? todo.blue : todo.muted
                                        font.bold: tabButton.selected
                                        font.pixelSize: 13
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            todo.tab = tabButton.index
                                            if (!entry.text) {
                                                todo.star = todo.tab === 3
                                                todo.due = todo.tab === 1 ? todo.today : ""
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            visible: center.composing
                            implicitHeight: 42
                            radius: 10
                            color: entry.activeFocus ? todo.card : Qt.alpha(todo.blue, 0.055)
                            border.color: entry.activeFocus ? Qt.alpha(todo.blue,0.48) : "transparent"
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 7
                                anchors.rightMargin: 8
                                spacing: 3
                                Action {
                                    symbol: "plus"
                                    primary: entry.text.trim().length > 0
                                    color: todo.blue
                                    hint: "添加待办"
                                    onTapped: entry.text.trim() ? todo.add() : entry.forceActiveFocus()
                                }
                                TextField {
                                    id: entry
                                    Layout.fillWidth: true
                                    leftPadding: 3
                                    placeholderText: "添加待办"
                                    color: todo.ink
                                    placeholderTextColor: todo.muted
                                    font.pixelSize: 14
                                    background: Item {}
                                    onAccepted: todo.add()
                                }
                                DateButton {
                                    visible: entry.activeFocus || entry.text.length > 0 || !!todo.due
                                    value: todo.due
                                    onPicked: date => todo.due = date
                                }
                                Action {
                                    visible: entry.activeFocus || entry.text.length > 0 || todo.star
                                    symbol: todo.star ? "starred" : "star"
                                    color: todo.star ? todo.amber : todo.muted
                                    onTapped: todo.star = !todo.star
                                }
                            }
                        }
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumHeight: 40
                            Layout.fillHeight: true
                            radius: 14
                            color: "transparent"
                            ListView {
                                id: list
                                flickableDirection: Flickable.VerticalFlick
                                reuseItems: false
                                NumberAnimation {
                                    id: listIn
                                    target: list
                                    property: "opacity"
                                    from: 0.35
                                    to: 1
                                    duration: 130
                                    easing.type: Easing.OutCubic
                                }
                                anchors.fill: parent
                                anchors.margins: 0
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds
                                model: todo.tasks.map((t,i) => i).filter(i => todo.matches(todo.tasks[i], todo.tab))
                                ScrollBar.vertical: ScrollBar {
                                    id: taskScroll
                                    visible: list.contentHeight > list.height + 1
                                    background: Item {}
                                    width: 5
                                    contentItem: Rectangle {
                                        radius: 2
                                        color: Qt.alpha(todo.blue, taskScroll.active ? 0.55 : 0.24)
                                    }
                                }
                                Text {
                                    anchors.centerIn: parent
                                    visible: list.count === 0
                                    text: ["暂无待办", "今天没有待办", "没有逾期任务", "暂无重要任务", "暂无已完成任务"][todo.tab]
                                    color: todo.muted
                                    font.pixelSize: 13
                                }
                                delegate: Rectangle {
                                    id: taskRow
                                    required property int index
                                    required property int modelData
                                    readonly property var task: todo.tasks[modelData] || {}
                                    readonly property bool hovered: rowHover.hovered || calendarButton.menuOpen
                                    width: list.width
                                    height: Math.max(46, titleText.implicitHeight + 20)
                                    radius: 8
                                    readonly property color tint: todo.taskColor(task)
                                    color: Qt.alpha(tint, hovered ? 0.09 : task.star || task.done || task.due ? 0.04 : 0)
                                    Behavior on color { ColorAnimation { duration: 110 } }
                                    HoverHandler { id: rowHover; blocking: false }
                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.leftMargin: 40
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        height: 1
                                        visible: taskRow.index < list.count - 1 && !taskRow.hovered
                                        color: Qt.alpha(todo.ink, 0.048)
                                    }
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 4
                                        anchors.rightMargin: 5
                                        spacing: 6
                                        Action {
                                            symbol: taskRow.task.done ? "done" : "open"
                                            hint: taskRow.task.done ? "恢复待办" : "标记完成"
                                            color: taskRow.tint
                                            onTapped: TaskStore.change(taskRow.modelData, {done: !taskRow.task.done})
                                        }
                                        Text {
                                            id: titleText
                                            Layout.fillWidth: true
                                            text: taskRow.task.title || ""
                                            textFormat: Text.PlainText
                                            wrapMode: Text.Wrap
                                            font.pixelSize: 14
                                            font.strikeout: !!taskRow.task.done
                                            color: taskRow.task.done ? todo.muted : todo.ink
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                                onClicked: event => {
                                                    if (event.button === Qt.RightButton)
                                                        confirmDelete.ask(taskRow.modelData)
                                                    else
                                                        TaskStore.change(taskRow.modelData, {done: !taskRow.task.done})
                                                }
                                            }
                                        }
                                        DateButton {
                                            id: calendarButton
                                            opacity: value || taskRow.hovered ? 1 : 0
                                            value: taskRow.task.due || ""
                                            onPicked: date => TaskStore.change(taskRow.modelData, {due: date})
                                        }
                                        Action {
                                            opacity: taskRow.task.star || taskRow.hovered ? 1 : 0
                                            symbol: taskRow.task.star ? "starred" : "star"
                                            hint: taskRow.task.star ? "取消重要" : "标为重要"
                                            color: taskRow.task.star ? todo.amber : todo.muted
                                            onTapped: TaskStore.change(taskRow.modelData, {star: !taskRow.task.star})
                                        }
                                        IconButton {
                                            objectName: "deleteTask"
                                            glyph: "\ue74d"
                                            tip: "删除待办"
                                            padding: 10
                                            enabled: taskRow.hovered
                                            opacity: enabled ? 1 : 0
                                            Behavior on opacity { NumberAnimation { duration: 100 } }
                                            onClicked: confirmDelete.ask(taskRow.modelData)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Dialog {
                        id: confirmDelete
                        property int taskIndex: -1
                        property var targetTask: null
                        function ask(index) {
                            taskIndex = index
                            targetTask = todo.tasks[index]
                            open()
                        }
                        anchors.centerIn: parent
                        width: Math.min(310, todo.width - 24)
                        modal: true
                        title: "删除这条待办？"
                        contentItem: Label {
                            text: confirmDelete.targetTask?.title || ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                        }
                        footer: DialogButtonBox {
                            Button { text: "取消"; DialogButtonBox.buttonRole: DialogButtonBox.RejectRole }
                            Button { text: "删除"; DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole }
                        }
                        onAccepted: {
                            if (targetTask && todo.tasks[taskIndex] === targetTask)
                                TaskStore.save(todo.tasks.filter((task, index) => index !== taskIndex))
                        }
                        onClosed: targetTask = null
                    }
                    Dialog {
                        id: confirmClear
                        anchors.centerIn: parent
                        modal: true
                        title: "删除所有已完成的待办？"
                        standardButtons: Dialog.Ok | Dialog.Cancel
                        onAccepted: TaskStore.save(todo.tasks.filter(t => !t.done))
                    }
                }
            }
            WidgetMenu {
                id: powerMenu

                MenuItem {
                    text: "锁屏"
                    onTriggered: { popup.close(); session.run("lock") }
                }

                MenuItem {
                    text: "睡眠"
                    onTriggered: { popup.close(); session.run("sleep") }
                }

                MenuItem {
                    text: "注销"
                    onTriggered: { popup.close(); session.run("signout") }
                }

                MenuSeparator {}

                MenuItem {
                    text: "重启"
                    onTriggered: { popup.close(); session.run("restart") }
                }

                MenuItem {
                    text: "关机"
                    onTriggered: { popup.close(); session.run("shutdown") }
                }
            }
        }
    }
}
