// One line that leads somewhere. Tab and the arrows reach it, Enter and the space bar open it.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC2.AbstractButton {
    id: entry

    required property var target // from the catalogue
    property bool chosen: false
    property bool explained: true // with its sentence
    property bool leads: false    // with an arrow
    property bool tile: false
    property real corner: 8
    property color ground: "transparent"
    property string where: target.where ?? ""

    text: target.name
    Accessible.role: Accessible.Button
    Accessible.name: target.name
    Accessible.description: target.line
    activeFocusOnTab: true
    hoverEnabled: true
    leftPadding: 10; rightPadding: 10
    topPadding: explained ? 9 : 6; bottomPadding: topPadding
    Keys.onReturnPressed: clicked()
    Keys.onEnterPressed: clicked()
    Keys.onDownPressed: nextItemInFocusChain(true).forceActiveFocus(Qt.TabFocusReason)
    Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus(Qt.BacktabFocusReason)
    onActiveFocusChanged: if (activeFocus) {
        for (let at = parent; at; at = at.parent) {
            if (at instanceof Flickable) {
                const y = mapToItem(at.contentItem, 0, 0).y;
                at.contentY = Math.max(0, Math.min(Math.max(at.contentY, y + height + 12 - at.height), y - 12));
                break;
            }
        }
    }

    background: Rectangle {
        radius: entry.corner
        color: entry.ground
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: entry.chosen ? Kirigami.Theme.highlightColor : Kirigami.Theme.textColor
            opacity: entry.chosen ? .26 : entry.down ? .12 : entry.hovered ? .06 : 0
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: entry.visualFocus
            color: "transparent"
            border { width: 2; color: Kirigami.Theme.focusColor }
        }
    }
    contentItem: RowLayout {
        spacing: 12
        Glyph {
            name: entry.target.glyph
            colour: entry.target.colour
            tile: entry.tile
            implicitWidth: entry.explained ? 28 : 22
            implicitHeight: implicitWidth
        }
        ColumnLayout {
            spacing: 1
            QQC2.Label {
                Layout.fillWidth: true
                text: entry.target.name
                elide: Text.ElideRight
            }
            QQC2.Label {
                Layout.fillWidth: true
                visible: entry.explained && text !== ""
                text: (entry.where !== "" ? entry.where + " · " : "") + entry.target.line
                elide: Text.ElideRight
                opacity: .68
                font: Kirigami.Theme.smallFont
            }
        }
        Glyph {
            visible: entry.leads
            name: "right"
            implicitWidth: 16; implicitHeight: 16
            opacity: .5
        }
    }
}
