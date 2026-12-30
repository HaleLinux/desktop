/*
    The row below the lists: settings, and what one does with the computer as a whole at the right end.
*/
import QtQuick
import org.halelinux.desktop as Hale
import org.kde.coreaddons as KCoreAddons
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.sessions as Sessions

Item {
    id: doors

    required property Cursor cursor
    required property Library library
    signal leave

    implicitHeight: row.height
    // settings and the rest must not touch, whatever the typeface
    implicitWidth: row.width + 24 + ends.width

    KCoreAddons.KUser {
        id: person
    }
    Sessions.SessionManagement {
        id: session
    }

    component Way: Hale.Push {
        required property Cursor cursor
        readonly property bool markable: true
        solid: false
        pad: 8
        activeFocusOnTab: false
        marked: cursor.at === this
        // a start menu has a person on the left and drawings on the right
        bare: Hale.Look.style === "pano"
    }

    Row {
        id: row
        spacing: 8
        Item {
            visible: Hale.Look.style === "pano" && person.fullName !== ""
            width: 32 + 10 + whose.width + 8
            height: 36
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                radius: 16
                color: Hale.Look.block
                Hale.Copy {
                    anchors.centerIn: parent
                    size: 14
                    weight: Font.Bold
                    color: Hale.Look.blockInk
                    text: person.fullName.charAt(0).toUpperCase()
                }
                // the picture that was chosen while installing; without one the letter stays
                Kirigami.ShadowedImage {
                    anchors.fill: parent
                    visible: status === Image.Ready
                    source: person.faceIconUrl
                    sourceSize: Qt.size(96, 96)
                    fillMode: Image.PreserveAspectCrop
                    radius: width / 2
                    color: "transparent"
                }
            }
            Hale.Copy {
                id: whose
                x: 42
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 160)
                elide: Text.ElideRight
                size: 15
                weight: Font.Medium
                color: Hale.Look.text
                text: person.fullName
            }
        }
        Way {
            cursor: doors.cursor
            drawing: "sliders"
            text: Hale.Words.settings
            onTriggered: {
                doors.leave();
                if (doors.library.settings.count === 0 || !doors.library.settings.trigger(0, "", null)) {
                    KCM.KCMLauncher.openSystemSettings("kcm_landingpage");
                }
            }
        }
    }
    Row {
        id: ends
        anchors.right: parent.right
        Way {
            cursor: doors.cursor
            visible: session.canLock
            drawing: "lock"
            text: Hale.Words.lock
            onTriggered: {
                doors.leave();
                session.lock();
            }
        }
        Way {
            cursor: doors.cursor
            visible: session.canSuspend
            drawing: "moon"
            text: Hale.Words.sleep
            onTriggered: {
                doors.leave();
                session.suspend();
            }
        }
        Way {
            cursor: doors.cursor
            visible: session.canLogout
            drawing: "leave"
            text: Hale.Words.logOut
            onTriggered: {
                doors.leave();
                session.requestLogout();
            }
        }
        Way {
            cursor: doors.cursor
            visible: session.canReboot
            drawing: "restart"
            text: Hale.Words.restart
            onTriggered: {
                doors.leave();
                session.requestReboot();
            }
        }
        Way {
            cursor: doors.cursor
            visible: session.canShutdown
            drawing: "power"
            text: Hale.Words.shutDown
            onTriggered: {
                doors.leave();
                session.requestShutdown();
            }
        }
    }
}
