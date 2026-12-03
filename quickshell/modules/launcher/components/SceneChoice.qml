pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.core.components
import qs.core.config
import qs.services

RowLayout {
    id: root

    required property string key
    required property string label
    required property var choices

    spacing: Appearance.launcher.sceneRowSpacing

    StyledText {
        Layout.preferredWidth: Appearance.launcher.sceneLabelWidth
        Layout.alignment: Qt.AlignTop

        text: root.label
        color: Colours.textMuted
    }

    Flow {
        Layout.fillWidth: true

        spacing: Appearance.launcher.fitSpacing

        Repeater {
            model: root.choices

            FitChip {
                required property string modelData

                label: modelData
                active: SceneSettings.values[root.key] === modelData

                onTriggered: SceneSettings.set(root.key, modelData)
            }
        }
    }
}
