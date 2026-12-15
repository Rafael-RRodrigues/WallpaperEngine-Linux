import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    SceneView {
        anchors.fill: parent
        sceneIndex: root.configuration.Scene
        speed: root.configuration.Speed / 100
        brightness: root.configuration.Brightness / 100
        fps: root.configuration.Fps
        paused: root.configuration.Paused
        fabric: root.configuration.Fabric
        accent: root.configuration.Accent
        detail: root.configuration.Detail
    }
}
