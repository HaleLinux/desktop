/*
    The one main action of a page: a filled button.
*/
import QtQuick

Item {
    id: block

    property alias text: label.text
    property bool marked: activeFocus
    signal triggered

    implicitWidth: label.implicitWidth + 40
    implicitHeight: Math.max(38, label.implicitHeight + 14)
    activeFocusOnTab: enabled

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.focusable: true
    Accessible.onPressAction: block.triggered()

    Keys.onReturnPressed: block.triggered()
    Keys.onEnterPressed: block.triggered()
    Keys.onSpacePressed: block.triggered()

    Rectangle {
        anchors.fill: parent
        radius: Math.min(Look.button, height / 2)
        color: area.pressed ? Look.faint(Look.block, 0.86) : Look.block
    }
    Rectangle {
        visible: block.marked
        anchors { fill: parent; margins: -4 }
        radius: Look.button === 0 ? 0 : Math.min(Look.button + 4, height / 2)
        color: "transparent"
        border { width: 2; color: Look.accent }
    }
    Copy {
        id: label
        anchors { horizontalCenter: parent.horizontalCenter; verticalCenter: parent.verticalCenter }
        weight: Font.DemiBold
        color: Look.blockInk
        Accessible.ignored: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: block.triggered()
    }
}
