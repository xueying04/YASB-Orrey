// The top bar sits flush with the screen. Other edges keep the floating design.
// Three slots that keep their names on any edge, so the bar can move between edges without changing config.yaml's
// widget lists: start (top or left), middle and end (bottom or right).
import QtQuick
import QtQuick.Shapes
import Yasb.Bar
import "../widgets/OrreryHub"
import "../widgets/OrreryHub/Tones.js" as Tones

BarBase {
    id: bar
    signal mixerRequested()
    property bool mixerOpen: false

    readonly property bool flushTop: edge === "top"
    readonly property var hues: Tones.palette(theme.colors.accent, theme.colors.background)
    function wash(tone, strength) {
        const base = theme.bar.background
        return Qt.alpha(Qt.tint(Qt.alpha(base,1),Qt.alpha(tone,strength)),base.a)
    }
    color: flushTop ? "transparent" : theme.bar.background
    border.width: edge === "top" ? 0 : 1
    border.color: theme.bar.border
    radius: Math.min(OrreryStore.radius, Math.min(width, height) / 2)
    // The top meets the screen tangentially. The sides line up with GlazeWM's gutters.
    function contour(w, h) {
        const s = Math.min(10,h/4)
        const r = Math.min(bar.radius,h/2)
        return ["M 0 0", "L", w, 0,
            "C", w-s*0.75, 0, w-s, s*0.5, w-s, s*1.4,
            "L", w-s, h-r,
            "C", w-s, h-r*0.28, w-s-r*0.28, h, w-s-r, h,
            "L", s+r, h,
            "C", s+r*0.28, h, s, h-r*0.28, s, h-r,
            "L", s, s*1.4,
            "C", s, s*0.5, s*0.75, 0, 0, 0, "Z"].join(" ")
    }
    backdropShapes: flushTop ? [] : [{ x: 0, y: 0, width: width, height: height, radius: radius }]
    backdropPath: flushTop ? contour(width, height) : ""
    Shape {
        parent: bar.background
        anchors.fill: parent
        visible: bar.flushTop
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: bar.width; y2: bar.height
                GradientStop { position: 0; color: bar.wash(bar.hues.iris,0.13) }
                GradientStop { position: 0.34; color: bar.wash(bar.theme.colors.accent,0.055) }
                GradientStop { position: 0.57; color: bar.wash(bar.hues.rose,0.072) }
                GradientStop { position: 0.84; color: bar.wash(bar.hues.lake,0.085) }
                GradientStop { position: 1; color: bar.wash(bar.hues.mint,0.115) }
            }
            PathSvg { path: bar.backdropPath }
        }
    }
    padding: vertical ? 14 : (flushTop ? 24 : 16)
    spacing: 14
    // Only the running task button on this bar can offer a window to GlazeWM.
    property var workspaceDrag: null

    WidgetSlot {
        name: "start"
        spacing: bar.vertical ? bar.spacing : 9
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.right: bar.vertical ? parent.right : undefined
        anchors.bottom: bar.vertical ? undefined : parent.bottom
    }

    WidgetSlot {
        name: "middle"
        anchors.centerIn: parent
        width: bar.vertical ? parent.width : implicitWidth
        height: bar.vertical ? implicitHeight : parent.height
    }

    WidgetSlot {
        name: "end"
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.left: bar.vertical ? parent.left : undefined
        anchors.top: bar.vertical ? undefined : parent.top
    }

    // The seam: on the side away from the screen edge, inset from the corners
    Rectangle {
        parent: bar.background
        readonly property real inset: bar.flushTop ? bar.radius + 13 : bar.radius + 6

        visible: OrreryStore.seam
        x: bar.vertical ? (bar.edge === "left" ? parent.width - width - 1 : 1) : inset
        y: bar.vertical ? inset : (bar.edge === "bottom" ? 1 : parent.height - height)
        width: bar.vertical ? 1 : parent.width - inset * 2
        height: bar.vertical ? parent.height - inset * 2 : 1
        opacity: bar.flushTop ? 0.32 : (bar.theme.colors.background.hslLightness < 0.5 ? 0.55 : 0.45)

        gradient: Gradient {
            orientation: bar.vertical ? Gradient.Vertical : Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.5; color: bar.theme.colors.accent }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
