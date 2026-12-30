/*
    The strip of `line`: time on the left, the field in the exact middle of the screen, status and the
    stream on the right.
*/
import QtQuick

Item {
    id: level

    required property var strip
    readonly property int corner: strip.corner
    readonly property int narrow: 2 * (corner + 28 + Math.ceil(Math.max(leftCorner.width, rightCorner.width))) + Math.ceil(middle.width)

    Ground {
        anchors.fill: parent
        strip: level.strip
        loose: level.strip.loose
        groups: [leftCorner, middle, rightCorner]
    }

    Corner {
        id: leftCorner
        anchors { left: parent.left; leftMargin: level.corner; top: parent.top }
        strip: level.strip
        widgets: level.strip.places.left
    }
    Corner {
        id: middle
        // in the middle of the screen, whatever stands in the corners
        readonly property real room: (level.strip.compact ? level.strip.area.width : level.width) - 2 * (level.corner + 24 + Math.max(leftCorner.width, rightCorner.width))
        x: Math.round((level.width - width) / 2)
        anchors.top: parent.top
        strip: level.strip
        widgets: level.strip.places.middle
        limit: room
    }
    Corner {
        id: rightCorner
        anchors { right: parent.right; rightMargin: level.corner; top: parent.top }
        strip: level.strip
        widgets: level.strip.places.right
    }
}
