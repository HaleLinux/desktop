/*
    The left part of the bar at the top: the sign of Hale, the name of the program in front, and two
    menus that are the same in every program.
*/
pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale
import org.kde.plasma.extras as PlasmaExtras
import org.kde.taskmanager as TaskManager

Item {
    id: front

    required property TaskManager.TasksModel tasks
    property bool open: false
    signal activated

    // the window in front; none while one looks at the desktop
    property string program: ""
    readonly property var window: tasks.activeTask
    function look(): void {
        program = window?.valid ? String(tasks.data(window, TaskManager.AbstractTasksModel.AppName) ?? "") : "";
    }
    onWindowChanged: look()
    Component.onCompleted: look()

    Layout.minimumWidth: 60
    Layout.preferredWidth: Math.ceil(row.implicitWidth)

    component Entry: Item {
        id: entry
        property alias text: label.text
        property bool strong: false
        property PlasmaExtras.Menu menu: null
        signal triggered

        width: Math.min(260, Math.ceil(label.implicitWidth) + 22)
        height: Hale.Look.stripHeight
        activeFocusOnTab: true
        Accessible.role: Accessible.ButtonMenu
        Accessible.name: text
        Accessible.onPressAction: entry.triggered()
        Keys.onReturnPressed: entry.triggered()
        Keys.onSpacePressed: entry.triggered()
        Keys.onDownPressed: entry.triggered()
        onTriggered: menu?.openRelative()

        Hale.Plate {
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
            height: Hale.Look.placeHeight
            warm: touch.containsMouse
            on: entry.menu?.status === PlasmaExtras.Menu.Open
        }
        Hale.Copy {
            id: label
            x: 11
            width: parent.width - 20
            elide: Text.ElideRight
            anchors.verticalCenter: parent.verticalCenter
            onStrip: true
            size: 15
            weight: entry.strong ? Font.Bold : Font.Medium
            color: Hale.Look.text
            Accessible.ignored: true
        }
        MouseArea {
            id: touch
            anchors.fill: parent
            hoverEnabled: true
            onPressed: entry.triggered()
        }
    }

    Row {
        id: row
        Item {
            id: way
            width: 40
            height: Hale.Look.stripHeight
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: Hale.Words.field
            Accessible.onPressAction: front.activated()
            Keys.onReturnPressed: front.activated()
            Keys.onSpacePressed: front.activated()
            Hale.Plate {
                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                height: Hale.Look.placeHeight
                warm: press.containsMouse
                on: front.open
            }
            Hale.Sign {
                anchors.centerIn: parent
                size: 20
                color: Hale.Session.phase === "idle" || Hale.Session.phase === "off" ? Hale.Look.text : Hale.Look.ring
            }
            MouseArea {
                id: press
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: front.activated()
            }
        }
        Entry {
            id: name
            strong: true
            text: front.program || Hale.Words.desktopName
            menu: own
        }
        Entry {
            id: go
            text: Hale.Words.go
            menu: places
        }
        Entry {
            id: windows
            visible: front.tasks.count > 0
            text: Hale.Words.windowMenu
            menu: list
        }
    }

    PlasmaExtras.Menu {
        id: own
        visualParent: name
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        PlasmaExtras.MenuItem {
            text: Hale.Words.newWindow
            icon: "window-new"
            visible: front.program !== ""
            onClicked: front.tasks.requestNewInstance(front.window)
        }
        PlasmaExtras.MenuItem {
            text: Hale.Words.close
            icon: "window-close"
            visible: front.program !== ""
            onClicked: front.tasks.requestClose(front.window)
        }
        PlasmaExtras.MenuItem {
            text: Hale.Words.allApps
            icon: "view-grid"
            onClicked: front.activated()
        }
    }
    PlasmaExtras.Menu {
        id: places
        visualParent: go
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        function to(kind: int): void {
            Qt.openUrlExternally(StandardPaths.writableLocation(kind));
        }
        PlasmaExtras.MenuItem { text: Hale.Words.home; icon: "user-home"; onClicked: places.to(StandardPaths.HomeLocation) }
        PlasmaExtras.MenuItem { text: Hale.Words.documents; icon: "folder-documents"; onClicked: places.to(StandardPaths.DocumentsLocation) }
        PlasmaExtras.MenuItem { text: Hale.Words.downloads; icon: "folder-download"; onClicked: places.to(StandardPaths.DownloadLocation) }
        PlasmaExtras.MenuItem { text: Hale.Words.photos; icon: "folder-pictures"; onClicked: places.to(StandardPaths.PicturesLocation) }
        PlasmaExtras.MenuItem { text: Hale.Words.music; icon: "folder-music"; onClicked: places.to(StandardPaths.MusicLocation) }
        PlasmaExtras.MenuItem { text: Hale.Words.videos; icon: "folder-videos"; onClicked: places.to(StandardPaths.MoviesLocation) }
        PlasmaExtras.MenuItem { separator: true }
        PlasmaExtras.MenuItem { text: Hale.Words.bin; icon: "user-trash"; onClicked: Qt.openUrlExternally("trash:/") }
    }
    PlasmaExtras.Menu {
        id: list
        visualParent: windows
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        PlasmaExtras.MenuItem {
            text: Hale.Words.minimize
            icon: "window-minimize"
            enabled: front.program !== ""
            onClicked: front.tasks.requestToggleMinimized(front.window)
        }
        PlasmaExtras.MenuItem {
            text: Hale.Words.maximize
            icon: "window-maximize"
            enabled: front.program !== ""
            onClicked: front.tasks.requestToggleMaximized(front.window)
        }
        PlasmaExtras.MenuItem { separator: true }
    }
    // the open windows, newest last
    TaskManager.TasksModel {
        id: every
        filterByCurrentVirtualDesktop: true
        groupMode: TaskManager.TasksModel.GroupDisabled
    }
    Instantiator {
        model: every
        delegate: PlasmaExtras.MenuItem {
            required property int index
            required property var model
            text: String(model.display ?? "")
            icon: model.decoration ?? ""
            onClicked: every.requestActivate(every.makeModelIndex(index))
        }
        onObjectAdded: (index, item) => list.addMenuItem(item as PlasmaExtras.MenuItem)
        onObjectRemoved: (index, item) => list.removeMenuItem(item as PlasmaExtras.MenuItem)
    }
}
