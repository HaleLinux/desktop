/*
    The dock of `ada`: the applications of the field as tiles on a piece of glass, with the way to all of
    them at one end and the trash at the other. It keeps nothing itself: the field knows the applications.
*/
pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel
import org.halelinux.desktop as Hale
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

ContainmentItem {
    id: root

    readonly property rect area: Containment.screenGeometry
    readonly property var front: Hale.Fronts.at(Screen.name)
    readonly property TaskManager.TasksModel tasks: front?.tasks ?? null
    readonly property int count: (apps.count ?? 0) + 2
    readonly property int gap: 12
    // smaller where there are many
    readonly property int size: Math.max(28, Math.min(54, Math.floor((area.width - 140) / Math.max(1, count)) - gap))
    readonly property int pad: 11

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    Layout.minimumWidth: paper.width + 16
    Layout.preferredWidth: paper.width + 16
    Layout.maximumWidth: paper.width + 16

    component Tile: Item {
        id: tile
        required property string label
        property alias shown: holder.data
        signal triggered
        width: root.size
        height: root.size
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label
        Accessible.onPressAction: tile.triggered()
        Keys.onReturnPressed: tile.triggered()
        Keys.onSpacePressed: tile.triggered()
        Item {
            id: holder
            anchors.fill: parent
            scale: area.pressed ? 0.94 : area.containsMouse ? 1.06 : 1
            Behavior on scale {
                enabled: !Hale.Look.still
                NumberAnimation { duration: Hale.Look.quick; easing.type: Easing.OutCubic }
            }
        }
        Rectangle {
            visible: tile.activeFocus
            anchors { fill: parent; margins: -4 }
            radius: Hale.Look.soft
            color: "transparent"
            border { width: 2; color: Hale.Look.accent }
        }
        PlasmaCore.ToolTipArea {
            anchors.fill: parent
            mainText: tile.label
            textFormat: Text.PlainText
            location: PlasmaCore.Types.BottomEdge
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.triggered()
            }
        }
    }

    Hale.Glass {
        id: paper
        readonly property var view: root.Window.window
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
        width: row.width + 2 * root.pad
        height: root.size + 2 * root.pad
        radius: Hale.Look.round + 2
        tint: Hale.Look.sky
        density: Math.max(0.42, Hale.Look.strip.opacity)
        at: view ? Qt.point(view.x + x - root.area.x, view.y + y - root.area.y) : Qt.point(0, 0)
        Accessible.role: Accessible.ToolBar
        Accessible.name: Hale.Words.dock

        Row {
            id: row
            x: root.pad
            y: root.pad
            spacing: root.gap

            Tile {
                label: Hale.Words.allApps
                onTriggered: root.front?.toggle()
                shown: Rectangle {
                    anchors.fill: parent
                    radius: width * 0.25
                    color: Hale.Look.darkGround
                    border { width: 1; color: Hale.Look.faint(Hale.Look.lightInk, 0.12) }
                    Hale.Sign {
                        anchors.centerIn: parent
                        size: root.size * 0.52
                        color: Hale.Look.darkAccent
                    }
                }
            }
            Repeater {
                id: apps
                model: root.tasks
                delegate: Hale.AppButton {
                    tasks: root.tasks
                    size: root.size
                    reach: root.gap / 2
                    tallReach: root.pad
                    tipEdge: PlasmaCore.Types.BottomEdge
                }
            }
            Rectangle {
                width: 1
                height: root.size * 0.86
                anchors.verticalCenter: parent.verticalCenter
                color: Hale.Look.faint(Hale.Look.text, 0.2)
            }
            Tile {
                label: Hale.Words.bin
                onTriggered: Qt.openUrlExternally("trash:/")
                shown: Kirigami.Icon {
                    anchors.fill: parent
                    source: bin.count > 0 ? "user-trash-full" : "user-trash"
                    fallback: "user-trash"
                    roundToIconSize: false
                    animated: false
                }
            }
        }
    }
    FolderListModel {
        id: bin
        folder: StandardPaths.writableLocation(StandardPaths.GenericDataLocation) + "/Trash/files"
        showDirs: true
        showHidden: true
    }
}
