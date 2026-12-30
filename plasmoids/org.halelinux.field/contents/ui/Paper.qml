/*
    One of the files opened last: its icon, its name and where it lies.
*/
import QtQuick
import org.halelinux.desktop as Hale
import org.kde.kirigami as Kirigami

Item {
    id: paper

    required property int index
    required property var model
    required property var source
    required property Cursor cursor
    readonly property bool markable: true
    readonly property bool marked: cursor.at === paper
    readonly property string title: String(model.display ?? "")
    readonly property string meaning: String(model.description ?? "")
    signal triggered
    signal opened

    onTriggered: if (source.trigger(index, "", null)) {
        opened();
    }
    height: Math.max(48, Hale.Look.type(46))
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.description: meaning
    Accessible.onPressAction: paper.triggered()

    Hale.Plate {
        anchors { fill: parent; margins: 2 }
        warm: area.containsMouse
        on: paper.marked
    }
    Kirigami.Icon {
        id: icon
        x: 10
        width: 26
        height: 26
        anchors.verticalCenter: parent.verticalCenter
        source: paper.model.decoration || "text-x-generic"
    }
    Column {
        anchors { left: icon.right; leftMargin: 10; right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
        Hale.Copy {
            width: parent.width
            elide: Text.ElideMiddle
            size: 14
            weight: Font.Medium
            color: Hale.Look.text
            text: paper.title
            Accessible.ignored: true
        }
        Hale.Copy {
            visible: text !== ""
            width: parent.width
            elide: Text.ElideMiddle
            size: 12
            color: Hale.Look.text3
            text: paper.meaning
            Accessible.ignored: true
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: paper.triggered()
    }
}
