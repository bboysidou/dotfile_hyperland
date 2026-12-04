import QtQuick
import QtQuick.Layouts
import qs.core.components
import qs.core.config
import qs.core.helpers
import qs.services

DetailCard {
    id: root

    readonly property var speed: Appearance.speedTest
    readonly property string spread: `${root.speed.labelLatency} ${SpeedTest.latency.toFixed(1)} ${root.speed.unitMs}  ·  ${root.speed.labelJitter} ${SpeedTest.jitter.toFixed(1)} ${root.speed.unitMs}  ·  ${root.speed.labelBloat} ${SpeedTest.bloat.toFixed(1)} ${root.speed.unitMs}`
    readonly property string earlier: SpeedTest.previous === null ? "" : `${root.speed.labelPrevious} ${Fmt.bitrate(SpeedTest.previous.down, 0).value} / ${Fmt.bitrate(SpeedTest.previous.up, 0).value}  ·  ${Qt.formatDateTime(new Date(SpeedTest.previous.at), root.speed.timeFormat)}`

    glyph: Icons.check
    title: root.speed.labelDone

    trailing: StyledText {
        text: Qt.formatDateTime(new Date(SpeedTest.finishedAt), root.speed.timeFormat)
        color: Colours.textMuted
        font.pixelSize: root.speed.resultLabelSize
    }

    RowLayout {
        Layout.fillWidth: true

        SpeedReading {
            Layout.fillWidth: true
            Layout.preferredWidth: 1

            glyph: Icons.download
            label: root.speed.labelDownload
            mbps: SpeedTest.download
            accent: Colours.audioStream
        }

        SpeedReading {
            Layout.fillWidth: true
            Layout.preferredWidth: 1

            glyph: Icons.upload
            label: root.speed.labelUpload
            mbps: SpeedTest.upload
            accent: Colours.audioInput
        }
    }

    StyledText {
        Layout.fillWidth: true

        text: root.spread
        color: Colours.textMuted
        font.pixelSize: root.speed.resultLabelSize
    }

    StyledText {
        Layout.fillWidth: true

        visible: root.earlier !== ""
        text: root.earlier
        color: Colours.textMuted
        font.pixelSize: root.speed.resultLabelSize
    }
}
