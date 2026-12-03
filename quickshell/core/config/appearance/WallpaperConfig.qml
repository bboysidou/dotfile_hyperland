import QtQuick

QtObject {
    readonly property string dir: "Pictures/wallpaper"
    readonly property string stateFile: "wallpaper"
    readonly property string fitStateFile: "wallpaper-fit.json"
    readonly property string layoutStateFile: "wallpaper-screens.json"
    readonly property int fitSaveDebounce: 400
    readonly property int mapSettle: 1000
    readonly property var extensions: ["jpg", "jpeg", "png", "gif"]
    readonly property var animatedExtensions: ["gif"]
    readonly property string sceneExtension: "scene"
    readonly property string videoExtension: "mp4"
    readonly property string stillExtension: "png"
    readonly property int stillWidth: 1920
    readonly property int stillSeek: 1
    readonly property string sceneStateFile: "wallpaper-scene.json"
    readonly property int sceneSaveDebounce: 400
    readonly property color sceneTeal: "#14B8A6"
    readonly property var sceneRanges: ({
            speed: [0.25, 3, 2],
            trail: [0.3, 2.5, 2],
            size: [14, 48, 0],
            density: [0.1, 1, 2],
            change: [0.1, 3, 2]
        })
    readonly property var sceneColourModes: ["theme", "green", "teal", "blue", "red", "white"]
    readonly property var sceneGlyphSets: ({
            japanese: [0, 256],
            kana: [0, 92],
            kanji: [92, 164],
            binary: [256, 2],
            digits: [256, 10],
            latin: [266, 52],
            hangul: [318, 40],
            cyrillic: [358, 28],
            greek: [386, 48],
            runes: [434, 24],
            arabic: [458, 28],
            numbers: [486, 36],
            math: [496, 26]
        })
    readonly property var sceneDefaults: ({
            speed: 1,
            trail: 1,
            size: 24,
            density: 1,
            change: 0.8,
            colour: "theme",
            glyphs: "japanese"
        })
}
