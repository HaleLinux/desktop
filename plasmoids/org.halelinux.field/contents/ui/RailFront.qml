/*
    The field on the side of the screen: at the top the way to ask or to open something, below it what one
    works on, and at the foot the applications.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale
import org.kde.taskmanager as TaskManager

Item {
    id: front

    required property TaskManager.TasksModel tasks
    required property rect area
    property bool open: false
    readonly property bool slim: Hale.Look.slim
    signal activated

    Layout.minimumHeight: 300
    Layout.preferredHeight: 600

    Item {
        id: ask
        width: parent.width
        height: front.slim ? width : 54
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: Hale.Words.field + ", " + said.text
        Accessible.onPressAction: front.activated()
        Keys.onReturnPressed: front.activated()
        Keys.onSpacePressed: front.activated()

        readonly property bool telling: ["working", "waiting", "failed"].includes(Hale.Session.phase)

        Rectangle {
            anchors.fill: parent
            radius: Math.min(Hale.Look.soft + 4, height / 2)
            color: front.open || touch.containsMouse ? Hale.Look.faint(Hale.Look.text, 0.08) : "transparent"
            border { width: 2; color: Hale.Look.accent }
        }
        Hale.Sign {
            id: sign
            x: front.slim ? (parent.width - width) / 2 : 16
            anchors.verticalCenter: parent.verticalCenter
            size: 24
        }
        Hale.Copy {
            id: said
            visible: !front.slim
            anchors { left: sign.right; leftMargin: 12; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            onStrip: true
            weight: Font.DemiBold
            color: Hale.Look.text
            text: ask.telling ? Hale.Session.word : Hale.Words.whatNow
            Accessible.ignored: true
        }
        Hale.RunningLight {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 18; rightMargin: 18 }
            runs: Hale.Session.phase === "working"
        }
        MouseArea {
            id: touch
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: front.activated()
        }
    }

    Item {
        id: head
        anchors { left: parent.left; right: parent.right; top: ask.bottom; topMargin: front.slim ? 10 : 16 }
        height: 36
        Hale.Copy {
            visible: !front.slim
            x: 2
            anchors.verticalCenter: parent.verticalCenter
            onStrip: true
            size: 15
            weight: Font.Bold
            color: Hale.Look.text
            text: Hale.Words.works
        }
        Hale.PageTurn {
            x: front.slim ? (parent.width - width) / 2 : parent.width - width
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            name: "plus"
            label: Hale.Words.newWork
            onTriggered: Hale.Works.add()
        }
    }
    Flickable {
        id: works
        anchors { left: parent.left; right: parent.right; top: head.bottom; topMargin: 6; bottom: apps.top; bottomMargin: 12 }
        contentHeight: cards.height
        clip: contentHeight > height
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: cards
            width: parent.width
            spacing: front.slim ? 8 : 10
            Repeater {
                model: Hale.Works.ids
                delegate: Work {
                    area: front.area
                    width: cards.width
                }
            }
        }
    }

    Column {
        id: apps
        width: parent.width
        anchors.bottom: parent.bottom
        spacing: 10

        Hale.Copy {
            visible: !front.slim
            x: 2
            onStrip: true
            size: 15
            weight: Font.Bold
            color: Hale.Look.text
            text: Hale.Words.apps
        }
        Flickable {
            width: parent.width
            // the works keep at least one card in sight
            readonly property real most: Math.max(pitch, front.height - ask.height - head.height - (front.slim ? 120 : 210))
            readonly property int pitch: grid.size + grid.gap
            height: Math.min(grid.height, Math.floor(most / pitch) * pitch)
            contentHeight: grid.height
            clip: contentHeight > height
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds

            Grid {
                id: grid
                readonly property int size: 46
                readonly property int gap: 10
                columns: front.slim ? 1 : 4
                x: front.slim ? (parent.width - size) / 2 : 0
                columnSpacing: front.slim ? 0 : Math.floor((front.width - 4 * size) / 3)
                rowSpacing: gap
                bottomPadding: 6

                Repeater {
                    model: front.tasks
                    delegate: Hale.AppButton {
                        tasks: front.tasks
                        size: grid.size
                        reach: 4
                    }
                }
                // everything there is
                Item {
                    width: grid.size
                    height: grid.size
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: Hale.Words.allApps
                    Accessible.onPressAction: front.activated()
                    Keys.onReturnPressed: front.activated()
                    Keys.onSpacePressed: front.activated()
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: Hale.Look.faint(Hale.Look.text, more.containsMouse ? 0.16 : 0.08)
                    }
                    Hale.Glyph {
                        anchors.centerIn: parent
                        size: 22
                        color: Hale.Look.text
                        name: "grid"
                    }
                    MouseArea {
                        id: more
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: front.activated()
                    }
                }
            }
        }
    }
}
