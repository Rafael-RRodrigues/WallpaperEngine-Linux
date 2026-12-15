import QtQuick
import "../build/package/contents/ui" as Native

Window {
    id: window
    width: 800
    height: 450
    visible: true
    Native.SceneView {
        id: scene
        anchors.fill: parent
        paused: true
    }

    property int frame: 0
    Timer {
        id: settle
        interval: 600
        running: true
        onTriggered: {
            const output = Qt.resolvedUrl("../build/frame" + window.frame + ".png")
            const ok = scene.grabToImage(result => {
                if (!result.saveToFile(decodeURIComponent(output.toString().slice(7)))) {
                    console.error("Could not save " + output)
                    Qt.exit(1)
                    return
                }
                console.log("Captured", scene.scene.title, window.frame, scene.elapsed)
                ++window.frame
                if (window.frame === 9) {
                    Qt.quit()
                    return
                }
                if (window.frame % 3 === 0) {
                    scene.sceneIndex++
                    scene.elapsed = 0
                }
                scene.paused = window.frame % 3 !== 1
                settle.restart()
            })
            if (!ok) Qt.exit(1)
        }
    }
}
