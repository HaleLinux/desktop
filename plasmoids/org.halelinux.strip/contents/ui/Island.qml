/*
    The island in the middle of the bar: a small dark place that grows for a moment when something begins,
    stays grown while Memo waits for an answer, and grows below the pointer. It shows Memo's work first, then
    what is playing.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.halelinux.desktop as Hale
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris

Item {
    id: island

    required property var strip
    readonly property var player: media.currentPlayer
    readonly property bool song: player !== null && String(player.track ?? "") !== "" && player.playbackStatus !== Mpris.PlaybackStatus.Stopped
    readonly property bool playing: song && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string phase: Hale.Session.phase
    readonly property bool asking: phase === "waiting" || Hale.Session.pending > 0
    readonly property bool working: phase === "working" || phase === "failed" || asking
    readonly property bool telling: working || song
    readonly property string track: song ? String(player.track) + String(player.artist ?? "") : ""

    readonly property bool grown: telling && (asking || moment.running || hold.running || near.hovered || (big.item?.hovered ?? false))
    // The window is there from the moment it begins to grow until it is small again.
    property bool away: false
    onGrownChanged: if (grown) {
        away = true;
    }
    onPhaseChanged: if (working) {
        moment.restart();
    }
    onTrackChanged: if (playing && !working) {
        moment.restart();
    }

    width: small.width
    height: Hale.Look.stripHeight

    Mpris.Mpris2Model {
        id: media
    }
    Timer {
        id: moment
        interval: 5000
    }
    // the pointer may slip off for a moment
    Timer {
        id: hold
        interval: 400
    }

    component Cover: Rectangle {
        radius: height * 0.24
        color: Hale.Look.faint(Hale.Look.lightInk, 0.14)
        clip: true
        Image {
            id: art
            anchors.fill: parent
            source: island.song ? island.player.artUrl ?? "" : ""
            sourceSize: Qt.size(120, 120)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Hale.Glyph {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            size: parent.height * 0.6
            color: Hale.Look.lightInk
            name: "music"
        }
    }
    component Waves: Row {
        id: waves
        property bool moves: false
        property int step: 0
        height: 22
        spacing: 3
        Repeater {
            model: 6
            delegate: Rectangle {
                required property int index
                anchors.verticalCenter: parent.verticalCenter
                width: 3
                radius: 1.5
                height: 6 + 16 * Math.abs(Math.sin(index * 1.3 + waves.step * 0.9))
                color: Hale.Look.accent
            }
        }
        // four times a second is enough to look alive
        Timer {
            interval: 250
            repeat: true
            running: waves.moves && waves.visible && !Hale.Look.still
            onTriggered: waves.step += 1
        }
    }

    // at rest, on the bar
    Rectangle {
        id: small
        anchors.centerIn: parent
        width: island.telling ? 132 : 96
        height: Math.min(28, Hale.Look.placeHeight)
        radius: height / 2
        color: Hale.Look.darkGround
        opacity: big.active && (big.item?.growth ?? 0) > 0 ? 0 : 1
        Accessible.role: Accessible.StaticText
        Accessible.name: island.working ? "Memo: " + Hale.Session.word : island.song ? Hale.Words.playing + ", " + island.player.track : ""
        Accessible.ignored: !island.telling
        Behavior on width {
            enabled: !Hale.Look.still
            NumberAnimation { duration: Hale.Look.normal; easing.type: Easing.OutCubic }
        }
        Cover {
            visible: island.song && !island.working
            x: 5
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
        }
        Waves {
            visible: island.song && !island.working
            scale: 0.6
            anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter }
        }
        Hale.Ring {
            visible: island.working
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            stroke: 1.75
            color: Hale.Look.darkAccent
            phase: island.asking ? "waiting" : island.phase
        }
        Hale.Copy {
            visible: island.working
            anchors { left: parent.left; leftMargin: 31; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            elide: Text.ElideRight
            onStrip: true
            size: 13
            weight: Font.Medium
            color: Hale.Look.lightInk
            text: Hale.Session.word
            Accessible.ignored: true
        }
        HoverHandler {
            id: near
            enabled: island.telling
            onHoveredChanged: if (!hovered) {
                hold.restart();
            }
        }
    }

    // It leaves the bar, so grown it is a window of its own.
    Loader {
        id: big
        active: island.away
        sourceComponent: PlasmaCore.Dialog {
            id: sheet
            property alias growth: form.growth
            readonly property bool hovered: over.hovered
            readonly property rect area: island.strip.area

            type: PlasmaCore.Dialog.Notification
            flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus
            location: PlasmaCore.Types.Floating
            backgroundHints: PlasmaCore.Dialog.NoBackground
            color: "transparent"
            hideOnWindowDeactivate: false
            visible: true
            x: Math.round(area.x + (area.width - width) / 2)
            y: area.y + seat.push
            onFrameSwapped: if (!seat.sat) {
                seat.sat = true;
                seat.begin();
            }

            mainItem: Item {
                id: board
                width: 400
                height: 92

                Hale.Seat {
                    id: seat
                    property bool sat: false
                }
                Rectangle {
                    id: form
                    property real growth: 0
                    readonly property bool wanted: island.grown
                    onGrowthChanged: if (growth <= 0 && !wanted) {
                        Qt.callLater(() => island.away = island.grown);
                    }
                    onWantedChanged: growth = wanted ? 1 : 0
                    Component.onCompleted: growth = wanted ? 1 : 0
                    Behavior on growth {
                        enabled: !Hale.Look.still
                        NumberAnimation { duration: Hale.Look.normal * 1.3; easing.type: Easing.OutBack; easing.overshoot: 0.9 }
                    }
                    readonly property real part: Math.max(0, growth)
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 6
                    width: small.width + (380 - small.width) * part
                    height: small.height + (76 - small.height) * part
                    radius: Math.min(height / 2, 34)
                    color: Hale.Look.darkGround
                    border { width: 1; color: Hale.Look.faint(Hale.Look.lightInk, 0.14) }
                    clip: true
                    HoverHandler {
                        id: over
                        onHoveredChanged: if (!hovered) {
                            hold.restart();
                        }
                    }

                    Item {
                        width: 380
                        height: 76
                        anchors.centerIn: parent
                        opacity: Math.max(0, Math.min(1, form.growth * 2 - 1))

                        Cover {
                            id: cover
                            visible: !island.working
                            x: 12
                            y: 12
                            width: 52
                            height: 52
                        }
                        Hale.Sign {
                            visible: island.working
                            x: 22
                            anchors.verticalCenter: parent.verticalCenter
                            size: 32
                            color: Hale.Look.darkAccent
                            phase: island.asking ? "waiting" : island.phase
                        }
                        Column {
                            anchors { left: parent.left; leftMargin: 78; right: ends.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                            spacing: 2
                            Hale.Copy {
                                width: parent.width
                                elide: Text.ElideRight
                                size: 15
                                weight: Font.Bold
                                color: Hale.Look.lightInk
                                text: island.working ? Hale.Session.word : island.song ? island.player.track : ""
                            }
                            Hale.Copy {
                                width: parent.width
                                visible: text !== ""
                                elide: Text.ElideRight
                                size: 13
                                color: Hale.Look.faint(Hale.Look.lightInk, 0.72)
                                text: island.working ? Hale.Session.detail : island.song ? String(island.player.artist ?? "") : ""
                            }
                        }
                        Row {
                            id: ends
                            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                            spacing: 14
                            Waves {
                                visible: !island.working
                                anchors.verticalCenter: parent.verticalCenter
                                moves: island.playing && form.growth > 0
                            }
                            Rectangle {
                                id: deed
                                readonly property string word: island.working ? Hale.Words.show : island.playing ? Hale.Words.pause : Hale.Words.play
                                width: island.working ? Math.ceil(show.implicitWidth) + 28 : 44
                                height: island.working ? 38 : 44
                                radius: height / 2
                                color: island.working ? Hale.Look.darkAccent : Hale.Look.faint(Hale.Look.lightInk, push.containsMouse ? 0.26 : 0.18)
                                Accessible.role: Accessible.Button
                                Accessible.name: word
                                Accessible.onPressAction: go()
                                function go(): void {
                                    if (!island.working) {
                                        island.player.PlayPause();
                                    } else if (Hale.Session.pending > 0) {
                                        Hale.Session.openApproval();
                                    } else {
                                        Hale.Fronts.at(island.Screen.name)?.toggle();
                                    }
                                }
                                Hale.Copy {
                                    id: show
                                    visible: island.working
                                    anchors.centerIn: parent
                                    size: 14
                                    weight: Font.Bold
                                    color: Hale.Look.darkGround
                                    text: deed.word
                                    Accessible.ignored: true
                                }
                                Hale.Glyph {
                                    visible: !island.working
                                    anchors.centerIn: parent
                                    size: 22
                                    color: Hale.Look.lightInk
                                    name: island.playing ? "pause" : "play"
                                }
                                MouseArea {
                                    id: push
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: deed.go()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
