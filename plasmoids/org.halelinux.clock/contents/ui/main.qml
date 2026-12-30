/*
    The time in the left corner. A click opens the month.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale
import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property Hale.Sheet sheet: null
    // the strip on the screen, from the strip
    property rect bar
    property date now: new Date()

    preferredRepresentation: fullRepresentation

    function toggle(): void {
        if (!sheet) {
            sheet = paper.createObject(root) as Hale.Sheet;
        }
        sheet.toggle();
    }

    Plasmoid.onActivated: toggle()

    // Plasma says when a minute begins. The time itself comes from here: while the time zone of the
    // system is unknown, Plasma's own is a second late, and so a whole minute on the strip.
    PlasmaClock.Clock {
        onTimeChanged: root.now = new Date()
        onTimeZoneChanged: {
            Date.timeZoneUpdated();
            root.now = new Date();
        }
    }

    readonly property var parts: Hale.Format.clockParts(now, Hale.Look.strip.clock, Qt.locale())

    fullRepresentation: Hale.Front {
        component: Hale.Look.plain || Hale.Look.style === "ada" ? word : face
        Component {
            id: word
            Hale.Word {
                Accessible.name: Hale.Words.clock + ", " + text
                weight: Hale.Look.plain ? Font.Medium : Font.DemiBold
                tip: Hale.Words.calendar
                text: Hale.Look.plain ? Hale.Format.clock(root.now, Hale.Look.strip.clock, Hale.Look.strip.date, Qt.locale())
                    : (Hale.Look.strip.date ? root.parts.date + "   " : "") + root.parts.time
                open: root.sheet?.wanted ?? false
                onTriggered: root.toggle()
            }
        }
        Component {
            id: face
            Face {
                parts: root.parts
                open: root.sheet?.wanted ?? false
                onTriggered: root.toggle()
            }
        }
    }

    Component {
        id: paper
        Hale.Sheet {
            stand: Hale.Look.plain ? Hale.Sheet.Stand.Left : Hale.Sheet.Stand.Right
            low: true
            area: Plasmoid.containment.screenGeometry
            bar: root.bar
            id: standing
            readonly property int side: 24
            paperWidth: Math.min(area.width, 2 * side + Math.max(308, Hale.Look.type(308)))
            paperHeight: Math.round(month.implicitHeight) + 2 * side
            onOpened: {
                month.home();
                month.forceActiveFocus();
            }

            Hale.Month {
                id: month
                anchors { left: parent.left; leftMargin: standing.side; right: parent.right; rightMargin: standing.side; top: parent.top; topMargin: standing.side }
                now: root.now
                room: standing.tallest - 64
                onLeave: standing.close()
            }
        }
    }
}
