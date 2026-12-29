pragma Singleton
import QtQuick
import QtCore as Core

QtObject {
    readonly property Core.Settings storage: Core.Settings {
        location: Qt.resolvedUrl("../../todo.ini")
    }
    property var tasks: JSON.parse(storage.value("tasks", "[]"))

    function save(items) {
        storage.setValue("tasks", JSON.stringify(items))
        storage.sync()
        tasks = items
    }

    function change(index, patch) {
        if (!tasks[index]) return
        const items = tasks.slice()
        items[index] = Object.assign({}, items[index], patch)
        save(items)
    }

    function add(task) {
        save([task].concat(tasks))
    }
}
