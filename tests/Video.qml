import QtQuick
import QtMultimedia
import "../build/package/contents/ui" as Native
import "../build/package/contents/ui/Library.js" as Library

Window {
    id: window
    width: 640
    height: 360
    visible: true
    property int stage: 0
    property double position: 0
    property int ticks: 0
    property int tested: 0
    property bool grabbing: false
    function capture(frame) {
        grabbing = true
        const path = Qt.resolvedUrl("../build/movie-" + tested + "-" + frame + ".png")
        const started = view.grabToImage(result => {
            if (!result.saveToFile(decodeURIComponent(path.toString().slice(7))))
                window.fail("frame save")
            window.grabbing = false
        }, Qt.size(320, 180))
        if (!started) fail("capture")
    }

    Native.SceneView {
        id: view
        anchors.fill: parent
        sceneIndex: Library.scenes.findIndex(entry => !!entry.video)
    }

    function fail(reason) {
        console.error("Video test failed at", view.sceneIndex, stage, reason)
        Qt.exit(1)
    }

    Timer {
        interval: 100
        repeat: true
        running: true
        onTriggered: {
            if (++window.ticks > 130 || !view.isVideo) return window.fail("no playback")
            if (!view.videoLayer || window.grabbing) return
            const player = view.videoLayer.player
            if (view.videoLayer.failed) return window.fail(player.errorString)
            if (player.audioOutput || player.loops !== MediaPlayer.Infinite)
                return window.fail("audio output or loop setting")
            if (window.stage === 0 && player.playing && player.position > 350 && player.hasVideo) {
                if (player.activeAudioTrack !== -1) return window.fail("audio track")
                console.log("Video", view.sceneIndex, "playing", player.duration, player.position)
                view.paused = true
                window.stage = 1
            } else if (window.stage === 1 && player.playbackState === MediaPlayer.PausedState) {
                window.position = player.position
                window.capture(0)
                window.stage = 2
            } else if (window.stage === 2) {
                if (player.position !== window.position) return window.fail("pause")
                view.speed = 1.5
                view.paused = false
                window.stage = 3
            } else if (window.stage === 3 && player.position > window.position + 600) {
                window.capture(1)
                window.stage = 4
            } else if (window.stage === 4) {
                if (Math.abs(player.playbackRate - 1.5) > 0.01) return window.fail("speed")
                player.position = player.duration - 450
                window.stage = 5
            } else if (window.stage === 5 && player.position > player.duration - 1000) {
                window.stage = 6
            } else if (window.stage === 6 && player.position < player.duration / 2 && player.playing) {
                console.log("Looped", view.sceneIndex, player.position)
                window.tested++
                window.ticks = 0
                window.stage = 0
                view.speed = 1
                if (view.sceneIndex + 1 < Library.scenes.length) {
                    view.sceneIndex++
                } else {
                    console.log("Videos passed", window.tested)
                    view.sceneIndex = 0
                    if (!view.isVideo && view.videoLayer) return window.fail("decoder still loaded")
                    Qt.quit()
                }
            }
        }
    }
}
