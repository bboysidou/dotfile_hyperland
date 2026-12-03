import QtQuick
import QtQuick.Layouts
import qs.core.config
import qs.services

ColumnLayout {
    spacing: Appearance.launcher.spacing

    SceneSlider {
        Layout.fillWidth: true

        key: "speed"
        label: Appearance.launcher.sceneSpeedLabel
    }

    SceneSlider {
        Layout.fillWidth: true

        key: "trail"
        label: Appearance.launcher.sceneTrailLabel
    }

    SceneSlider {
        Layout.fillWidth: true

        key: "size"
        label: Appearance.launcher.sceneSizeLabel
    }

    SceneSlider {
        Layout.fillWidth: true

        key: "density"
        label: Appearance.launcher.sceneDensityLabel
    }

    SceneSlider {
        Layout.fillWidth: true

        key: "change"
        label: Appearance.launcher.sceneChangeLabel
    }

    SceneChoice {
        Layout.fillWidth: true

        key: "colour"
        label: Appearance.launcher.sceneColourLabel
        choices: Appearance.wallpaper.sceneColourModes
    }

    SceneChoice {
        Layout.fillWidth: true

        key: "glyphs"
        label: Appearance.launcher.sceneGlyphsLabel
        choices: Object.keys(Appearance.wallpaper.sceneGlyphSets)
    }

    FitChip {
        Layout.alignment: Qt.AlignRight

        label: Appearance.launcher.sceneResetLabel

        onTriggered: SceneSettings.reset()
    }
}
