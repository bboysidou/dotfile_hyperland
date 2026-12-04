import QtQuick
import qs.core.config
import qs.services

ShaderEffect {
    id: root

    property bool running: true
    property color base: Colours.surface
    readonly property var ramps: ({
            theme: [Colours.raw.red, Colours.raw.orange, Colours.raw.yellow, Colours.raw.green, Colours.raw.blue, Colours.raw.magenta],
            green: Array(6).fill(Colours.raw.green),
            teal: Array(6).fill(Appearance.wallpaper.sceneTeal),
            blue: Array(6).fill(Colours.raw.blue),
            red: Array(6).fill(Colours.raw.red),
            white: Array(6).fill(Colours.textBright)
        })
    readonly property var ramp: root.ramps[SceneSettings.colour] ?? root.ramps.theme
    property color c0: root.ramp[0]
    property color c1: root.ramp[1]
    property color c2: root.ramp[2]
    property color c3: root.ramp[3]
    property color c4: root.ramp[4]
    property color c5: root.ramp[5]
    property real cell: SceneSettings.size
    property real speedScale: SceneSettings.speed
    property real trailScale: SceneSettings.trail
    property real density: SceneSettings.density
    property real changeRate: SceneSettings.change
    property real glyphLow: SceneSettings.glyphLow
    property real glyphCount: SceneSettings.glyphCount
    property real time: 0
    property size resolution: Qt.size(root.width, root.height)
    property Item glyphs: atlas

    fragmentShader: Qt.resolvedUrl("../shaders/matrix_rain.frag.qsb")

    Image {
        id: atlas

        source: Qt.resolvedUrl("../shaders/glyph_atlas.png")
        mipmap: false
        visible: false
    }

    FrameAnimation {
        running: root.running && root.visible

        onTriggered: root.time += frameTime
    }
}
