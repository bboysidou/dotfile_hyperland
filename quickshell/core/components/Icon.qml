import QtQuick
import QtQuick.Effects
import qs.core.config

Item {
    id: root

    property string text: ""
    property color color: Colours.text
    property alias font: label.font
    property alias horizontalAlignment: label.horizontalAlignment

    readonly property string svgName: IconSvg.byGlyph[root.text] ?? ""

    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    StyledText {
        id: label

        anchors.fill: parent

        text: root.text
        color: root.svgName ? "transparent" : root.color
        font.family: Appearance.font.family.icons
        font.weight: Appearance.font.weightIcon
        horizontalAlignment: Text.AlignHCenter
    }

    Image {
        id: image

        anchors.centerIn: parent

        width: label.font.pixelSize
        height: width
        sourceSize: Qt.size(width * 2, height * 2)
        source: root.svgName ? Qt.resolvedUrl("../../media/icons-hugeicons/" + root.svgName + ".svg") : ""
        visible: false
    }

    MultiEffect {
        anchors.fill: image

        source: image
        visible: root.svgName !== ""
        colorization: 1
        colorizationColor: root.color

        Behavior on colorizationColor {
            CAnim {}
        }
    }
}
