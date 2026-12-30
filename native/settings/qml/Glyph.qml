import QtQuick
import org.kde.kirigami as Kirigami
import "Glyphs.js" as Glyphs

// A line drawing, on a small coloured tile or bare.
Rectangle {
    id: glyph
    property string name: "sliders"
    property string colour: "grey"
    property bool tile: false
    property color ink: tile ? "#ffffff" : Kirigami.Theme.textColor

    implicitWidth: 26
    implicitHeight: 26
    radius: width * .28
    color: !tile ? "transparent" : ({blue: "#3f7fc4", red: "#c4564f", green: "#4b9460", amber: "#b9822a", teal: "#35888b", violet: "#8667b8"})[colour] ?? "#737c86"

    Image {
        readonly property real side: Math.round(glyph.width * (glyph.tile ? .72 : 1))
        anchors.centerIn: parent
        width: side; height: side
        sourceSize: Qt.size(side * Screen.devicePixelRatio, side * Screen.devicePixelRatio)
        source: Glyphs.picture(glyph.name, glyph.ink)
    }
}
