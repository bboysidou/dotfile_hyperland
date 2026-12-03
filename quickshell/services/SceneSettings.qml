pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core.config
import qs.core.helpers

Singleton {
    id: root

    readonly property var config: Appearance.wallpaper
    readonly property string statePath: `${Paths.state}/${Appearance.state.dir}/${root.config.sceneStateFile}`

    property var values: root.config.sceneDefaults

    readonly property real speed: root.values.speed
    readonly property real trail: root.values.trail
    readonly property real size: root.values.size
    readonly property real density: root.values.density
    readonly property real change: root.values.change
    readonly property string colour: root.values.colour
    readonly property string glyphs: root.values.glyphs
    readonly property var glyphRange: root.config.sceneGlyphSets[root.glyphs] ?? root.config.sceneGlyphSets.japanese
    readonly property int glyphLow: root.glyphRange[0]
    readonly property int glyphCount: root.glyphRange[1]

    function set(key: string, value): void {
        root.values = Object.assign({}, root.values, {
            [key]: value
        });
        debounce.restart();
    }

    function reset(): void {
        root.values = root.config.sceneDefaults;
        debounce.restart();
    }

    function adopt(payload: string): void {
        try {
            root.values = Object.assign({}, root.config.sceneDefaults, JSON.parse(payload));
        } catch (parseError) {
            root.values = root.config.sceneDefaults;
        }
    }

    Timer {
        id: debounce

        interval: root.config.sceneSaveDebounce

        onTriggered: store.setText(JSON.stringify(root.values))
    }

    FileView {
        id: store

        path: root.statePath
        atomicWrites: true
        printErrors: false

        onLoaded: root.adopt(text())
    }
}
