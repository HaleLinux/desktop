/*
    The wallpaper: the sky with the great halo, whose ring shows the state of Memo. Instead of the sky
    a picture or a colour can lie there; then the ring appears over it while there is something to show.

    The sky is drawn once into one texture of the size of the screen and only again when the state
    or the mood changes. While Memo works, a thin strip that follows the ring is drawn on top; at
    rest nothing is.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    readonly property string mood: String(configuration.Mood ?? "auto")
    readonly property bool day: mood === "auto" ? Hale.Look.day : mood === "day"
    // false on the lock screen, and when the person wants the ring calm
    readonly property bool inside: configuration.ShowState !== false
    readonly property string phase: inside ? Hale.Session.phase : "idle"

    readonly property string kind: String(configuration.Kind ?? "sky")
    readonly property string picture: String(configuration.Picture ?? "")
    readonly property string tint: String(configuration.Color ?? "")
    // a picture that is gone or broken leaves the sky, not a black screen
    readonly property bool painted: kind === "picture" && picture !== "" && !broken
    readonly property bool coloured: kind === "color" && /^#[0-9a-f]{6}$/i.test(tint)
    property bool broken: false
    onPictureChanged: broken = false
    onKindChanged: broken = false

    readonly property var shown: ({ place: visible && !painted && !coloured ? Screen.name : "", day: day })
    onShownChanged: Hale.Skies.tell(root, shown.place, shown.day)
    Component.onDestruction: Hale.Skies.tell(root, "", day)

    Loader {
        anchors.fill: parent
        sourceComponent: root.painted ? paper : root.coloured ? colour : GraphicsInfo.api === GraphicsInfo.Software ? plain : sky
    }
    Loader {
        anchors.fill: parent
        // The island of ada and the taskbar of pano tell what Memo does, so nothing is drawn over the picture there.
        active: (root.painted || root.coloured) && root.inside && ["line", "tan"].includes(Hale.Look.style)
        sourceComponent: root.dialled ? dial : halo
    }
    Component {
        id: halo
        Halo {
            day: root.day
            phase: root.phase
            ink: !root.coloured ? (root.day ? Hale.Look.dayRing : Hale.Look.nightRing)
                : root.lightness(root.tint) > 0.5 ? Hale.Look.darkInk : Hale.Look.lightInk
        }
    }

    // Where the light of HaleTan is: see the README of brand. A picture is cut to fill the screen.
    Component {
        id: dial
        Dial {
            readonly property real wide: width - Hale.Look.rail
            readonly property real tall: Math.max(height, wide * 9 / 16)
            day: root.day
            phase: root.phase
            centre: Qt.point((Hale.Look.strip.right ? 0 : Hale.Look.rail) + wide / 2, (height - tall) / 2 + tall * 0.418)
            radius: Math.min(tall * 0.278, wide * 0.4)
        }
    }

    // The ring of the day belongs into the light of this one picture, and would cover something in another.
    readonly property bool dialled: painted && Hale.Look.style === "tan" && /\/HaleTan\/?$/.test(String(picture))

    function lightness(color: color): real {
        return 0.3 * color.r + 0.59 * color.g + 0.11 * color.b;
    }

    Component {
        id: paper
        Item {
            Picture {
                id: laid
                // the light of the picture stands in the middle of what the strip leaves free
                x: Hale.Look.strip.right ? 0 : Hale.Look.rail
                width: parent.width - Hale.Look.rail
                height: parent.height
                place: root.picture
                day: root.day
                onLost: root.broken = true
                onFileChanged: Hale.Skies.lay(Screen.name, file)
            }
        }
    }
    Component {
        id: colour
        Rectangle {
            color: root.tint
        }
    }

    Loader {
        // A person can calm the ring and still type on the desktop; the lock screen is another program.
        active: root.inside || Application.name === "plasmashell"
        sourceComponent: Hale.Desk {}
    }

    Component {
        id: sky
        Sky {
            day: root.day
            phase: root.phase
        }
    }
    Component {
        id: plain
        PlainSky {
            day: root.day
        }
    }
}
