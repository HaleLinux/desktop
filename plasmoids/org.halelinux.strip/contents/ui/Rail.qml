/*
    The strip of `tan`, on the side of the screen: the field, what one works on and the applications, and
    at the foot what one looks at in passing. On small screens it is narrow and shows drawings only.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale

Item {
    id: rail

    required property var strip
    readonly property int side: Hale.Look.slim ? 10 : 16
    readonly property var below: strip.places.right
    readonly property var words: below.filter(one => ["org.halelinux.panel", "org.halelinux.flow"].includes(one.pluginName))
    readonly property var rest: below.filter(one => !words.includes(one))

    Rectangle {
        anchors.fill: parent
        color: Hale.Look.sky
        opacity: Math.max(Hale.Look.density, Hale.Look.strip.opacity)
    }
    Rectangle {
        width: 1
        height: parent.height
        x: Hale.Look.strip.right ? 0 : parent.width - 1
        color: Hale.Look.hairline
    }

    Item {
        anchors { left: parent.left; right: parent.right; top: parent.top; bottom: foot.top; margins: rail.side; bottomMargin: 12 }
        Repeater {
            model: rail.strip.places.left
            delegate: Place {
                strip: rail.strip
                upright: true
                limit: parent?.height ?? 0
            }
        }
    }

    Column {
        id: foot
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: rail.side }
        spacing: Hale.Look.slim ? 6 : 10

        Grid {
            width: parent.width
            columns: Hale.Look.slim ? 1 : 2
            spacing: 8
            Repeater {
                model: rail.words
                delegate: Item {
                    id: half
                    required property var modelData
                    width: Hale.Look.slim ? foot.width : (foot.width - 8) / 2
                    height: 40
                    Place {
                        strip: rail.strip
                        modelData: half.modelData
                        upright: true
                        limit: half.height
                    }
                }
            }
        }
        Rectangle {
            width: parent.width
            height: 1
            color: Hale.Look.hairline
        }
        Repeater {
            model: rail.rest
            delegate: Place {
                strip: rail.strip
                upright: true
            }
        }
    }
}
