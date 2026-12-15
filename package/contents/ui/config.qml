import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import "Library.js" as Library

Kirigami.FormLayout {
    id: settings
    twinFormLayouts: parentLayout
    property alias formLayout: settings
    property int cfg_Scene: 0
    property string cfg_WallpaperId: ""
    readonly property var selected: Library.scenes[selector.currentIndex]
    property alias cfg_Speed: speed.value
    property alias cfg_Brightness: brightness.value
    property alias cfg_Fps: rate.value
    property alias cfg_Paused: pause.checked
    property alias cfg_Fabric: fabric.color
    property alias cfg_Accent: accent.color
    property alias cfg_Detail: detail.color

    Controls.ComboBox {
        id: selector
        implicitWidth: Kirigami.Units.gridUnit * 12
        Kirigami.FormData.label: "Wallpaper"
        model: Library.scenes.map(scene => scene.label)
        currentIndex: Library.indexFor(settings.cfg_WallpaperId, settings.cfg_Scene)
        onActivated: index => {
            settings.cfg_WallpaperId = Library.scenes[index].id
            settings.cfg_Scene = index
        }
    }
    Controls.SpinBox {
        id: speed
        Kirigami.FormData.label: "Speed (%)"
        from: 10
        to: 300
        stepSize: 10
    }
    Controls.SpinBox {
        id: brightness
        visible: !settings.selected?.video
        Kirigami.FormData.label: "Brightness (%)"
        from: 10
        to: 150
        stepSize: 5
    }
    Controls.SpinBox {
        id: rate
        visible: !settings.selected?.video
        Kirigami.FormData.label: "Frame limit (fps)"
        from: 10
        to: 60
        stepSize: 5
    }
    Controls.CheckBox {
        id: pause
        text: "Pause animation"
    }
    KQuickControls.ColorButton {
        id: fabric
        visible: settings.selected?.id === "eagleflag"
        Kirigami.FormData.label: "Fabric"
    }
    KQuickControls.ColorButton {
        id: accent
        visible: settings.selected?.id === "eagleflag"
        Kirigami.FormData.label: "First accent"
    }
    KQuickControls.ColorButton {
        id: detail
        visible: settings.selected?.id === "eagleflag"
        Kirigami.FormData.label: "Second accent"
    }
}
