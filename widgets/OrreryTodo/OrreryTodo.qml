pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore as Core
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root
    required property BarBase bar
    readonly property Theme theme: bar.theme
    readonly property string edge: bar.edge
    implicitWidth: badge.implicitWidth + 10
    implicitHeight: 26

    Core.Settings {
        id: storage
        location: Qt.resolvedUrl("../../todo.ini")
        property string tasks: "[]"
    }

    property var tasks: JSON.parse(storage.tasks)
    readonly property int pending: tasks.filter(t => !t.done).length
    property bool expanded: false

    function save(items) {
        storage.tasks = JSON.stringify(items)
        storage.sync()
    }

    function addTask() {
        const title = input.text.trim()
        if (!title) return
        save([{title: title, done: false}].concat(tasks))
        input.clear()
        input.forceActiveFocus()
    }

    function toggleTask(i) {
        const items = tasks.slice()
        items[i] = {title: items[i].title, done: !items[i].done}
        save(items)
    }

    function togglePopup() {
        if (popup.visible) {
            popup.close()
            return
        }
        placePopup()
        popup.open()
    }

    Text {
        id: badge
        anchors.centerIn: parent
        text: root.pending ? "☑  " + root.pending : "☑"
        color: root.pending ? root.theme.colors.accent : root.theme.colors.textTertiary
        font.pixelSize: 16
        font.bold: true
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.togglePopup()
    }

    function placePopup() {
        const start = mapToGlobal(0, 0)
        const gap = theme.popup.gap
        let px = edge === "left" ? start.x + width + gap
            : edge === "right" ? start.x - popup.width - gap : start.x + (width - popup.width) / 2
        let py = edge === "top" ? start.y + height + gap
            : edge === "bottom" ? start.y - popup.height - gap : start.y + height - popup.height
        const screen = root.Screen
        px = Math.max(screen.virtualX + 8, Math.min(px, screen.virtualX + screen.width - popup.width - 8))
        py = Math.max(screen.virtualY + 8, Math.min(py, screen.virtualY + screen.desktopAvailableHeight - popup.height - 8))
        popup.x = Math.round(px)
        popup.y = Math.round(py)
    }



    BackdropPopup {
        id: popup
        title: "待办清单"
        width: 340
        height: 380
        anchor: root
        theme: root.theme
        backdropItem: surface
        onVisibleChanged: if (visible) Qt.callLater(() => input.forceActiveFocus())

        Rectangle {
            id: surface
            anchors.fill: parent
            radius: root.theme.popup.radius
            color: root.theme.popup.background
            border.color: root.theme.popup.border

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10
                RowLayout {
                    Text {
                        text: "待办清单"
                        color: root.theme.colors.text
                        font.pixelSize: 18
                        font.bold: true
                        Layout.fillWidth: true
                    }
                    Text {
                        text: root.pending + " 项未完成"
                        color: root.theme.colors.accent
                    }
                }
                RowLayout {
                    TextField {
                        id: input
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        color: root.theme.colors.text
                        placeholderText: "输入待办，回车添加"
                        placeholderTextColor: root.theme.colors.textTertiary
                        font.pixelSize: 14
                        leftPadding: 10
                        background: Rectangle {
                            radius: 8
                            color: "#16000000"
                            border.color: input.activeFocus ? root.theme.colors.accent : root.theme.popup.border
                        }
                        onAccepted: root.addTask()
                    }
                    Button {
                        text: "添加"
                        enabled: input.text.trim().length > 0
                        onClicked: root.addTask()
                    }
                }
                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: root.tasks.map((task, i) => i).filter(i => !root.tasks[i].done || root.expanded)
                        .sort((a,b) => Number(root.tasks[a].done) - Number(root.tasks[b].done))
                    ScrollBar.vertical: ScrollBar {}
                    Text {
                        anchors.centerIn: parent
                        visible: root.pending === 0 && !parent.count
                        text: root.tasks.length ? "全部完成" : "还没有待办"
                        color: root.theme.colors.textTertiary
                    }
                    delegate: RowLayout {
                        id: row
                        required property int modelData
                        readonly property var task: root.tasks[modelData]
                        width: ListView.view.width - 8
                        height: Math.max(38, caption.implicitHeight + 12)
                        CheckBox {
                            checked: row.task?.done ?? false
                            onClicked: root.toggleTask(row.modelData)
                        }
                        Text {
                            id: caption
                            Layout.fillWidth: true
                            text: row.task?.title ?? ""
                            textFormat: Text.PlainText
                            wrapMode: Text.Wrap
                            font.pixelSize: 14
                            font.strikeout: row.task?.done ?? false
                            color: font.strikeout ? root.theme.colors.textTertiary : root.theme.colors.text
                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.toggleTask(row.modelData)
                            }
                        }
                        ToolButton {
                            visible: row.task?.done ?? false
                            text: "×"
                            Accessible.name: "删除已完成任务"
                            onClicked: root.save(root.tasks.filter((task,i) => i !== row.modelData))
                        }
                    }
                }
                Text {
                    visible: root.tasks.length > root.pending
                    text: (root.expanded ? "▾  " : "▸  ") + "已完成  " + (root.tasks.length - root.pending)
                    color: root.theme.colors.accent
                    font.pixelSize: 13
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.expanded = !root.expanded
                    }
                }
            }
        }
    }
}