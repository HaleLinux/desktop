// A list on the left with the pages people look for, the open page on a round ground on the right.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

Item {
    id: ada

    required property var window
    readonly property alias slot: slot
    readonly property alias field: field
    // the row that is marked: the page, or its area where the list does not have the page itself
    readonly property string current: window.words !== "" ? "" : window.page?.main && window.page.name !== window.area.name ? window.page.id : "area:" + window.area.id

    ColumnLayout {
        id: left
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 12 }
        width: Math.max(220, Math.min(270, parent.width * .27))
        spacing: 8
        Field { id: field; Layout.fillWidth: true; window: ada.window; results: list }
        QQC2.ScrollView {
            id: side
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
            ColumnLayout {
                width: side.availableWidth
                spacing: 1
                Person { Layout.fillWidth: true; window: ada.window; corner: 10 }
                Repeater {
                    model: Catalogue.areas
                    ColumnLayout {
                        id: group
                        required property var modelData
                        // the area itself first, where it holds more than the rows below it
                        readonly property var rows: {
                            const main = modelData.pages.filter(page => page.main);
                            const all = Object.assign({}, modelData, {id: "area:" + modelData.id});
                            return main.length === modelData.pages.length ? main : [all].concat(main.filter(page => page.name !== all.name));
                        }
                        Layout.fillWidth: true
                        Layout.topMargin: 10
                        spacing: 1
                        Repeater {
                            model: group.rows
                            Entry {
                                required property var modelData
                                target: modelData
                                Layout.fillWidth: true
                                explained: false
                                tile: true
                                chosen: ada.current === modelData.id
                                onClicked: ada.window.go(modelData.id)
                            }
                        }
                    }
                }
                Item { implicitHeight: 8 }
            }
        }
    }

    RowLayout {
        id: top
        anchors { left: left.right; right: parent.right; top: parent.top; margins: 12; leftMargin: 16 }
        height: field.height
        spacing: 2
        QQC2.ToolButton {
            enabled: ada.window.canGoBack || ada.window.words !== ""
            icon.name: "go-previous"
            Accessible.name: ada.window.say("Geri", "Back")
            onClicked: ada.window.back()
        }
        QQC2.ToolButton {
            enabled: ada.window.ahead.length > 0
            icon.name: "go-next"
            Accessible.name: ada.window.say("İleri", "Forward")
            onClicked: ada.window.forward()
        }
        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.leftMargin: 8
            level: 2
            elide: Text.ElideRight
            text: ada.window.words !== "" ? ada.window.say("Bulunanlar", "Found") : (ada.window.page ?? ada.window.area).name ?? ""
        }
    }

    List {
        id: list
        anchors { left: top.left; right: top.right; top: top.bottom; bottom: parent.bottom; topMargin: 12 }
        visible: ada.window.page === null || searching
        window: ada.window
        tile: true
        corner: 14
    }
    Rectangle {
        anchors { fill: list; bottomMargin: 12 }
        visible: !list.visible
        radius: 14
        color: "transparent"
        border { width: 1; color: Qt.alpha(Kirigami.Theme.textColor, .14) }
        Item { id: slot; anchors { fill: parent; margins: 6 } }
    }
}
