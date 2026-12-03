import QtQuick
import QtMultimedia

Item {
    id: root

    required property string source

    MediaPlayer {
        id: player

        source: root.source ? `file://${root.source}` : ""
        loops: MediaPlayer.Infinite
        videoOutput: output

        onSourceChanged: play()
    }

    VideoOutput {
        id: output

        anchors.fill: parent

        fillMode: VideoOutput.PreserveAspectCrop
    }
}
