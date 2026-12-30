/*
    A word of the strip that opens a sheet. In a bar and on a narrow strip only its drawing is seen, on an
    upright strip it fills its place like a button.
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore

Item {
    id: word

    property alias text: label.text
    property alias weight: label.weight
    property alias drawing: glyph.name
    // what a click leads to, told below the pointer
    property string tip: ""
    property bool open: false
    // before the word
    default property alias before: row.data
    // without a drawing there is nothing else to show than the word
    readonly property bool bare: (Look.slim || !Look.plain && !Look.upright) && row.implicitWidth > 0
    readonly property int wide: bare ? row.implicitWidth : Math.ceil(row.implicitWidth + label.implicitWidth + (row.implicitWidth > 0 ? 8 : 0))
    // everything stands in the middle, not at the left
    readonly property bool centred: bare || Look.upright
    signal triggered

    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: Look.stripHeight
    implicitHeight: Look.stripHeight
    implicitWidth: wide + (bare ? 16 : 24)

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: word.triggered()
    activeFocusOnTab: true
    Keys.onReturnPressed: word.triggered()
    Keys.onSpacePressed: word.triggered()

    Plate {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: Look.placeHeight
        warm: area.containsMouse
        solid: Look.upright
        on: word.open
    }
    Row {
        id: row
        anchors { left: parent.left; leftMargin: word.centred ? Math.round((word.width - word.wide) / 2) : 12; verticalCenter: parent.verticalCenter }
        Glyph {
            id: glyph
            visible: name !== ""
            size: 18
            color: label.color
        }
    }
    Copy {
        id: label
        visible: !word.bare
        anchors { right: parent.right; rightMargin: word.centred ? Math.floor((word.width - word.wide) / 2) : 12; verticalCenter: parent.verticalCenter }
        onStrip: true
        color: area.containsMouse || word.open ? Look.text : Look.text2
        Accessible.ignored: true
    }
    PlasmaCore.ToolTipArea {
        anchors.fill: parent
        active: (word.tip !== "" || word.bare) && !word.open
        mainText: word.tip || word.text
        textFormat: Text.PlainText
        location: Look.tipEdge
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: word.triggered()
        }
    }
}
