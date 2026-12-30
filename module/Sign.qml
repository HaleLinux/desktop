/*
    The sign of Hale: the ring over its horizon. The ring shows the state of Memo as everywhere.
*/
import QtQuick

Item {
    id: sign

    property real size: 24
    property color color: Look.ring
    property string phase: Session.phase
    readonly property real thick: Math.max(1.6, size / 11)

    implicitWidth: size
    implicitHeight: size

    Ring {
        x: (sign.size - size) / 2
        y: 0
        size: Math.round(sign.size * 0.78)
        stroke: sign.thick
        phase: sign.phase
        color: sign.color
    }
    Rectangle {
        y: Math.round(sign.size * 0.86)
        width: sign.size
        height: sign.thick
        radius: height / 2
        color: sign.color
    }
}
