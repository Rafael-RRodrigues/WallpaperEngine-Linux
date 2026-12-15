import QtQuick
import "Library.js" as Library
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    SceneView {
        anchors.fill: parent
        sceneIndex: Library.indexFor(root.configuration.WallpaperId, root.configuration.Scene)
        speed: root.configuration.Speed / 100
        brightness: root.configuration.Brightness / 100
        fps: root.configuration.Fps
        paused: root.configuration.Paused
        fabric: root.configuration.Fabric
        accent: root.configuration.Accent
        detail: root.configuration.Detail
    }
}
