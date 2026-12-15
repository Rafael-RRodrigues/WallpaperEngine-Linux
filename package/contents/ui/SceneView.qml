import QtQuick
import "Library.js" as Library

Rectangle {
    id: view
    color: "#10141d"
    clip: true
    property int sceneIndex: 0
    property real speed: 1
    property real brightness: 1
    property int fps: 30
    property bool paused: false
    property color fabric: "#2e612f"
    property color accent: "white"
    property color detail: "red"
    property real elapsed: 0
    readonly property var scene: Library.scenes[sceneIndex] || Library.scenes[0]
    readonly property real zoom: Math.max(width / scene.width, height / scene.height)

    Timer {
        property double previous: 0
        interval: Math.round(1000 / Math.max(1, Math.min(view.fps, 60)))
        running: view.visible && !view.paused && view.speed > 0 && !failure.visible
        repeat: true
        onRunningChanged: previous = Date.now()
        onTriggered: {
            const now = Date.now()
            view.elapsed += Math.max(0, Math.min(now - previous, 200)) * view.speed / 1000
            previous = now
        }
    }

    Repeater {
        id: layers
        model: view.scene.layers
        delegate: ShaderEffect {
            id: effect
            required property var modelData
            width: modelData.width * view.zoom
            height: modelData.height * view.zoom
            x: (view.width - width) / 2 + (modelData.origin[0] - view.scene.width / 2) * view.zoom
            y: (view.height - height) / 2 - (modelData.origin[1] - view.scene.height / 2) * view.zoom
            rotation: -modelData.angle * 180 / Math.PI
            fragmentShader: "layer.frag.qsb"
            property real clockTime: view.elapsed
            property real gain: view.brightness
            property real mode: modelData.mode
            property real opacityFactor: modelData.alpha
            property vector4d motion: Qt.vector4d(modelData.speed, modelData.amount, modelData.scroll, 0)
            property vector3d rates: Qt.vector3d(...modelData.rates)
            property color baseTint: view.fabric
            property color firstTint: view.accent
            property color secondTint: view.detail
            component MapImage: Image {
                required property int slot
                visible: false
                asynchronous: true
                source: effect.modelData.textures[slot] || effect.modelData.textures[0]
            }
            property var tex0: MapImage { slot: 0 }
            property var tex1: MapImage { slot: 1 }
            property var tex2: MapImage { slot: 2 }
            property var tex3: MapImage { slot: 3 }
            readonly property bool failed: status === ShaderEffect.Error ||
                [tex0, tex1, tex2, tex3].some(img => img.status === Image.Error)
        }
    }

    Text {
        id: failure
        anchors.centerIn: parent
        color: "white"
        width: parent.width * 0.8
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        text: "Native Wall could not load this scene. Check the local files and run the installer again."
        visible: {
            for (let i = 0; i < layers.count; ++i)
                if (layers.itemAt(i)?.failed) return true
            return false
        }
    }
}
