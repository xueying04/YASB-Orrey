pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Yasb
import Yasb.Bar
import Yasb.Common
import Yasb.Themes

Item {
    id: root
    required property BarBase bar
    readonly property Theme theme: bar.theme
    visible: !bar.vertical
    implicitWidth: visible ? 79 + captionWidth : 0
    implicitHeight: 36
    readonly property bool hasTrack: media.available
    readonly property bool playing: hasTrack && media.playing
    readonly property string title: hasTrack ? (media.title || media.appName || "正在播放") : "QQ 音乐"
    readonly property string artist: hasTrack && media.artist !== title ? media.artist : ""
    readonly property real progress: hasTrack && media.duration > 0
        ? Math.max(0, Math.min(1, media.position / media.duration)) : 0
    readonly property int captionWidth: Math.ceil(Math.min(128, Math.max(track.implicitWidth, byline.implicitWidth)))
    readonly property bool night: theme.colors.background.hslLightness < 0.5
    readonly property bool tinted: hasTrack && paletteSampler.tone.a > 0
    property color accent: tinted ? paletteSampler.tone : theme.colors.accent
    Behavior on accent { ColorAnimation { duration: 420; easing.type: Easing.InOutQuad } }

    // Sample the thumbnail only when the source changes, independently of audio frames.
    Canvas {
        id: paletteSampler
        width: 24
        height: 24
        opacity: 0
        property url artworkUrl: cover.source
        property url previous
        property color swatch: "transparent"
        readonly property color tone: {
            if (!swatch.a) return "transparent"
            const hue = swatch.hslHue
            const sat = Math.max(0.49, Math.min(0.81, swatch.hslSaturation))
            // Yellow and green need lower lightness on a pale surface.
            const base = Qt.hsla(hue, sat, 0.5, 1)
            const brightness = base.r * 0.213 + base.g * 0.715 + base.b * 0.072
            const light = root.night ? 0.78 - brightness * 0.16 : 0.51 - brightness * 0.25
            return Qt.hsla(hue, sat, light, 1)
        }
        onArtworkUrlChanged: {
            if (previous.toString()) unloadImage(previous)
            previous = artworkUrl
            if (!artworkUrl.toString()) { swatch = "transparent"; return }
            loadImage(artworkUrl)
            if (isImageLoaded(artworkUrl)) requestPaint()
        }
        onImageLoaded: requestPaint()
        onPaint: {
            if (!artworkUrl.toString() || !isImageLoaded(artworkUrl)) {
                if (isImageError(artworkUrl)) swatch = "transparent"
                return
            }
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, 24, 24)
            ctx.drawImage(artworkUrl, 0, 0, 24, 24)
            const pixels = ctx.getImageData(0, 0, 24, 24).data
            // Group nearby hues so complementary colours don't average to grey.
            const bins = []
            for (let k=0; k<18; ++k) bins.push({weight:0, r:0, g:0, b:0})
            for (let i=0; i<pixels.length; i+=4) {
                if (pixels[i+3] < 160) continue
                const r = pixels[i]/255, g = pixels[i+1]/255, b = pixels[i+2]/255
                const range = Math.max(r,g,b) - Math.min(r,g,b)
                if (range < 0.09) continue
                const hue = Qt.rgba(r,g,b,1).hslHue * bins.length
                for (let j=0; j<2; ++j) {
                    const n = Math.floor(hue)+j
                    const weight = (1-Math.abs(hue-n)) * (0.2 + range)
                    const bin = bins[n % bins.length]
                    bin.weight += weight
                    bin.r += r*weight
                    bin.g += g*weight
                    bin.b += b*weight
                }
            }
            const best = bins.reduce((a,b) => a.weight > b.weight ? a : b)
            const w = best.weight
            swatch = w > 6 ? Qt.rgba(best.r/w, best.g/w, best.b/w, 1) : "transparent"
        }
    }
    Accessible.role: Accessible.Button
    Accessible.name: hasTrack ? [title, artist].filter(Boolean).join(" · ") : "打开 QQ 音乐"
    Accessible.onPressAction: qqMusic.start()
    NowPlaying { id: media }
    AudioOutput { id: output }
    Process { id: qqMusic; command: "D:/QQMusic/QQMusic.exe" }
    AudioLevels {
        id: sound
        source: "auto"
        bands: 8
        stereo: false
        monoChannel: "average"
        reverse: false
        sensitivity: 54
        smoothness: 76
        autoGain: true
        freqMin: 50
        freqMax: 12000
        framerate: 24
        idleAfter: 1200
        running: root.visible && root.playing
    }

    Rectangle {
        id: face
        anchors.centerIn: parent
        width: root.width
        height: Math.min(36, root.height)
        radius: 11
        color: play.pressed ? root.theme.colors.selected :
            play.containsMouse ? root.theme.colors.controlHover : root.theme.colors.card
        border.color: play.containsMouse ? Qt.alpha(root.accent, 0.36)
            : root.tinted ? Qt.alpha(root.accent, 0.21) : root.theme.colors.cardBorder
        scale: play.pressed ? 0.975 : 1
        Behavior on color { ColorAnimation { duration: 130 } }
        Behavior on border.color { ColorAnimation { duration: 130 } }
        Behavior on scale { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: face.radius - 1
            opacity: root.tinted ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 320 } }
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.alpha(root.accent, root.night ? 0.24 : 0.20) }
                GradientStop { position: 0.62; color: Qt.alpha(root.accent, 0.045) }
                GradientStop { position: 1; color: Qt.alpha(root.accent, 0.11) }
            }
        }

        Item {
            id: artwork
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 5
            width: 28
            height: 28

            // A small record takes the place of missing album art.
            Rectangle {
                anchors.centerIn: parent
                width: 22
                height: 22
                radius: 11
                rotation: -38
                visible: cover.status !== Image.Ready
                gradient: Gradient {
                    GradientStop { position: 0; color: "#161a2b" }
                    GradientStop { position: 0.35; color: "#555d76" }
                    GradientStop { position: 0.63; color: "#1c2237" }
                    GradientStop { position: 1; color: "#101223" }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 16
                    height: 16
                    radius: 8
                    color: "transparent"
                    border.color: "#30ffffff"
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 9
                    height: 9
                    radius: 5
                    color: Qt.lighter(root.accent, 1.4)
                    Rectangle {
                        anchors.centerIn: parent
                        width: 3
                        height: 3
                        radius: 1.5
                        color: "white"
                    }
                }
            }

            Image {
                id: cover
                anchors.centerIn: parent
                width: 22
                height: 22
                visible: false
                source: root.hasTrack ? media.thumbnail : ""
                onStatusChanged: if (status === Image.Error) paletteSampler.swatch = "transparent"
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Rectangle {
                id: coverMask
                anchors.fill: cover
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: cover
                visible: cover.status === Image.Ready
                source: cover
                maskEnabled: true
                maskSource: coverMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
            Canvas {
                anchors.fill: parent
                property real fraction: root.progress
                property color tint: root.accent
                onTintChanged: requestPaint()
                onFractionChanged: requestPaint()
                onPaint: {
                    const g = getContext("2d")
                    g.reset()
                    g.lineWidth = 1.6
                    g.lineCap = "round"
                    g.strokeStyle = Qt.alpha(tint, 0.16)
                    g.beginPath()
                    g.arc(14, 14, 13, 0, 2 * Math.PI)
                    g.stroke()
                    if (fraction > 0) {
                        g.strokeStyle = tint
                        g.beginPath()
                        g.arc(14, 14, 13, -Math.PI / 2, Math.PI * (2 * fraction - 0.5))
                        g.stroke()
                    }
                }
            }
        }

        Column {
            anchors.left: artwork.right
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: root.captionWidth
            Text {
                id: track
                width: parent.width
                text: root.title
                textFormat: Text.PlainText
                maximumLineCount: 1
                elide: Text.ElideRight
                color: root.theme.colors.text
                font.family: "Microsoft YaHei UI"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Text {
                id: byline
                visible: text.length > 0
                width: parent.width
                text: root.artist
                textFormat: Text.PlainText
                maximumLineCount: 1
                elide: Text.ElideRight
                color: root.theme.colors.textSecondary
                font.family: "Microsoft YaHei UI"
                font.pixelSize: 10
            }
        }

        Row {
            readonly property bool paused: root.hasTrack && !root.playing
            id: wave
            anchors.right: parent.right
            anchors.rightMargin: paused ? 14 : 9
            anchors.verticalCenter: parent.verticalCenter
            spacing: paused ? 3 : 2
            Repeater {
                model: wave.paused ? 2 : 5
                delegate: Rectangle {
                    required property int index
                    readonly property real level: Math.min(1, Math.max(0, sound.levels[index + 1] || 0))
                    anchors.verticalCenter: parent.verticalCenter
                    width: wave.paused ? 3 : 2.5
                    radius: width / 2
                    color: root.accent
                    opacity: root.playing ? 1 : 0.64
                    height: root.playing ? 3 + 14 * level : wave.paused ? 11 : [4, 9, 13, 8, 4][index]
                    Behavior on height { NumberAnimation { duration: 80; easing.type: Easing.OutQuad } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }
            }
        }
    }

    MouseArea {
        id: play
        anchors.fill: face
        onWheel: wheel => output.setVolume(Math.max(0, Math.min(100, output.volume + Math.sign(wheel.angleDelta.y)*2)))
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton) {
                if (media.canNext) media.next()
            } else qqMusic.start()
        }
    }
}
