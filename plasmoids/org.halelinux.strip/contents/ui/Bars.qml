/*
    The bar of `ada` at the top and the taskbar of `pano` at the bottom: the field with what belongs to
    it from the left, everything else from the right.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale

Item {
    id: bars

    required property var strip
    readonly property bool bar: Hale.Look.style === "ada"

    Hale.Glass {
        anchors { fill: parent; margins: bars.bar ? 0 : -1; topMargin: 0; bottomMargin: bars.bar ? 0 : -1 }
        at: Qt.point(bars.strip.bar.x - bars.strip.area.x, bars.strip.bar.y - bars.strip.area.y)
        tint: Hale.Look.sky
        density: Math.max(0.42, Hale.Look.strip.opacity)
        outlined: false
    }
    Rectangle {
        width: parent.width
        height: 1
        y: Hale.Look.above ? parent.height - 1 : 0
        color: Hale.Look.hairline
        visible: !bars.bar
    }

    Corner {
        // the start button reaches into the corner of the screen, where one hits it without aiming
        anchors { left: parent.left; leftMargin: bars.bar ? 8 : 0; top: parent.top }
        strip: bars.strip
        widgets: bars.strip.places.left
        limit: bars.width - ends.width - 24
    }
    Corner {
        id: ends
        anchors { right: parent.right; rightMargin: 8; top: parent.top }
        spacing: bars.bar ? 0 : 4
        strip: bars.strip
        widgets: bars.strip.places.right
    }
    Loader {
        anchors.centerIn: parent
        active: bars.bar
        sourceComponent: Island {
            strip: bars.strip
        }
    }
}
