pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root
    required property BarBase bar
    readonly property Theme theme: bar.theme
    visible: media.available && !bar.vertical
    implicitWidth: visible ? strip.implicitWidth : 0
    implicitHeight: 28

    NowPlaying { id: media }

    AudioLevels {
        id: audio
        source: "auto"
        bands: 12
        stereo: false
        monoChannel: "average"
        reverse: false
        sensitivity: 54
        smoothness: 76
        autoGain: true
        freqMin: 50
        freqMax: 12000
        framerate: 30
        idleAfter: 1200
        running: root.visible && media.playing
    }

    Row {
        id: strip
        anchors.centerIn: parent
        spacing: 8
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Repeater {
                model: 12
                delegate: Rectangle {
                    required property int index
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    radius: 1.5
                    height: 3 + 19 * (media.playing ? Math.min(1, audio.levels[index] || 0) : 0)
                    color: media.playing ? root.theme.colors.accent : root.theme.colors.textTertiary
                    Behavior on height { NumberAnimation { duration: 65 } }
                }
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: media.title || media.appName
            textFormat: Text.PlainText
            width: Math.min(124, implicitWidth)
            elide: Text.ElideRight
            font.pixelSize: 13
            color: root.theme.colors.text
        }
        Repeater {
            model: ["previous", "play", "next"]
            delegate: Item {
                required property string modelData
                width: 18
                height: 28
                enabled: modelData === "previous" ? media.canPrevious :
                    modelData === "next" ? media.canNext : media.canPlayPause
                opacity: enabled ? 1 : 0.4
                Text {
                    anchors.centerIn: parent
                    font.family: "Segoe MDL2 Assets"
                    font.pixelSize: 14
                    text: parent.modelData === "previous" ? "\ue892" : parent.modelData === "next" ? "\ue893" :
                        media.playing ? "\ue769" : "\ue768"
                    color: hit.containsMouse || parent.modelData === "play" ? root.theme.colors.accent : root.theme.colors.text
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (parent.modelData === "previous") media.previous()
                        else if (parent.modelData === "next") media.next()
                        else media.playPause()
                    }
                }
            }
        }
    }
}
