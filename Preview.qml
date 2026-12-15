import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import QtQuick.Dialogs
import "ui"
import "build/package/contents/ui" as Native
import "build/package/contents/ui/Library.js" as Library

ApplicationWindow {
    id: win
    visible: true
    title: "Native Wall " + Library.version
    width: 1120
    height: 700
    minimumWidth: 760
    minimumHeight: 480
    color: "#101217"
    readonly property color mint: "#75e1c1"
    readonly property color muted: "#a1a9b8"
    readonly property bool compact: width < 930 || height < 590
    property bool immersive: false
    onVisibilityChanged: if (win.visibility !== Window.FullScreen && win.visible) immersive = false
    property var bridge: typeof plasmaBridge === "undefined" ? null : plasmaBridge
    property var entries: Library.scenes.filter(s => !!s.video).concat(Library.scenes.filter(s => !s.video))
    property int selected: 0
    Component.onCompleted: {
        choose(entries[0]?.video ? 0 : Math.max(0, entries.findIndex(item => item.id === "beach")))
    }
    readonly property var current: entries[selected]
    property bool paused: false
    property bool busy: false
    property string notice: ""
    property bool error: false
    property bool wasMaximized: false

    function choose(index) {
        if (!entries.length) return
        selected = (index + entries.length) % entries.length
        list.positionViewAtIndex(selected, ListView.Contain)
        notice = ""
    }
    function addFile(url) {
        const uri = url.toString()
        if (!/^file:\/\/\/.*\.mp4$/i.test(uri)) {
            notify("Escolha um arquivo MP4 local.", true)
            return
        }
        let index = entries.findIndex(s => s.video === uri)
        if (index < 0) {
            index = entries.length
            const name = decodeURIComponent(uri.split("/").pop()).slice(0, -4)
            entries = entries.concat([{id: uri, title: name, video: uri, width: 1, height: 1, layers: []}])
        }
        choose(index)
    }
    function toggleScreen() {
        if (immersive) {
            immersive = false
            if (wasMaximized) showMaximized()
            else showNormal()
        } else {
            wasMaximized = visibility === Window.Maximized
            showFullScreen()
            immersive = true
        }
    }
    function notify(message, failed) {
        notice = message
        error = failed
        clearNotice.restart()
    }
    Timer { id: clearNotice; interval: 5000; onTriggered: win.notice = "" }
    Connections {
        target: win.bridge
        function onCompleted(ok, message) {
            win.busy = false
            win.notify(ok ? "Wallpaper aplicado no Plasma." : message || "Não foi possível aplicar o wallpaper.", !ok)
        }
    }
    FileDialog {
        id: picker
        title: "Abrir vídeo local"
        nameFilters: ["Vídeos MP4 (*.mp4 *.MP4)"]
        onAccepted: win.addFile(selectedFile)
    }
    onClosing: event => { if (busy) event.accepted = false }
    Shortcut { sequence: "Space"; enabled: !!win.current && !confirm.visible; onActivated: win.paused = !win.paused }
    Shortcut { sequence: "Right"; enabled: !confirm.visible; onActivated: win.choose(win.selected + 1) }
    Shortcut { sequence: "Left"; enabled: !confirm.visible; onActivated: win.choose(win.selected - 1) }
    Shortcut { sequence: "Ctrl+O"; enabled: !confirm.visible; onActivated: picker.open() }
    Shortcut { sequence: "F11"; enabled: !!win.current && !confirm.visible; onActivated: win.toggleScreen() }
    Shortcut {
        sequence: "Escape"
        enabled: !confirm.visible
        onActivated: win.immersive ? win.toggleScreen() : win.close()
    }

    component Caption: Text {
        color: "#f4f6fa"
        font.pixelSize: 14
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    Rectangle {
        id: topbar
        visible: !win.immersive
        width: parent.width
        height: win.compact ? 60 : 70
        color: "#16191f"
        Rectangle {
            id: logo
            x: 22
            anchors.verticalCenter: parent.verticalCenter
            width: 33; height: width; radius: 10
            color: win.mint
            Glyph { anchors.centerIn: parent; symbol: "landscape"; ink: "#0e322c"; width: 23; height: width }
        }
        Caption {
            id: brand
            anchors.left: logo.right
            anchors.leftMargin: 11
            anchors.verticalCenter: parent.verticalCenter
            text: "Native Wall"
            font.pixelSize: 19
            font.weight: Font.DemiBold
        }
        Caption {
            anchors.left: brand.right
            anchors.leftMargin: 10
            anchors.verticalCenter: brand.verticalCenter
            text: Library.version
            color: win.muted
            font.pixelSize: 13
        }
        ActionButton {
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            symbol: "folder"
            framed: true
            text: "Abrir MP4"
            onClicked: picker.open()
        }
        Rectangle { width: parent.width; height: 1; anchors.bottom: parent.bottom; color: "#292d36" }
    }

    Rectangle {
        id: sidebar
        visible: !win.immersive
        anchors.top: topbar.bottom
        anchors.bottom: parent.bottom
        width: win.compact ? 198 : Math.min(270, win.width * 0.238)
        color: "#16191f"
        Rectangle { width: 1; height: parent.height; anchors.right: parent.right; color: "#292d36" }
        Caption {
            id: heading
            x: 22; y: 20
            text: "Biblioteca"
            font.pixelSize: 16
            font.weight: Font.DemiBold
        }
        Caption {
            anchors.right: parent.right
            anchors.rightMargin: 22
            anchors.verticalCenter: heading.verticalCenter
            text: win.entries.length
            color: win.muted
        }
        ListView {
            id: list
            anchors.fill: parent
            anchors.topMargin: 55
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            clip: true
            model: win.entries
            currentIndex: win.selected
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { x: list.width + 3; width: 6 }
            delegate: AbstractButton {
                id: tile
                objectName: "tile" + index
                required property int index
                required property var modelData
                readonly property bool chosen: index === win.selected
                width: list.width
                height: thumb.height + 46
                hoverEnabled: true
                Accessible.name: modelData.title
                Accessible.checked: chosen
                onClicked: win.choose(index)
                ToolTip.visible: hovered && titleLabel.truncated
                ToolTip.text: modelData.title
                Rectangle {
                    id: thumb
                    width: parent.width
                    height: Math.round(width * 0.51)
                    color: "#252933"
                    radius: 10
                    Glyph {
                        anchors.centerIn: parent
                        visible: cover.status !== Image.Ready
                        symbol: tile.modelData.video ? "video" : "landscape"
                        ink: win.muted
                        width: 30; height: width
                    }
                    Image {
                        id: cover
                        anchors.fill: parent
                        anchors.margins: 4
                        source: tile.modelData.cover || ""
                        sourceSize.width: 480
                        fillMode: Image.PreserveAspectCrop
                        clip: true
                        asynchronous: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: "transparent"
                        border.width: 2
                        border.color: tile.visualFocus ? "white" : tile.chosen ? win.mint :
                                      tile.hovered ? "#697588" : "#252933"
                    }
                    Rectangle {
                        visible: tile.chosen || !!tile.modelData.video
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 11
                        width: 24; height: width; radius: 12
                        color: tile.chosen ? win.mint : "#bb14171e"
                        Glyph {
                            anchors.centerIn: parent
                            symbol: tile.chosen ? "check" : "video"
                            ink: tile.chosen ? "#092922" : "white"
                            width: 16; height: 16
                        }
                    }
                }
                Caption {
                    id: titleLabel
                    anchors.top: thumb.bottom
                    anchors.topMargin: 6
                    x: 5
                    width: parent.width - 10
                    text: tile.modelData.title
                    color: tile.chosen ? win.mint : "#e3e5ec"
                    font.weight: Font.Medium
                    font.pixelSize: 13
                }
            }
        }
    }

    Item {
        id: detail
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: topbar.bottom
        anchors.bottom: parent.bottom
        anchors.margins: win.compact ? 18 : 30
        visible: !win.immersive && !!win.current
        Caption {
            id: nameLabel
            width: parent.width - 58
            text: win.current?.title || ""
            font.pixelSize: win.compact ? 22 : 27
            font.weight: Font.DemiBold
            ToolTip.visible: nameHover.hovered && truncated
            ToolTip.text: text
            HoverHandler { id: nameHover }
        }
        Caption {
            anchors.top: nameLabel.bottom
            anchors.topMargin: 3
            text: win.current?.video ? "Vídeo MP4  ·  Sem áudio" :
                  "Cena  ·  " + win.current?.width + " × " + win.current?.height
            color: win.muted
            font.pixelSize: 13
        }
        ActionButton {
            anchors.right: parent.right
            y: 4
            objectName: "expand"
            symbol: "expand"
            hint: "Tela cheia (F11)"
            framed: true
            onClicked: win.toggleScreen()
        }
        Item {
            id: previewArea
            anchors.fill: parent
            anchors.topMargin: win.compact ? 65 : 80
            anchors.bottomMargin: win.compact ? 60 : 76
        }
        RowLayout {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 44
            spacing: win.compact ? 4 : 9
            ActionButton {
                symbol: "previous"
                hint: "Anterior"
                enabled: win.entries.length > 1
                onClicked: win.choose(win.selected - 1)
            }
            ActionButton {
                objectName: "pause"
                primary: true
                implicitWidth: 44
                implicitHeight: 44
                symbol: win.paused ? "play" : "pause"
                hint: win.paused ? "Reproduzir" : "Pausar"
                onClicked: win.paused = !win.paused
            }
            ActionButton {
                symbol: "next"
                hint: "Próximo"
                enabled: win.entries.length > 1
                onClicked: win.choose(win.selected + 1)
            }
            Item { Layout.fillWidth: true }
            Caption { text: "Velocidade"; color: win.muted; visible: !win.compact; font.pixelSize: 13 }
            Slider {
                id: rate
                objectName: "rate"
                from: 0.1; to: 3; stepSize: 0.1; value: 1
                Layout.preferredWidth: win.compact ? 90 : 122
                Accessible.name: "Velocidade"
                background: Rectangle {
                    x: rate.leftPadding
                    y: (rate.height - height) / 2
                    width: rate.availableWidth
                    height: 4; radius: 2; color: "#414653"
                    Rectangle { height: 4; radius: 2; width: rate.visualPosition * parent.width; color: win.mint }
                }
                handle: Rectangle {
                    x: rate.leftPadding + rate.visualPosition * (rate.availableWidth - width)
                    y: (rate.height - height) / 2
                    width: 14; height: width; radius: width / 2
                    color: rate.pressed || rate.visualFocus ? win.mint : "#f3f7fb"
                }
            }
            Caption { text: rate.value.toFixed(1).replace(".", ",") + "×"; Layout.preferredWidth: 40; font.pixelSize: 13 }
            Item { Layout.fillWidth: true }
            ActionButton {
                objectName: "apply"
                primary: true
                implicitHeight: 42
                symbol: "display"
                text: win.busy ? "Aplicando…" : "Aplicar no Plasma"
                enabled: !!win.bridge && !win.busy && !wallpaper.failed
                onClicked: confirm.open()
                visible: !!win.bridge
            }
        }
    }

    Native.SceneView {
        id: wallpaper
        objectName: "wallpaper"
        visible: !!win.current
        parent: win.immersive ? win.contentItem : previewArea
        anchors.fill: parent
        selection: win.current || null
        speed: rate.value
        paused: win.paused || win.visibility === Window.Minimized
        TapHandler { onDoubleTapped: win.toggleScreen() }
        HoverHandler { id: pointerInPreview }
        ActionButton {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 18
            visible: win.immersive && pointerInPreview.hovered
            framed: true
            symbol: "restore"
            hint: "Sair da tela cheia (Esc)"
            onClicked: win.toggleScreen()
        }
    }
    Column {
        anchors.centerIn: detail
        visible: !win.current
        spacing: 16
        Caption { text: "Abra um MP4 para começar"; font.pixelSize: 19 }
        ActionButton {
            anchors.horizontalCenter: parent.horizontalCenter
            primary: true
            text: "Escolher arquivo"
            symbol: "folder"
            onClicked: picker.open()
        }
    }
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(win.width - 48, 430)
        height: dialogText.implicitHeight + 32
        radius: 12
        color: "#222731"
        border.color: win.error ? "#ed937d" : win.mint
        visible: !!win.notice
        Caption {
            id: dialogText
            anchors.centerIn: parent
            width: parent.width - 36
            text: win.notice
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
        }
    }
    Dialog {
        id: confirm
        objectName: "confirm"
        anchors.centerIn: parent
        width: Math.min(430, win.width - 32)
        modal: true
        padding: 24
        background: Rectangle { color: "#1b1f28"; radius: 14; border.color: "#373d49" }
        contentItem: ColumnLayout {
            spacing: 16
            Caption { text: "Aplicar no Plasma?"; font.pixelSize: 20; font.weight: Font.DemiBold }
            Caption {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: "#c8cfda"
                text: "O Native Wall será instalado ou atualizado para seu usuário. A seleção será aplicada a todas as áreas de trabalho e monitores."
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                ActionButton { text: "Cancelar"; symbol: "close"; onClicked: confirm.close() }
                ActionButton {
                    objectName: "accept"
                    text: "Aplicar"
                    primary: true
                    symbol: "check"
                    onClicked: {
                        win.busy = true
                        win.bridge.apply(win.current.id, Math.round(rate.value * 100), win.paused)
                        confirm.close()
                    }
                }
            }
        }
    }
}
