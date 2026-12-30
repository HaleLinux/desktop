/*
    Time and date apart: below each other in the corner of a taskbar, side by side at the foot of an
    upright strip, and the time alone where that is narrow.
*/
import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale

Item {
    id: face

    required property var parts
    property bool open: false
    readonly property bool upright: Hale.Look.upright
    readonly property bool dated: !Hale.Look.slim && (upright || Hale.Look.strip.date)
    signal triggered

    Layout.minimumWidth: implicitWidth
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    implicitWidth: Math.ceil(Math.max(time.implicitWidth, dated ? date.implicitWidth : 0)) + 20
    implicitHeight: upright ? 36 : Hale.Look.stripHeight

    Accessible.role: Accessible.Button
    Accessible.name: Hale.Words.clock + ", " + parts.time + ", " + parts.date
    Accessible.onPressAction: face.triggered()
    activeFocusOnTab: true
    Keys.onReturnPressed: face.triggered()
    Keys.onSpacePressed: face.triggered()

    Hale.Plate {
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: face.upright ? parent.height : Hale.Look.placeHeight + 4
        warm: area.containsMouse
        on: face.open
    }
    Hale.Copy {
        id: time
        x: face.upright && face.dated ? 10 : face.upright ? (parent.width - width) / 2 : parent.width - width - 10
        y: face.upright || !face.dated ? (parent.height - height) / 2 : parent.height / 2 - height
        onStrip: true
        size: face.upright ? Hale.Look.slim ? 15 : 17 : 14
        weight: face.upright ? Font.Bold : Font.Medium
        color: Hale.Look.text
        text: face.parts.time
        Accessible.ignored: true
    }
    Hale.Copy {
        id: date
        visible: face.dated
        x: parent.width - width - 10
        y: face.upright ? (parent.height - height) / 2 : parent.height / 2
        onStrip: true
        size: 14
        color: face.upright ? Hale.Look.text2 : Hale.Look.text
        text: face.upright ? face.parts.date : face.parts.figures
        Accessible.ignored: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: face.triggered()
    }
}
