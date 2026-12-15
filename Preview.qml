import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "build/package/contents/ui" as Native
import "build/package/contents/ui/Library.js" as Library

ApplicationWindow {
    id: window
    visible: true
    title: "Native Wall"
    width: 1024
    height: 620
    minimumWidth: 660
    minimumHeight: 360
    color: "#11141a"
    Native.SceneView {
        id: wallpaper
        anchors.fill: parent
        sceneIndex: selector.currentIndex
        speed: speedControl.value
        paused: pause.checked
    }
    Shortcut { sequence: "Space"; onActivated: pause.toggle() }
    Shortcut { sequence: "Right"; onActivated: selector.incrementCurrentIndex() }
    Shortcut { sequence: "Left"; onActivated: selector.decrementCurrentIndex() }
    Shortcut { sequence: "Escape"; onActivated: window.close() }
    footer: ToolBar {
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            ComboBox {
                id: selector
                model: Library.scenes.map(s => s.label)
                Component.onCompleted: currentIndex = Math.max(0, Library.scenes.findIndex(s => !!s.video))
                Layout.fillWidth: true
                Layout.minimumWidth: 185
                Layout.maximumWidth: 480
                ToolTip.visible: hovered
                ToolTip.text: currentText
            }
            Item { Layout.fillWidth: true }
            Label { text: "Speed" }
            Slider { id: speedControl; from: 0.1; to: 3; stepSize: 0.1; value: 1 }
            Label { text: speedControl.value.toFixed(1) + "×"; Layout.preferredWidth: 48 }
            ToolButton {
                id: pause
                checkable: true
                text: checked ? "Play" : "Pause"
                icon.name: checked ? "media-playback-start" : "media-playback-pause"
            }
        }
    }
}
