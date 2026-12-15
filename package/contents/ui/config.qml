import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import "Library.js" as Library

Kirigami.FormLayout {
    id: settings
    twinFormLayouts: parentLayout
    property alias formLayout: settings
    property alias cfg_Scene: selector.currentIndex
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
        Kirigami.FormData.label: "Scene"
        model: Library.scenes.map(scene => scene.title)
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
        Kirigami.FormData.label: "Brightness (%)"
        from: 10
        to: 150
        stepSize: 5
    }
    Controls.SpinBox {
        id: rate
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
        visible: selector.currentIndex === 0
        Kirigami.FormData.label: "Fabric"
    }
    KQuickControls.ColorButton {
        id: accent
        visible: selector.currentIndex === 0
        Kirigami.FormData.label: "First accent"
    }
    KQuickControls.ColorButton {
        id: detail
        visible: selector.currentIndex === 0
        Kirigami.FormData.label: "Second accent"
    }
}
