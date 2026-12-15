import QtQuick
import QtQuick.Controls.Basic

AbstractButton {
    id: button
    required property string symbol
    property bool primary: false
    property bool framed: false
    property color accent: "#75e1c1"
    property string hint: text
    implicitWidth: text ? label.implicitWidth + 55 : 38
    implicitHeight: 38
    hoverEnabled: true
    opacity: enabled ? 1 : 0.42
    Accessible.name: hint
    ToolTip.visible: hovered && !text && !!hint
    ToolTip.text: hint
    ToolTip.delay: 500
    background: Rectangle {
        radius: button.text ? 9 : width / 2
        color: button.primary ? (button.down ? "#51bfa0" : button.hovered ? "#99efd5" : button.accent)
                              : button.down ? "#343a45" : button.hovered ? "#2b303a"
                              : button.framed ? "#1e222b" : "transparent"
        border.color: button.visualFocus ? "white" : button.framed ? "#353a45" : "transparent"
    }
    contentItem: Item {
        Row {
            anchors.centerIn: parent
            spacing: button.text ? 9 : 0
            Glyph {
                anchors.verticalCenter: parent.verticalCenter
                symbol: button.symbol
                ink: label.color
                width: button.text ? 18 : 21
                height: width
            }
            Text {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                text: button.text
                visible: !!text
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: button.primary ? "#0d2722" : "#edf0f5"
            }
        }
    }
}
