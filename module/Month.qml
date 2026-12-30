/*
    The date in large type and its month. Left and right turn the pages.
*/
pragma ComponentBehavior: Bound

import QtQuick
import org.kde.kcmutils as KCM

FocusScope {
    id: month

    property date now: new Date()
    // the page that is open, as months since year 0
    property int page: thisPage
    readonly property int thisPage: now.getFullYear() * 12 + now.getMonth()
    readonly property int year: Math.floor(page / 12)
    readonly property int index: page % 12
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7
    readonly property var rows: Format.weeks(year, index, firstDay)
    // beside other things: without the large date
    property bool small: false
    // how high it may become
    property real room: 1000
    // A row grows with large text as far as the screen has room for six of them.
    readonly property int row: small ? Look.type(27) : Math.max(Look.type(22), Math.min(Math.max(34, Look.type(34)),
        Math.floor((room - 56 - title.height - weekday.height - turner.height - names.height - settings.implicitHeight) / 6)))
    signal leave

    implicitHeight: column.implicitHeight

    function home(): void {
        page = Qt.binding(() => thisPage);
    }

    function turn(by: int): void {
        page = Math.max(12, Math.min(9999 * 12, page + by));
    }

    Keys.onEscapePressed: leave()
    Keys.onLeftPressed: turn(-1)
    Keys.onRightPressed: turn(1)
    Keys.onUpPressed: turn(-12)
    Keys.onDownPressed: turn(12)
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            home();
            event.accepted = true;
        } else if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
            turn(event.key === Qt.Key_PageUp ? -1 : 1);
            event.accepted = true;
        }
    }

    Column {
        id: column
        width: parent.width

        Heading {
            id: title
            visible: !month.small
            // the longest months in large type need all of the width
            width: parent.width
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 20
            size: 44
            text: Qt.locale().toString(month.now, Format.dayMonthPattern(Qt.locale().dateFormat(Locale.LongFormat)))
        }
        Copy {
            id: weekday
            visible: !month.small
            topPadding: 2
            color: Look.text3
            text: Qt.locale().toString(month.now, "dddd")
        }

        Item { visible: !month.small; width: 1; height: 26 }

        Item {
            id: turner
            width: parent.width
            height: Math.max(28, Look.type(28))

            Copy {
                anchors.verticalCenter: parent.verticalCenter
                weight: Font.DemiBold
                color: Look.text
                text: Qt.locale().standaloneMonthName(month.index, Locale.LongFormat) + " " + month.year
            }
            Row {
                anchors { right: parent.right; rightMargin: -4; verticalCenter: parent.verticalCenter }
                spacing: 4
                PageTurn { name: "left"; label: Words.earlier; onTriggered: month.turn(-1) }
                PageTurn { name: "right"; label: Words.later; onTriggered: month.turn(1) }
            }
        }

        Item { width: 1; height: 10 }

        Row {
            id: names
            Repeater {
                model: 7
                delegate: Copy {
                    required property int index
                    width: month.width / 7
                    horizontalAlignment: Text.AlignHCenter
                    size: month.small ? 12 : 13
                    color: Look.text3
                    text: Qt.locale().standaloneDayName((month.firstDay + index) % 7, Locale.ShortFormat)
                }
            }
        }

        Item { width: 1; height: 6 }

        // Six rows of room, so the page does not jump between months.
        Item {
            width: parent.width
            height: 6 * month.row

            Column {
                width: parent.width
                Repeater {
                    model: month.rows
                    delegate: Row {
                        id: week
                        required property var modelData
                        Repeater {
                            model: week.modelData
                            delegate: Item {
                                id: day

                                required property int modelData
                                readonly property bool today: modelData === month.now.getDate() && month.page === month.thisPage

                                width: month.width / 7
                                height: month.row

                                Rectangle {
                                    visible: day.today
                                    anchors.centerIn: parent
                                    width: Math.min(day.width, day.height) - 2
                                    height: width
                                    radius: Math.min(Look.soft, height / 2)
                                    color: Look.block
                                }
                                Copy {
                                    anchors.centerIn: parent
                                    visible: day.modelData > 0
                                    size: month.small ? 13 : 15
                                    weight: day.today ? Font.DemiBold : Font.Normal
                                    color: day.today ? Look.blockInk : Look.text2
                                    text: day.modelData
                                }
                            }
                        }
                    }
                }
            }
        }

        Item { visible: !month.small; width: 1; height: 14 }

        Item {
            visible: !month.small
            width: parent.width
            height: settings.implicitHeight

            Push {
                id: settings
                text: Words.clockSettings
                onTriggered: {
                    month.leave();
                    KCM.KCMLauncher.openSystemSettings("kcm_clock");
                }
            }
            Push {
                anchors.right: parent.right
                visible: month.page !== month.thisPage
                text: Words.toToday
                onTriggered: month.home()
            }
        }
    }
}
