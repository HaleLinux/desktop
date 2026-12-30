// A few areas on the left; an area shows cards, a card leads to its page, and the line above says where one is.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

Item {
    id: pano

    required property var window
    readonly property alias slot: slot
    readonly property alias field: field

    ColumnLayout {
        id: left
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 12 }
        width: Math.max(220, Math.min(290, parent.width * .27))
        spacing: 10
        Person { Layout.fillWidth: true; window: pano.window; corner: 5 }
        Field { id: field; Layout.fillWidth: true; window: pano.window; results: list }
        QQC2.ScrollView {
            id: side
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
            ColumnLayout {
                width: side.availableWidth
                spacing: 3
                Repeater {
                    model: Catalogue.areas
                    Entry {
                        required property var modelData
                        target: modelData
                        Layout.fillWidth: true
                        explained: false
                        topPadding: 8; bottomPadding: 8
                        corner: 5
                        chosen: pano.window.words === "" && pano.window.area.id === modelData.id
                        onClicked: pano.window.go("area:" + modelData.id)
                        Rectangle {
                            visible: parent.chosen
                            width: 3; height: 16; radius: 1.5
                            y: (parent.height - height) / 2
                            color: Kirigami.Theme.linkColor
                        }
                    }
                }
            }
        }
    }

    RowLayout {
        id: top
        anchors { left: left.right; right: parent.right; top: parent.top; margins: 16; leftMargin: 20 }
        height: 40
        spacing: 8
        QQC2.ToolButton {
            visible: pano.window.canGoBack || pano.window.words !== ""
            icon.name: "go-previous"
            Accessible.name: pano.window.say("Geri", "Back")
            onClicked: pano.window.back()
        }
        QQC2.AbstractButton {
            id: up
            visible: pano.window.page !== null && pano.window.words === "" && pano.window.area.pages.length > 1
            text: pano.window.area.name ?? ""
            hoverEnabled: true
            Keys.onReturnPressed: clicked()
            onClicked: pano.window.go("area:" + pano.window.area.id)
            contentItem: Kirigami.Heading { text: up.text; opacity: up.hovered || up.visualFocus ? 1 : .62; font.underline: up.visualFocus }
        }
        Kirigami.Heading { visible: up.visible; text: "›"; opacity: .62 }
        Kirigami.Heading {
            Layout.fillWidth: true
            elide: Text.ElideRight
            text: pano.window.words !== "" ? pano.window.say("Bulunanlar", "Found") : (pano.window.page ?? pano.window.area).name ?? ""
        }
    }

    List {
        id: list
        anchors { left: top.left; right: top.right; top: top.bottom; bottom: parent.bottom; topMargin: 14 }
        visible: pano.window.page === null || searching
        window: pano.window
        cards: true
        corner: 6
    }
    Item { id: slot; anchors { fill: list; bottomMargin: 8 } }
}
