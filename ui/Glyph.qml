import QtQuick
import QtQuick.Shapes

Shape {
    id: glyph
    preferredRendererType: Shape.CurveRenderer
    required property string symbol
    property color ink: "#e7eaf0"
    implicitWidth: 20
    implicitHeight: 20
    readonly property var lines: ({
        landscape: "M2 18L9 8L14 15L17 11L22 18Z M16 5A1.55 1.55 0 1 0 19 5A1.55 1.55 0 1 0 16 5",
        folder: "M3 18V6Q3 4 5 4H10L12.5 7H19Q21 7 21 9V18Q21 20 19 20H5Q3 20 3 18Z M9 13.5H15 M12 10.5V16.5",
        expand: "M4 9V4H9 M15 4H20V9 M20 15V20H15 M9 20H4V15",
        restore: "M9 4V9H4 M20 9H15V4 M15 20V15H20 M4 15H9V20",
        display: "M3 15V6Q3 4 5 4H19Q21 4 21 6V15Q21 17 19 17H5Q3 17 3 15Z M12 17V21M8 21H16",
        close: "M6 6L18 18M18 6L6 18",
        check: "M5 12L10 17L19 7",
        play: "M7 5L19 12L7 19Z",
        pause: "M8 6V18M16 6V18",
        previous: "M6 6V18 M18 6L9 12L18 18Z",
        next: "M18 6V18 M6 6L15 12L6 18Z",
        video: "M3 6H16V18H3Z M16 10L21 7V17L16 14Z"
    })
    transform: Scale { xScale: glyph.width / 24; yScale: glyph.height / 24 }
    ShapePath {
        strokeColor: glyph.ink
        strokeWidth: glyph.symbol === "pause" ? 3.5 : 1.9
        fillColor: ["play", "next", "previous"].includes(glyph.symbol) ? glyph.ink : "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: glyph.lines[glyph.symbol] || "" }
    }
}
