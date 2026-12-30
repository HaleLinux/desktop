/*
    One thing somebody works on, as a small picture of its windows with its name. A click goes there.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale
import org.kde.taskmanager as TaskManager

Item {
    id: work

    required property int index
    // the desktop of KWin
    required property var modelData
    required property rect area
    readonly property bool slim: Hale.Look.slim
    readonly property bool active: String(Hale.Works.current) === String(modelData)
    readonly property color ink: active ? Hale.Look.blockInk : Hale.Look.text
    readonly property string given: Hale.Works.named(index)
    // Without a name of its own it is called like the program one used there last.
    property string borrowed: ""
    readonly property string title: given || borrowed || Hale.Words.newWork

    height: slim ? width : 14 + 60 + 8 + name.height + 12
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: title + ", " + Hale.Words.windows(windows.count)
    Accessible.focusable: true
    Accessible.checkable: true
    Accessible.checked: active
    Accessible.onPressAction: Hale.Works.go(modelData)
    Keys.onReturnPressed: Hale.Works.go(modelData)
    Keys.onSpacePressed: Hale.Works.go(modelData)
    Keys.onDeletePressed: Hale.Works.remove(modelData)

    TaskManager.TasksModel {
        id: windows
        filterByVirtualDesktop: true
        virtualDesktop: work.modelData
        filterByActivity: true
        activity: activities.currentActivity
        screenGeometry: work.area
        filterByScreen: true
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortLastActivated
        onCountChanged: Qt.callLater(work.borrow)
        onDataChanged: Qt.callLater(work.borrow)
        onRowsMoved: Qt.callLater(work.borrow)
    }
    TaskManager.ActivityInfo {
        id: activities
    }
    function borrow(): void {
        borrowed = windows.count > 0 ? String(windows.data(windows.index(0, 0), TaskManager.AbstractTasksModel.AppName) ?? "") : "";
    }
    Component.onCompleted: borrow()

    Rectangle {
        anchors.fill: parent
        radius: work.slim ? Hale.Look.soft : Hale.Look.soft + 4
        color: work.active ? Hale.Look.block : Hale.Look.faint(Hale.Look.text, area.containsMouse ? 0.13 : 0.08)
        border { width: work.activeFocus ? 2 : 0; color: work.active ? Hale.Look.text : Hale.Look.accent }
    }

    Item {
        id: view
        x: work.slim ? 9 : 14
        y: x
        width: parent.width - 2 * x
        height: work.slim ? width : 60
        clip: true
        Rectangle {
            visible: windows.count === 0
            anchors.fill: parent
            radius: 6
            color: "transparent"
            border { width: 1; color: Hale.Look.faint(work.ink, 0.25) }
        }
        Repeater {
            model: windows
            delegate: Rectangle {
                id: pane
                required property int index
                required property var model
                readonly property rect place: model.Geometry ?? Qt.rect(0, 0, 0, 0)
                // a little apart, so that windows side by side do not run into one
                x: Math.max(0, Math.round((place.x - work.area.x) / work.area.width * view.width)) + 1
                y: Math.max(0, Math.round((place.y - work.area.y) / work.area.height * view.height)) + 1
                width: Math.max(8, Math.round(place.width / work.area.width * view.width) - 2)
                height: Math.max(6, Math.round(place.height / work.area.height * view.height) - 2)
                z: -index
                visible: !(model.IsMinimized ?? false) && place.width > 0
                radius: work.slim ? 3 : 5
                // Opaque: a window hides what is below it.
                color: Hale.Look.over(work.active ? Hale.Look.block : Hale.Look.over(Hale.Look.sky, Hale.Look.faint(Hale.Look.text, 0.08)),
                    Hale.Look.faint(work.ink, index === 0 ? 0.62 : 0.36))
            }
        }
    }

    Hale.Copy {
        id: name
        visible: !work.slim
        anchors { left: parent.left; leftMargin: 14; right: many.left; rightMargin: 8; bottom: parent.bottom; bottomMargin: 12 }
        elide: Text.ElideRight
        onStrip: true
        size: 15
        weight: Font.Bold
        color: work.ink
        text: work.title
        Accessible.ignored: true
    }
    Hale.Copy {
        id: many
        visible: !work.slim
        anchors { right: parent.right; rightMargin: 14; baseline: name.baseline }
        onStrip: true
        size: 13
        color: work.active ? work.ink : Hale.Look.text2
        text: Hale.Words.windows(windows.count)
        Accessible.ignored: true
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                Hale.Works.remove(work.modelData);
            } else {
                Hale.Works.go(work.modelData);
            }
        }
    }
    Rectangle {
        id: shut
        visible: Hale.Works.several && !work.slim && (area.containsMouse || cross.containsMouse)
        anchors { right: parent.right; top: parent.top; margins: 8 }
        width: 26
        height: 26
        radius: 13
        color: Hale.Look.over(Hale.Look.sky, Hale.Look.faint(Hale.Look.text, cross.containsMouse ? 0.24 : 0.12))
        Accessible.role: Accessible.Button
        Accessible.name: Hale.Words.closeWork
        Accessible.onPressAction: Hale.Works.remove(work.modelData)
        Hale.Glyph {
            anchors.centerIn: parent
            size: 15
            color: Hale.Look.text
            name: "close"
        }
        MouseArea {
            id: cross
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Hale.Works.remove(work.modelData)
        }
    }
}
