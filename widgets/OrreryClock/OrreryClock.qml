pragma ComponentBehavior: Bound

// Orrery clock: the hours stacked over the minutes, then the weekday and the day of the month, on a bar at the left
// or right edge; one line on a bar at the top or bottom. A click opens a calendar with the time to the second.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes
import "../OrreryTodo"
import "../OrreryHub"

Item {
    id: root

    component CalendarWeather: Item {
        id: panel
        required property var style
        readonly property bool dark: style.popupColor.hslLightness < 0.5
        readonly property int code: forecast.ready ? (forecast.current.weatherCode ?? -1) : -1
        readonly property bool night: forecast.ready && !forecast.current.isDay
        readonly property string city: forecast.location?.name || ""
        readonly property string description: ({
            0: "晴", 1: "晴间多云", 2: "多云", 3: "阴",
            45: "雾", 48: "冻雾", 51: "毛毛雨", 53: "细雨", 55: "细雨",
            56: "冻毛毛雨", 57: "冻毛毛雨", 61: "小雨", 63: "中雨", 65: "大雨",
            66: "冻雨", 67: "冻雨", 71: "小雪", 73: "中雪", 75: "大雪", 77: "米雪",
            80: "阵雨", 81: "阵雨", 82: "强阵雨", 85: "阵雪", 86: "强阵雪",
            95: "雷雨", 96: "雷雨冰雹", 97: "强雷雨", 99: "雷雨冰雹"
        })[code] || ""

        WeatherForecast {
            id: forecast
            locationId: OrreryStore.weatherLocationId
            units: "metric"
            forecastDays: 1
            hideDecimal: true
        }

        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: caption.top
            spacing: 6
            Canvas {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                width: 36
                height: 36
                readonly property int code: panel.code
                readonly property bool night: panel.night
                readonly property bool dark: panel.dark
                onCodeChanged: requestPaint()
                onNightChanged: requestPaint()
                onDarkChanged: requestPaint()
                onPaint: {
                    const ctx = getContext("2d")
                    ctx.reset()
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.lineWidth = 2
                    const blue = dark ? "#9ad3ff" : "#3986d4"
                    if (code >= 0 && code <= 2) {
                        ctx.save()
                        if (code > 0) { ctx.translate(0, -1); ctx.scale(0.74, 0.74) }
                        if (night) {
                            ctx.fillStyle = dark ? "#c0c7ff" : "#6571c8"
                            ctx.beginPath()
                            ctx.moveTo(17, 5)
                            ctx.bezierCurveTo(0, 8, 3, 33, 21, 30)
                            ctx.quadraticCurveTo(29, 28, 31, 20)
                            ctx.bezierCurveTo(21, 24, 13, 15, 17, 5)
                            ctx.fill()
                            ctx.fillStyle = "#efb04b"
                            ctx.beginPath()
                            ctx.moveTo(25, 4); ctx.lineTo(26.5, 8.5); ctx.lineTo(30, 10)
                            ctx.lineTo(26.5, 11.5); ctx.lineTo(25, 16); ctx.lineTo(23.5, 11.5)
                            ctx.lineTo(20, 10); ctx.lineTo(23.5, 8.5); ctx.fill()
                        } else {
                            ctx.fillStyle = ctx.strokeStyle = "#efa635"
                            ctx.beginPath(); ctx.arc(18, 18, 8.5, 0, Math.PI * 2); ctx.fill()
                            ctx.translate(18, 18)
                            for (let i = 0; i < 8; ++i) {
                                ctx.rotate(Math.PI / 4)
                                ctx.beginPath(); ctx.moveTo(12, 0); ctx.lineTo(15, 0); ctx.stroke()
                            }
                        }
                        ctx.restore()
                    }
                    if (code === 0) return
                    ctx.save()
                    if (code < 0 || code <= 3) ctx.translate(0, 5)
                    if (code === 1 || code === 2) { ctx.translate(7, 6); ctx.scale(0.8, 0.8) }
                    ctx.beginPath()
                    ctx.moveTo(9, 23)
                    ctx.bezierCurveTo(0, 23, 0, 11, 9, 11)
                    ctx.bezierCurveTo(11, 0, 26, 1, 27, 11)
                    ctx.bezierCurveTo(36, 11, 36, 23, 27, 23)
                    ctx.closePath()
                    ctx.fillStyle = dark ? "#455f88" : "#d7eaff"
                    ctx.strokeStyle = blue
                    ctx.fill(); ctx.stroke()
                    ctx.restore()
                    ctx.strokeStyle = ctx.fillStyle = blue
                    if (code >= 95) {
                        ctx.fillStyle = "#efa635"
                        ctx.beginPath(); ctx.moveTo(19, 17); ctx.lineTo(12, 27); ctx.lineTo(18, 27)
                        ctx.lineTo(16, 35); ctx.lineTo(25, 23); ctx.lineTo(19, 23); ctx.fill()
                    } else if (code >= 51) {
                        const snow = (code >= 71 && code <= 77) || code >= 85
                        for (let x = 11; x <= 25; x += 7) {
                            const y = x === 18 ? 29 : 27
                            ctx.beginPath()
                            if (snow) { ctx.arc(x, y + 1, 1.7, 0, 2 * Math.PI); ctx.fill() }
                            else { ctx.moveTo(x, y); ctx.lineTo(x - 2, y + 4); ctx.stroke() }
                        }
                    } else if (code >= 45) {
                        ctx.beginPath(); ctx.moveTo(6, 27); ctx.lineTo(30, 27)
                        ctx.moveTo(10, 31); ctx.lineTo(26, 31); ctx.stroke()
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: forecast.ready ? forecast.values.temp : "—"
                color: panel.style.popupTextColor
                font.family: panel.style.popupTimeFont.family
                font.pixelSize: 25
                font.weight: 450
            }
        }
        Text {
            id: caption
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: parent.width
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font: panel.style.popupFont
            color: panel.style.popupSecondaryTextColor
            text: !forecast.hasLocation ? "请在设置中选城市"
                : !forecast.ready ? (forecast.error ? "天气暂不可用" : "正在更新…")
                : hover.hovered ? forecast.values.min_temp + "  –  " + forecast.values.max_temp
                : panel.city + (panel.description ? "  ·  " + panel.description : "")
        }
        HoverHandler { id: hover }
    }

    component Icons: QtObject {
        property string previous
        property string next
    }

    component Settings: QtObject {
        required property Theme theme

        // 24-hour clock, or 12-hour with AM and PM in the calendar
        property bool use24h: true
        // Shows the weekday and day under the time
        property bool showDate: true
        // Patterns of Qt.formatDateTime for the date under the time, and for the calendar's heading
        property string weekdayFormat: "ddd"
        property string dayFormat: "d日"
        property string longDateFormat: "yyyy年M月d日  dddd"
        // The calendar's language and first day of the week, such as "en_GB" or "de_DE"; "" for Windows' own
        property string locale: "zh_CN"
        // Keys that open the calendar, such as "alt+shift+c"; "" for none
        property string hotkey: ""
        property color hourColor: theme.colors.text
        property color minuteColor: theme.colors.accent
        property color dateColor: theme.colors.textTertiary
        property color dividerColor: theme.colors.divider
        property int timeSize: 19
        property int timeWeight: 650
        property int dateSize: 10
        property font iconFont
        iconFont.family: theme.popup.iconFont.family
        iconFont.weight: theme.popup.iconFont.weight
        iconFont.variableAxes: theme.popup.iconFont.variableAxes
        readonly property Icons icons: Icons {
            previous: "\ue76b"
            next: "\ue76c"
        }
        // The calendar popup: the theme's, unless set here
        property int popupWidth: 338
        property color popupColor: theme.popup.background
        property color popupBorderColor: theme.popup.border
        property color popupTextColor: theme.colors.text
        property color popupSecondaryTextColor: theme.colors.textSecondary
        property color popupTertiaryTextColor: theme.colors.textTertiary
        property color popupHoverColor: theme.colors.hover
        property color popupAccentColor: theme.colors.accent
        property color popupOnAccentColor: theme.colors.textOnAccent
        property real popupRadius: theme.popup.radius
        property real popupGap: theme.popup.gap
        property int popupOpenDuration: theme.popup.openDuration
        property int popupCloseDuration: theme.popup.closeDuration
        property font popupFont
        popupFont.family: "Microsoft YaHei UI"
        popupFont.pixelSize: 13
        property font popupTimeFont
        popupTimeFont.family: theme.popup.font.family
        popupTimeFont.pixelSize: 40
        popupTimeFont.weight: 300
        property font popupTitleFont
        popupTitleFont.family: popupFont.family
        popupTitleFont.pixelSize: 14
        popupTitleFont.weight: 600
    }

    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property Settings settings: Settings {
        theme: root.theme
    }
    readonly property string edge: bar.edge
    readonly property bool vertical: bar.vertical
    readonly property var calendarLocale: Qt.locale(settings.locale)
    readonly property string weekday: now.toLocaleDateString(calendarLocale, settings.weekdayFormat)

    property date now: new Date()
    readonly property string hours: Qt.formatDateTime(now, settings.use24h ? "HH" : "hh")
    readonly property string minutes: Qt.formatDateTime(now, "mm")

    function placePopup() {
        const start = mapToGlobal(0, 0)
        const gap = settings.popupGap
        let px = edge === "left" ? start.x + width + gap
            : edge === "right" ? start.x - popup.width - gap : start.x + (width - popup.width) / 2
        let py = edge === "top" ? start.y + height + gap
            : edge === "bottom" ? start.y - popup.height - gap : start.y + (height - popup.height) / 2
        const screen = root.Screen
        px = Math.max(screen.virtualX + 8, Math.min(px, screen.virtualX + screen.width - popup.width - 8))
        py = Math.max(screen.virtualY + 8, Math.min(py, screen.virtualY + screen.desktopAvailableHeight - popup.height - 8))
        popup.x = Math.round(px)
        popup.y = Math.round(py)
    }

    function togglePopup() {
        if (popup.visible) {
            popup.close()
            return
        }
        popup.now = new Date()
        root.selectDay(editor.text.trim() ? popup.selected : popup.now)
        placePopup()
        popup.open()
    }

    function selectDay(date) {
        popup.selected = date
        popup.inbox = false
        agenda.positionViewAtBeginning()
    }

    function stepMonth(offset: int) {
        const first = new Date(popup.selected.getFullYear(), popup.selected.getMonth() + offset, 1)
        const current = first.getFullYear() === popup.now.getFullYear() && first.getMonth() === popup.now.getMonth()
        root.selectDay(current ? popup.now : first)
    }

    implicitWidth: vertical ? stack.implicitWidth : line.implicitWidth
    implicitHeight: vertical ? stack.implicitHeight : line.implicitHeight
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: now.toLocaleDateString(calendarLocale, settings.longDateFormat) + " " + hours + ":" + minutes
    Accessible.onPressAction: togglePopup()
    Keys.onReturnPressed: togglePopup()
    Keys.onSpacePressed: togglePopup()

    Component.onDestruction: popup.hide()

    // Wakes at the start of each minute
    Timer {
        id: tick

        running: true
        interval: 60000 - (Date.now() % 60000) + 20
        onTriggered: {
            root.now = new Date()
            interval = 60000 - (Date.now() % 60000) + 20
            restart()
        }
    }

    Hotkey {
        keys: root.settings.hotkey
        onActivated: root.togglePopup()
    }

    Connections {
        target: root.Window.window
        function onVisibleChanged() {
            if (!root.Window.window?.visible)
                popup.hide()
        }
        function onXChanged() { if (popup.visible) root.placePopup() }
        function onYChanged() { if (popup.visible) root.placePopup() }
    }

    // Stacked, for a bar at the left or right edge
    Column {
        id: stack

        anchors.centerIn: parent
        visible: root.vertical
        spacing: 0

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.hours
            textFormat: Text.PlainText
            color: root.settings.hourColor
            font.pixelSize: root.settings.timeSize
            font.weight: root.settings.timeWeight
            font.features: { "tnum": 1 }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: -4
            text: root.minutes
            textFormat: Text.PlainText
            color: root.settings.minuteColor
            font.pixelSize: root.settings.timeSize
            font.weight: root.settings.timeWeight
            font.features: { "tnum": 1 }
        }

        Item {
            visible: root.settings.showDate
            width: 1
            height: 7
        }

        Rectangle {
            visible: root.settings.showDate
            anchors.horizontalCenter: parent.horizontalCenter
            width: 14
            height: 1
            color: root.settings.dividerColor
        }

        Item {
            visible: root.settings.showDate
            width: 1
            height: 5
        }

        Label {
            visible: root.settings.showDate
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.weekday
            textFormat: Text.PlainText
            color: root.settings.dateColor
            font.pixelSize: root.settings.dateSize
            font.weight: 600
            font.letterSpacing: 0.8
        }

        Label {
            visible: root.settings.showDate
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(root.now, root.settings.dayFormat)
            textFormat: Text.PlainText
            color: root.settings.dateColor
            font.pixelSize: root.settings.dateSize + 1
            font.weight: 600
        }
    }

    Rectangle {
        anchors.centerIn: parent
        visible: !root.vertical
        width: line.width + 20
        height: line.height + 8
        radius: height / 2
        color: root.theme.colors.accent
        opacity: clockHit.pressed ? 0.19 : popup.visible ? 0.13 : clockHit.containsMouse ? 0.085 : 0
        scale: opacity > 0 ? 1 : 0.93
        Behavior on opacity { NumberAnimation { duration: 125; easing.type: Easing.OutQuad } }
        Behavior on scale { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
    }
    // One line, for a bar at the top or bottom
    Row {
        id: line
        scale: clockHit.pressed ? 0.965 : 1
        Behavior on scale { NumberAnimation { duration: clockHit.pressed ? 65 : 150; easing.type: Easing.OutCubic } }

        anchors.centerIn: parent
        visible: !root.vertical
        spacing: 8

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.hours
            textFormat: Text.PlainText
            color: root.settings.hourColor
            font.pixelSize: root.settings.timeSize - 3
            font.weight: root.settings.timeWeight
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            leftPadding: -6
            text: root.minutes
            textFormat: Text.PlainText
            color: root.settings.minuteColor
            font.pixelSize: root.settings.timeSize - 3
            font.weight: root.settings.timeWeight
        }

        Label {
            visible: root.settings.showDate
            anchors.verticalCenter: parent.verticalCenter
            text: root.weekday + " " + Qt.formatDate(root.now, root.settings.dayFormat)
            textFormat: Text.PlainText
            color: root.settings.dateColor
            font.pixelSize: root.settings.dateSize + 1
            font.weight: 600
            font.letterSpacing: 0.6
        }
    }

    MouseArea {
        id: clockHit
        hoverEnabled: true
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    BackdropPopup {
        id: popup

        property real reveal: 0
        property date now: new Date()
        property date selected: new Date()
        property bool inbox: false
        readonly property string dateKey: Qt.formatDate(selected, "yyyy-MM-dd")
        readonly property string today: Qt.formatDate(now, "yyyy-MM-dd")
        readonly property var byDate: {
            const dates = {}
            TaskStore.tasks.forEach((task, i) => {
                const key = task.due || ""
                if (!dates[key]) dates[key] = []
                dates[key].push(i)
            })
            return dates
        }
        readonly property var undated: (byDate[""] || []).filter(i => TaskStore.tasks[i]?.done === false)
        readonly property var dayTasks: byDate[dateKey] || []
        readonly property color importantColor: root.settings.popupColor.hslLightness < 0.5 ? "#ffcc72" : "#cc7209"

        function addEntry() {
            const title = editor.text.trim()
            if (!title) return
            TaskStore.add({ title: title, due: dateKey, star: false, done: false })
            editor.clear()
            agenda.positionViewAtBeginning()
            editor.forceActiveFocus()
        }

        title: "日历"
        width: root.settings.popupWidth
        height: content.implicitHeight + 36
        anchor: root
        font: root.settings.popupFont
        theme: root.theme
        backdropItem: surface
        enter: NumberAnimation { target: popup; property: "reveal"; to: 1; duration: root.settings.popupOpenDuration; easing.type: Easing.OutCubic }
        exit: NumberAnimation { target: popup; property: "reveal"; to: 0; duration: root.settings.popupCloseDuration; easing.type: Easing.InCubic }
        onVisibleChanged: {
            if (!visible)
                reveal = 0
        }

        // The seconds run only while the calendar shows
        Timer {
            running: popup.visible
            repeat: true
            interval: 1000
            onTriggered: popup.now = new Date()
        }

        Rectangle {
            id: surface

            anchors.fill: parent
            radius: root.settings.popupRadius
            color: root.settings.popupColor
            border.width: 1
            border.color: root.settings.popupBorderColor
            opacity: popup.reveal
            transform: Translate {
                x: root.edge === "left" ? -12 * (1 - popup.reveal) : root.edge === "right" ? 12 * (1 - popup.reveal) : 0
                y: root.edge === "top" ? -12 * (1 - popup.reveal) : root.edge === "bottom" ? 12 * (1 - popup.reveal) : 0
            }

            ColumnLayout {
                id: content

                x: 18
                y: 18
                width: parent.width - 36
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            text: root.settings.use24h ? Qt.formatDateTime(popup.now, "HH:mm")
                                : Qt.formatDateTime(popup.now, "h:mm")
                            textFormat: Text.PlainText
                            color: root.settings.popupTextColor
                            font: root.settings.popupTimeFont

                            Text {
                                anchors.left: parent.right
                                anchors.leftMargin: 6
                                anchors.baseline: parent.baseline
                                text: Qt.formatDateTime(popup.now, "ss") + (root.settings.use24h ? "" : " " + Qt.formatDateTime(popup.now, "AP"))
                                textFormat: Text.PlainText
                                color: root.settings.popupAccentColor
                                font.family: root.settings.popupFont.family
                                font.pixelSize: 16
                                font.weight: 500
                                font.features: { "tnum": 1 }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: popup.now.toLocaleDateString(root.calendarLocale, root.settings.longDateFormat)
                            textFormat: Text.PlainText
                            color: root.settings.popupSecondaryTextColor
                            font: root.settings.popupFont
                            elide: Text.ElideRight
                        }
                    }

                    Loader {
                        Layout.preferredWidth: 120
                        Layout.fillHeight: true
                        active: popup.visible
                        sourceComponent: CalendarWeather { style: root.settings }
                    }
                }

                Item {
                    Layout.preferredHeight: 10
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: Qt.formatDate(popup.selected, "yyyy年M月")
                        textFormat: Text.PlainText
                        color: root.settings.popupTextColor
                        font: root.settings.popupTitleFont
                    }

                    ToolButton {
                        text: "今天"
                        font: root.settings.popupFont
                        onClicked: root.selectDay(popup.now)
                    }

                    Repeater {
                        model: [-1, 1]

                        delegate: Rectangle {
                            id: stepButton

                            required property int modelData

                            implicitWidth: 28
                            implicitHeight: 28
                            radius: 14
                            color: stepArea.containsMouse ? root.settings.popupHoverColor : "transparent"
                            Behavior on color { ColorAnimation { duration: 110 } }
                            scale: stepArea.pressed ? 0.9 : 1
                            Behavior on scale { NumberAnimation { duration: stepArea.pressed ? 60 : 150; easing.type: Easing.OutCubic } }
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData < 0 ? "上个月" : "下个月"
                            Accessible.onPressAction: root.stepMonth(modelData)

                            Text {
                                anchors.centerIn: parent
                                text: stepButton.modelData < 0 ? root.settings.icons.previous : root.settings.icons.next
                                textFormat: Text.PlainText
                                color: root.settings.popupSecondaryTextColor
                                font.family: root.settings.iconFont.family
                                font.weight: root.settings.iconFont.weight
                                font.variableAxes: root.settings.iconFont.variableAxes
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: stepArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.stepMonth(stepButton.modelData)
                            }
                        }
                    }
                }

                DayOfWeekRow {
                    Layout.fillWidth: true
                    locale: monthGrid.locale

                    delegate: Text {
                        required property string shortName

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: shortName.slice(-1)
                        textFormat: Text.PlainText
                        color: root.settings.popupTertiaryTextColor
                        font.family: root.settings.popupFont.family
                        font.pixelSize: 11
                        font.weight: 600
                    }
                }

                MonthGrid {
                    id: monthGrid

                    Layout.fillWidth: true
                    Layout.preferredHeight: 6 * 36
                    month: popup.selected.getMonth()
                    year: popup.selected.getFullYear()
                    locale: root.calendarLocale
                    spacing: 0

                    delegate: Item {
                        id: day

                        required property var model
                        readonly property bool inMonth: model.month === monthGrid.month
                        readonly property string key: Qt.formatDate(model.date, "yyyy-MM-dd")
                        readonly property bool selected: key === popup.dateKey
                        readonly property bool today: key === popup.today
                        readonly property var pending: (popup.byDate[key] || []).filter(i => TaskStore.tasks[i]?.done === false)
                        function choose() { root.selectDay(day.model.date) }
                        Accessible.role: Accessible.Button
                        Accessible.name: key + "，" + pending.length + " 项待办"
                        Accessible.onPressAction: choose()

                        implicitWidth: 34
                        implicitHeight: 34

                        Rectangle {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -3
                            width: 26
                            height: 26
                            radius: 13
                            scale: dayArea.pressed ? 0.91 : day.selected ? 1.06 : dayArea.containsMouse ? 1 : 0.91
                            Behavior on scale { NumberAnimation { duration: dayArea.pressed ? 65 : 155; easing.type: Easing.OutCubic } }
                            color: day.selected ? root.settings.popupAccentColor
                                : day.today ? root.theme.colors.selected
                                : dayArea.containsMouse ? root.settings.popupHoverColor : "transparent"
                            Behavior on color { ColorAnimation { duration: 105 } }
                        }

                        Text {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -3
                            text: day.model.day
                            textFormat: Text.PlainText
                            color: day.selected ? root.settings.popupOnAccentColor
                                : day.today ? root.settings.popupAccentColor
                                : day.inMonth ? root.settings.popupTextColor : root.settings.popupTertiaryTextColor
                            opacity: day.inMonth ? 1 : 0.45
                            font.family: root.settings.popupFont.family
                            font.pixelSize: 12
                            font.weight: day.today || day.selected ? 700 : 400
                        }

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 1
                            width: 4
                            height: 4
                            radius: 2
                            visible: day.pending.length > 0
                            color: day.key < popup.today ? root.theme.colors.critical
                                : day.pending.some(i => TaskStore.tasks[i]?.star) ? popup.importantColor
                                : root.settings.popupAccentColor
                        }

                        MouseArea {
                            id: dayArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: day.choose()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 6
                    implicitHeight: 1
                    color: root.settings.dividerColor
                }
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: popup.inbox ? "未排期" : (popup.dateKey === popup.today ? "今天" : Qt.formatDate(popup.selected, "M月d日")) + "的待办"
                        font: root.settings.popupTitleFont
                        color: root.settings.popupTextColor
                    }
                    ToolButton {
                        text: popup.inbox ? "返回 " + Qt.formatDate(popup.selected, "M月d日") : "未排期 " + popup.undated.length
                        enabled: popup.inbox || popup.undated.length > 0
                        opacity: enabled ? 1 : 0
                        font: root.settings.popupFont
                        onClicked: {
                            popup.inbox = !popup.inbox
                            agenda.positionViewAtBeginning()
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.min(144, Math.max(53, agenda.contentHeight + 10))
                    radius: 11
                    color: root.theme.colors.card
                    border.color: root.theme.colors.cardBorder
                    ListView {
                        id: agenda
                        anchors.fill: parent
                        anchors.margins: 5
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: popup.inbox ? popup.undated : popup.dayTasks
                        ScrollBar.vertical: ScrollBar {}
                        Text {
                            anchors.centerIn: parent
                            visible: agenda.count === 0
                            text: popup.inbox ? "所有待办都已排期" : "当天暂无待办"
                            font: root.settings.popupFont
                            color: root.settings.popupSecondaryTextColor
                        }
                        delegate: RowLayout {
                            id: taskRow
                            required property int modelData
                            readonly property var task: TaskStore.tasks[modelData] || {}
                            width: agenda.width - 6
                            height: Math.max(36, taskTitle.implicitHeight + 12)
                            spacing: 5
                            CheckBox {
                                id: doneBox
                                Layout.preferredWidth: 34
                                checked: !!taskRow.task.done
                                Accessible.name: taskTitle.text
                                onClicked: TaskStore.change(taskRow.modelData, {done: !taskRow.task.done})
                            }
                            Text {
                                id: taskTitle
                                Layout.fillWidth: true
                                text: taskRow.task.title || ""
                                textFormat: Text.PlainText
                                wrapMode: Text.Wrap
                                font.family: root.settings.popupFont.family
                                font.pixelSize: 13
                                font.strikeout: doneBox.checked
                                color: doneBox.checked ? root.settings.popupTertiaryTextColor : root.settings.popupTextColor
                            }
                            Text {
                                visible: !!taskRow.task.star
                                text: "★"
                                color: popup.importantColor
                            }
                            ToolButton {
                                visible: popup.inbox
                                text: "排到 " + Qt.formatDate(popup.selected, "M/d")
                                onClicked: {
                                    TaskStore.change(taskRow.modelData, {due: popup.dateKey})
                                    popup.inbox = false
                                }
                            }
                        }
                    }
                }
                RowLayout {
                    Layout.topMargin: 4
                    Layout.fillWidth: true
                    visible: !popup.inbox
                    TextField {
                        id: editor
                        Layout.fillWidth: true
                        Layout.preferredHeight: 35
                        leftPadding: 10
                        placeholderText: "添加 " + Qt.formatDate(popup.selected, "M月d日") + "的待办"
                        color: root.settings.popupTextColor
                        placeholderTextColor: root.settings.popupTertiaryTextColor
                        background: Rectangle {
                            radius: 9
                            color: root.theme.colors.control
                            border.color: editor.activeFocus ? root.settings.popupAccentColor : root.theme.colors.controlBorder
                        }
                        onAccepted: popup.addEntry()
                    }
                    Button {
                        text: "添加"
                        enabled: editor.text.trim().length > 0
                        onClicked: popup.addEntry()
                    }
                }
            }
        }
    }
}
