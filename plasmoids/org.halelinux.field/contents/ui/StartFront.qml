/*
    The left part of a taskbar: the start button in the corner of the screen, a place to search, and the
    applications.
*/
import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale
import org.kde.taskmanager as TaskManager

Item {
    id: front

    required property TaskManager.TasksModel tasks
    property real room: 0
    property bool open: false
    readonly property real most: room > 0 ? room : 900
    readonly property bool telling: ["working", "waiting", "failed"].includes(Hale.Session.phase)
    signal activated

    Layout.minimumWidth: 160
    Layout.preferredWidth: Math.round(Math.min(most, apps.x + apps.width))

    Rectangle {
        id: start
        width: 18 + sign.width + 10 + Math.ceil(word.implicitWidth) + 20
        height: parent.height
        color: press.pressed ? Hale.Look.faint(Hale.Look.block, 0.86) : press.containsMouse || front.open ? Hale.Look.over(Hale.Look.block, Hale.Look.faint(Hale.Look.blockInk, 0.1)) : Hale.Look.block
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: Hale.Words.start + (front.telling ? ", Memo: " + Hale.Session.word : "")
        Accessible.onPressAction: front.activated()
        Keys.onReturnPressed: front.activated()
        Keys.onSpacePressed: front.activated()

        Hale.Sign {
            id: sign
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            size: 24
            color: Hale.Look.blockInk
        }
        Hale.Copy {
            id: word
            anchors { left: sign.right; leftMargin: 10; verticalCenter: parent.verticalCenter }
            onStrip: true
            size: 15
            weight: Font.Bold
            color: Hale.Look.blockInk
            text: Hale.Words.start
            Accessible.ignored: true
        }
        MouseArea {
            id: press
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: front.activated()
        }
    }

    Rectangle {
        id: find
        readonly property bool fits: front.most - start.width - apps.leastWidth > 200
        visible: fits
        x: start.width + 10
        anchors.verticalCenter: parent.verticalCenter
        width: fits ? Math.min(250, front.most - start.width - apps.leastWidth - 40) : 0
        height: 38
        radius: Hale.Look.soft
        color: Hale.Look.faint(Hale.Look.text, look.containsMouse ? 0.13 : 0.08)
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: Hale.Words.field + ", " + told.text
        Accessible.onPressAction: front.activated()
        Keys.onReturnPressed: front.activated()
        Keys.onSpacePressed: front.activated()

        Hale.Glyph {
            id: lens
            visible: !front.telling
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            size: 19
            color: Hale.Look.text2
            name: "search"
        }
        Hale.Ring {
            visible: front.telling
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            size: 18
            stroke: 1.75
            phase: Hale.Session.phase
        }
        Hale.Copy {
            id: told
            anchors { left: lens.right; leftMargin: 10; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            onStrip: true
            size: 15
            text: front.telling ? Hale.Session.detail || Hale.Session.word : Hale.Session.present && Hale.Session.configured ? Hale.Words.searchHere : Hale.Words.searchAlone
            Accessible.ignored: true
        }
        Hale.RunningLight {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 8; rightMargin: 8 }
            runs: Hale.Session.phase === "working"
        }
        MouseArea {
            id: look
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.IBeamCursor
            onClicked: front.activated()
        }
    }
    Apps {
        id: apps
        x: find.x + find.width + (find.fits ? 18 : 4)
        anchors.verticalCenter: parent.verticalCenter
        tasks: front.tasks
        size: Math.min(34, Hale.Look.stripHeight - 14)
        wide: 16
        most: front.most - x
    }
}
