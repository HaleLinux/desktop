/*
    What a widget shows on the strip, when that is another thing on every desktop. The strip asks how
    much room it wants, and that is what the one that is there wants.
*/
import QtQuick
import QtQuick.Layouts

Item {
    id: front

    property alias component: loader.sourceComponent
    readonly property alias item: loader.item
    readonly property Item shown: loader.item as Item

    Layout.minimumWidth: shown?.Layout.minimumWidth ?? 1
    Layout.preferredWidth: shown?.Layout.preferredWidth ?? 1
    Layout.preferredHeight: shown?.Layout.preferredHeight ?? 1
    implicitWidth: shown?.implicitWidth ?? 1
    implicitHeight: shown?.implicitHeight ?? 1

    Loader {
        id: loader
        anchors.fill: parent
    }
}
