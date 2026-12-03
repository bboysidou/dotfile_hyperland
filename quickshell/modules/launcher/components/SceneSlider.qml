import QtQuick
import QtQuick.Layouts
import qs.core.components
import qs.core.config
import qs.core.helpers
import qs.services

RowLayout {
    id: root

    required property string key
    required property string label

    readonly property var range: Appearance.wallpaper.sceneRanges[root.key]
    readonly property real current: SceneSettings.values[root.key]

    spacing: Appearance.launcher.sceneRowSpacing

    StyledText {
        Layout.preferredWidth: Appearance.launcher.sceneLabelWidth

        text: root.label
        color: Colours.textMuted
    }

    Slider {
        Layout.fillWidth: true

        value: (root.current - root.range[0]) / (root.range[1] - root.range[0])

        onMoved: value => SceneSettings.set(root.key, Math.round((root.range[0] + value * (root.range[1] - root.range[0])) * Appearance.launcher.sceneRoundTo) / Appearance.launcher.sceneRoundTo)
    }

    StyledText {
        Layout.preferredWidth: Appearance.launcher.sceneValueWidth

        horizontalAlignment: Text.AlignRight
        text: root.current.toFixed(root.range[2])
    }
}
