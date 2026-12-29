// Orrery: nine colour schemes, each with a dark and a light palette, picked in Orrery's settings window (the gear in
// the dashboard, or a right-click on the orrery). The palettes are in widgets\OrreryHub\OrreryStore.qml. Every widget
// of the Orrery config takes its colours from here, and its rings follow the accent.
import QtQuick
import Yasb.Themes
import "../widgets/OrreryHub"

Theme {
    id: orrery

    // Dark or light: Windows' mode, unless the settings keep one
    readonly property bool night: OrreryStore.mode === "dark" ? true : OrreryStore.mode === "light" ? false : dark
    readonly property var manual: OrreryStore.palette(OrreryStore.scheme, night)
    readonly property var palette: OrreryStore.usingWallpaper
        ? OrreryStore.wallpaperPalette(OrreryStore.wallpaperSeed, night, manual) : manual
    property color surfaceTint: palette.bg
    property color highlight: !OrreryStore.usingWallpaper && OrreryStore.systemAccent ? system.accent : palette.accent
    Behavior on surfaceTint { enabled: OrreryStore.usingWallpaper; ColorAnimation { duration: 450; easing.type: Easing.InOutQuad } }
    Behavior on highlight { enabled: OrreryStore.usingWallpaper; ColorAnimation { duration: 450; easing.type: Easing.InOutQuad } }
    readonly property color ink: palette.text

    colors {
        text: orrery.ink
        textSecondary: Qt.alpha(orrery.ink, orrery.night ? 0.74 : 0.68)
        textTertiary: Qt.alpha(orrery.ink, orrery.night ? 0.5 : 0.48)
        textDisabled: Qt.alpha(orrery.ink, 0.32)
        textOnAccent: orrery.palette.bg
        background: orrery.surfaceTint
        backgroundSecondary: orrery.night ? Qt.alpha("#000000", 0.18) : Qt.alpha(orrery.ink, 0.04)
        card: Qt.alpha("#ffffff", orrery.night ? 0.067 : 0.76)
        cardBorder: orrery.night ? Qt.alpha(orrery.ink, 0.05) : Qt.alpha(orrery.ink, 0.08)
        border: orrery.palette.border
        divider: Qt.alpha(orrery.ink, orrery.night ? 0.08 : 0.07)
        hover: Qt.alpha(orrery.ink, orrery.night ? 0.07 : 0.06)
        pressed: Qt.alpha(orrery.ink, orrery.night ? 0.04 : 0.03)
        selected: Qt.alpha(colors.accent, orrery.night ? 0.18 : 0.11)
        control: Qt.alpha("#ffffff", orrery.night ? 0.075 : 0.78)
        controlHover: orrery.night ? Qt.alpha(orrery.ink, 0.09) : Qt.alpha("#FFFFFF", 0.9)
        controlPressed: orrery.night ? Qt.alpha(orrery.ink, 0.04) : Qt.alpha("#FFFFFF", 0.5)
        controlBorder: Qt.alpha(orrery.ink, orrery.night ? 0.08 : 0.1)
        accent: orrery.highlight
        success: orrery.palette.success
        warning: orrery.palette.warning
        critical: orrery.palette.critical
    }

    bar {
        // See through it, so the blur of backdrop: true shows
        background: Qt.alpha(orrery.surfaceTint, OrreryStore.barOpacity)
        border: orrery.palette.barBorder
        font.family: "Segoe UI Variable Text"
        font.pixelSize: 13
    }

    popup {
        background: Qt.alpha(orrery.surfaceTint, 0.955)
        border: Qt.alpha(orrery.ink, 0.105)
        radius: 20
        gap: 10
        openDuration: 220
        closeDuration: 150
        font.family: "Segoe UI Variable Text"
    }

    menu {
        background: orrery.palette.menu
        radius: 10
        font.family: "Segoe UI Variable Text"
        font.pixelSize: 13
    }
}
