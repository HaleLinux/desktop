/*
    One of the two small arrows beside the name of the month.
*/
import QtQuick

Item {
    id: turn

    property alias name: arrow.name
    required property string label
    signal triggered

    width: 28
    height: 28
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: triggered()
    Keys.onReturnPressed: triggered()
    Keys.onSpacePressed: triggered()

    Plate {
        anchors.fill: parent
        warm: area.containsMouse
        solid: true
        focused: turn.activeFocus
    }
    Glyph {
        id: arrow
        anchors.centerIn: parent
        size: 18
        color: Look.text2
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: turn.triggered()
    }
}
