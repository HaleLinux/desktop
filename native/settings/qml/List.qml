// The pages of an area, or what a search has found.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

QQC2.ScrollView {
    id: list

    required property var window
    property bool cards: false // each on its own ground, or all together on one
    property bool tile: false
    property real corner: 12
    readonly property bool searching: window.words !== ""
    readonly property var pages: searching ? Catalogue.find(window.words) : window.area.pages ?? []

    function openFirst() {
        if (searching && pages.length > 0) {
            window.go(pages[0].id);
        }
    }

    contentWidth: availableWidth
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    ColumnLayout {
        width: list.availableWidth
        spacing: 0
        QQC2.Label {
            Layout.margins: 12
            Layout.fillWidth: true
            visible: list.searching && list.pages.length === 0
            wrapMode: Text.Wrap
            text: list.window.say("“%1” için bir şey yok. Başka bir sözcük dene.", "Nothing for “%1”. Try another word.").arg(list.window.words)
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: rows.implicitHeight
            radius: list.corner
            color: list.cards ? "transparent" : Qt.alpha(Kirigami.Theme.textColor, .05)
            ColumnLayout {
                id: rows
                width: parent.width
                spacing: list.cards ? 6 : 0
                Repeater {
                    model: list.pages
                    Entry {
                        required property var modelData
                        required property int index
                        target: modelData
                        Layout.fillWidth: true
                        leads: true
                        tile: list.tile
                        corner: list.corner
                        leftPadding: 14; rightPadding: 14
                        ground: list.cards ? Qt.alpha(Kirigami.Theme.textColor, .05) : "transparent"
                        onClicked: list.window.go(modelData.id)
                        Kirigami.Separator {
                            visible: !list.cards && parent.index > 0
                            opacity: .6
                            x: 54; width: parent.width - x - 14
                        }
                    }
                }
            }
        }
        Item { implicitHeight: 16 }
    }
}
