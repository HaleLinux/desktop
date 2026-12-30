/*
    The paper of a sheet. It lies free on the screen: four round corners, a hairline around it and a
    soft shadow below.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

Item {
    id: paper

    // where it lies on its screen, for the glass
    property point at: Qt.point(0, 0)
    readonly property color edge: Look.over(Look.sheet, Look.hairline)

    RectangularShadow {
        anchors.fill: parent
        radius: Look.round
        blur: 28
        spread: -2
        offset.y: 6
        color: Look.shadow
    }
    Rectangle {
        visible: !Look.glass
        anchors.fill: parent
        color: Look.sheet
        border { width: 1; color: paper.edge }
        radius: Look.round
    }
    Loader {
        anchors.fill: parent
        active: Look.glass
        sourceComponent: Glass {
            radius: Look.round
            at: paper.at
            // words of every size stand on it
            density: Math.max(0.72, Look.density)
        }
    }
}
