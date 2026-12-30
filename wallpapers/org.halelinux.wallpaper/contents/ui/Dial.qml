/*
    The day as a ring in the sky of `tan`: midnight at the bottom, noon at the top, filled as far as the day
    has come. Inside it the time and the date, and what Memo is doing while it does something.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import org.halelinux.desktop as Hale
import org.kde.plasma.clock as PlasmaClock

Item {
    id: dial

    property bool day: false
    property string phase: "idle"
    // the middle of the light in the picture, and the ring around it
    property point centre
    property real radius

    property date now: new Date()
    readonly property real hours: now.getHours() + now.getMinutes() / 60
    readonly property var parts: Hale.Format.clockParts(now, Hale.Look.strip.clock, Qt.locale())
    readonly property real thick: Math.max(8, radius * 0.056)
    // on the light of the sky, which has the mood of the picture and not that of the windows
    readonly property color ink: day ? Hale.Look.darkInk : Hale.Look.lightInk
    readonly property color first: day ? Qt.tint(Hale.Look.lightInk, Hale.Look.faint(Hale.Look.dayRing, 0.62)) : Hale.Look.ring
    readonly property color last: day ? Hale.Look.dayRing : Hale.Look.red
    readonly property bool telling: ["working", "waiting", "failed"].includes(phase)

    function at(hour: real, far: real): point {
        const angle = hour / 24 * 2 * Math.PI;
        return Qt.point(centre.x - far * Math.sin(angle), centre.y + far * Math.cos(angle));
    }

    function between(part: real): color {
        const mix = (from, to) => from + (to - from) * part;
        return Qt.rgba(mix(first.r, last.r), mix(first.g, last.g), mix(first.b, last.b), mix(first.a, last.a));
    }

    PlasmaClock.Clock {
        onTimeChanged: dial.now = new Date()
        onTimeZoneChanged: {
            Date.timeZoneUpdated();
            dial.now = new Date();
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: dial.day ? Hale.Look.faint(Hale.Look.lightInk, 0.55) : Hale.Look.faint(dial.first, 0.22)
            strokeWidth: dial.thick
            fillColor: "transparent"
            PathAngleArc { centerX: dial.centre.x; centerY: dial.centre.y; radiusX: dial.radius; radiusY: dial.radius; startAngle: 0; sweepAngle: 360 }
        }
    }
    // A line cannot change its colour on the way, so it is made of short ones.
    Repeater {
        model: 48
        delegate: Shape {
            id: piece
            required property int index
            readonly property real from: index / 2
            readonly property real to: Math.min(dial.hours, from + 0.52)
            anchors.fill: parent
            visible: to > from
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: dial.between(piece.index / 47)
                strokeWidth: dial.thick
                fillColor: "transparent"
                capStyle: piece.index === 0 ? ShapePath.RoundCap : ShapePath.FlatCap
                PathAngleArc { centerX: dial.centre.x; centerY: dial.centre.y; radiusX: dial.radius; radiusY: dial.radius; startAngle: 90 + piece.from * 15; sweepAngle: Math.max(0, piece.to - piece.from) * 15 }
            }
        }
    }
    // the hours
    Repeater {
        model: 24
        delegate: Rectangle {
            required property int index
            readonly property real long: index % 6 === 0 ? dial.radius * 0.056 : dial.radius * 0.028
            readonly property point place: dial.at(index, dial.radius * 0.92 - long / 2)
            x: place.x - width / 2
            y: place.y - height / 2
            width: 2
            height: long
            radius: 1
            rotation: index * 15
            color: Hale.Look.faint(dial.ink, 0.5)
        }
    }
    // now
    Rectangle {
        readonly property point place: dial.at(dial.hours, dial.radius)
        x: place.x - width / 2
        y: place.y - height / 2
        width: dial.thick * 2.4
        height: width
        radius: width / 2
        color: Hale.Look.lightInk
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.47
            height: width
            radius: width / 2
            color: dial.day ? Hale.Look.dayRing : Hale.Look.red
        }
    }

    Column {
        x: Math.round(dial.centre.x - width / 2)
        y: Math.round(dial.centre.y - time.height * 0.86)
        width: dial.radius * 1.62
        spacing: dial.radius * 0.03

        Hale.Heading {
            id: time
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 24
            size: 60
            font.pixelSize: Math.round(dial.radius * 0.5)
            font.weight: Font.DemiBold
            font.letterSpacing: -dial.radius * 0.018
            color: dial.ink
            // "PM" is small, so that the hour keeps its size
            textFormat: Text.StyledText
            text: dial.parts.time.replace(/\s*([^\d\s:.]+)\s*$/, '<font size="1"> $1</font>')
        }
        Hale.Copy {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.pixelSize: Math.round(Math.max(15, dial.radius * 0.084))
            weight: Font.DemiBold
            color: dial.ink
            text: Qt.locale().toString(dial.now, Hale.Format.dayPattern(Qt.locale().dateFormat(Locale.LongFormat)))
        }
        Item {
            width: parent.width
            height: Math.max(40, told.implicitHeight + 18)
            opacity: dial.telling ? 1 : 0
            Behavior on opacity {
                enabled: !Hale.Look.still
                NumberAnimation { duration: Hale.Look.normal }
            }
            Rectangle {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 8 }
                width: 16 + 18 + 10 + told.width + 18
                height: parent.height
                radius: height / 2
                color: Hale.Look.faint(Hale.Look.sky, 0.86)
                Hale.Ring {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    size: 18
                    stroke: 1.75
                    phase: dial.phase
                }
                Hale.Copy {
                    id: told
                    x: 44
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, dial.radius * 1.2)
                    elide: Text.ElideRight
                    size: 15
                    weight: Font.DemiBold
                    color: Hale.Look.text
                    text: Hale.Session.word + (Hale.Session.detail !== "" ? ": " + Hale.Session.detail : "")
                }
            }
        }
    }
}
