import QtQuick
import QtMultimedia

Item {
    id: root
    property url video
    property bool paused: false
    property real speed: 1
    readonly property alias player: media
    readonly property bool failed: media.error !== MediaPlayer.NoError ||
        (media.mediaStatus === MediaPlayer.LoadedMedia && !media.hasVideo)

    function updatePlayback() {
        if (!visible || paused) media.pause()
        else media.play()
    }
    onPausedChanged: updatePlayback()
    onVisibleChanged: updatePlayback()
    Component.onDestruction: media.stop()

    MediaPlayer {
        id: media
        source: root.video
        videoOutput: output
        audioOutput: null
        loops: MediaPlayer.Infinite
        playbackRate: root.speed
        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.LoadedMedia) {
                activeAudioTrack = -1
                if (hasVideo) root.updatePlayback()
            }
        }
    }
    VideoOutput {
        id: output
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
