import QtQuick
import "Library.js" as Library
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    SceneView {
        anchors.fill: parent
        sceneIndex: Library.indexFor(root.configuration.WallpaperId, root.configuration.Scene)
        readonly property string selectedId: root.configuration.WallpaperId || ""
        selection: /^file:\/\/\/.*\.mp4$/i.test(selectedId)
                   ? {video: selectedId, layers: [], width: 1, height: 1} : null
        speed: root.configuration.Speed / 100
        brightness: root.configuration.Brightness / 100
        fps: root.configuration.Fps
        paused: root.configuration.Paused
        fabric: root.configuration.Fabric
        accent: root.configuration.Accent
        detail: root.configuration.Detail
    }
}
