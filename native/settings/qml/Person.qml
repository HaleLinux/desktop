// Whose computer this is. Leads to the page with the name, the picture and the password.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as Addons
import org.halelinux.settings.native

Entry {
    id: person
    required property var window
    target: ({name: Look.person, line: window.say("Ad, resim, şifre", "Name, picture, password"), glyph: "person-round", colour: "blue"})
    onClicked: window.go("kcm_users")
    contentItem: RowLayout {
        spacing: 12
        Addons.Avatar {
            implicitWidth: 42; implicitHeight: 42
            name: Look.person
            source: Look.picture
        }
        ColumnLayout {
            spacing: 0
            QQC2.Label { Layout.fillWidth: true; text: person.target.name; elide: Text.ElideRight; font.weight: Font.DemiBold }
            QQC2.Label { Layout.fillWidth: true; text: person.target.line; elide: Text.ElideRight; opacity: .68; font: Kirigami.Theme.smallFont }
        }
    }
}
