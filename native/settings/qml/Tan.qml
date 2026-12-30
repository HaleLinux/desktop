// Hale's own way: one quiet start page, and everything opens in its place.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

Item {
    id: tan

    required property var window
    readonly property alias slot: slot
    readonly property alias field: field
    readonly property bool start: window.place === "" && window.words === ""
    readonly property real side: Math.max(24, (width - 960) / 2)

    RowLayout {
        id: top
        anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: tan.start ? tan.side : 16; rightMargin: tan.start ? tan.side : 16; topMargin: 12 }
        height: 42
        spacing: 12
        QQC2.ToolButton {
            visible: !tan.start
            text: tan.window.say("Ayarlar", "Settings")
            icon.name: "go-previous"
            display: QQC2.AbstractButton.TextBesideIcon
            Accessible.name: tan.window.say("Ayarların başına dön", "Back to the start of the settings")
            onClicked: { tan.window.words = ""; tan.window.go(""); }
        }
        Kirigami.Heading {
            Layout.fillWidth: true
            visible: !tan.start
            level: 2
            elide: Text.ElideRight
            text: tan.window.words !== "" ? tan.window.say("Bulunanlar", "Found") : (tan.window.page ?? tan.window.area).name ?? ""
        }
        Field {
            id: field
            Layout.fillWidth: tan.start
            Layout.preferredWidth: tan.start ? -1 : 260
            Layout.preferredHeight: tan.start ? 40 : -1
            window: tan.window
            results: list
        }
    }

    QQC2.ScrollView {
        id: home
        anchors { left: parent.left; right: parent.right; top: top.bottom; bottom: parent.bottom; topMargin: 8 }
        visible: tan.start
        contentWidth: availableWidth
        ColumnLayout {
            x: tan.side
            width: home.availableWidth - tan.side * 2
            spacing: 8
            QQC2.Label {
                Layout.topMargin: 8
                text: tan.window.say("Sık değiştirilenler", "Changed most often")
                opacity: .7
            }
            GridLayout {
                Layout.fillWidth: true
                columns: 3
                columnSpacing: 12; rowSpacing: 12
                uniformCellWidths: true
                Repeater {
                    model: Catalogue.often
                    Entry {
                        id: card
                        required property var modelData
                        target: modelData
                        Layout.fillWidth: true
                        implicitHeight: 104
                        corner: 18
                        ground: Qt.alpha(Kirigami.Theme.textColor, .05)
                        padding: 16
                        onClicked: tan.window.go(modelData.id)
                        contentItem: ColumnLayout {
                            spacing: 2
                            Glyph { name: card.target.glyph; ink: Kirigami.Theme.linkColor; implicitWidth: 28; implicitHeight: 28 }
                            Item { Layout.fillHeight: true }
                            QQC2.Label { Layout.fillWidth: true; text: card.target.name; elide: Text.ElideRight; font.weight: Font.DemiBold }
                            QQC2.Label { Layout.fillWidth: true; text: card.target.line; elide: Text.ElideRight; opacity: .68; font: Kirigami.Theme.smallFont }
                        }
                    }
                }
            }
            QQC2.Label {
                Layout.topMargin: 16
                text: tan.window.say("Hepsi", "Everything")
                opacity: .7
            }
            GridLayout {
                Layout.fillWidth: true
                Layout.leftMargin: -10; Layout.rightMargin: -10
                Layout.bottomMargin: 24
                columns: 2
                columnSpacing: 12; rowSpacing: 2
                uniformCellWidths: true
                Repeater {
                    model: Catalogue.areas
                    Entry {
                        required property var modelData
                        target: modelData
                        Layout.fillWidth: true
                        corner: 12
                        onClicked: tan.window.go("area:" + modelData.id)
                    }
                }
            }
        }
    }

    List {
        id: list
        anchors { fill: slot; leftMargin: Math.max(16, (tan.width - 760) / 2); rightMargin: anchors.leftMargin }
        visible: !tan.start && (tan.window.page === null || searching)
        window: tan.window
        corner: 18
    }
    Item {
        id: slot
        anchors { left: parent.left; right: parent.right; top: top.bottom; bottom: parent.bottom; topMargin: 12 }
    }
}
