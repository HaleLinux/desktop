// The place of the open page, and below it the buttons for saving where a page needs them.
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

Item {
    id: stage

    required property var window
    readonly property var module: Host.module

    Item {
        id: spot
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: bar.top }
        function put() {
            const at = mapToItem(null, 0, 0);
            Host.place(stage.visible ? Qt.rect(at.x, at.y, width, height) : Qt.rect(0, 0, 0, 0));
        }
        onWidthChanged: Qt.callLater(put)
        onHeightChanged: Qt.callLater(put)
        Connections {
            target: stage
            function onVisibleChanged() { Qt.callLater(spot.put); }
            function onParentChanged() { Qt.callLater(spot.put); }
        }
        Connections { target: Host; function onPageChanged() { Qt.callLater(spot.put); } }
    }

    Item {
        id: bar
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        visible: stage.module !== null && (Host.needsApply || Host.hasDefaults)
        height: visible ? buttons.implicitHeight + Kirigami.Units.largeSpacing * 2 : 0
        Kirigami.Separator { anchors { left: parent.left; right: parent.right; top: parent.top } }
        RowLayout {
            id: buttons
            anchors { fill: parent; margins: Kirigami.Units.largeSpacing }
            spacing: Kirigami.Units.smallSpacing
            QQC2.Button {
                visible: Host.hasDefaults
                enabled: !(stage.module?.representsDefaults ?? true)
                text: stage.window.say("Varsayılanlara dön", "Use the defaults")
                onClicked: Host.defaults()
            }
            Item { Layout.fillWidth: true }
            QQC2.Button {
                visible: Host.needsApply
                enabled: stage.module?.needsSave ?? false
                text: stage.window.say("Geri al", "Undo")
                onClicked: Host.reset()
            }
            QQC2.Button {
                visible: Host.needsApply
                enabled: stage.module?.needsSave ?? false
                highlighted: enabled
                text: stage.window.say("Uygula", "Apply")
                onClicked: Host.apply()
            }
        }
    }
}
