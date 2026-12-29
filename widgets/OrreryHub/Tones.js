.pragma library

// Keep each control recognisable while taking a little colour from the wallpaper.
function palette(accent, background) {
    const dark = background.hslLightness < 0.5
    function shade(day, night) {
        return Qt.tint(dark ? night : day, Qt.alpha(accent, 0.12))
    }
    return {
        lake: shade("#1768aa", "#86caff"),
        iris: shade("#7950b3", "#c7afff"),
        mint: shade("#087e69", "#72dfbe"),
        rose: shade("#bf4669", "#ffa3b9"),
        honey: shade("#e48a21", "#ffc46e"),
        ochre: shade("#945219", "#ffd48b"),
        deep: dark
    }
}
