/*
    A row of widgets, each as wide as it wants to be, all with their middle on one line.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.plasmoid

Row {
    id: corner

    required property ContainmentItem strip
    property var widgets: []
    // the most a widget may take, 0 for no limit
    property real limit: 0

    height: parent.height
    spacing: 4

    Repeater {
        model: corner.widgets
        delegate: Place {
            strip: corner.strip
            limit: corner.limit
            tall: corner.height
        }
    }
}
