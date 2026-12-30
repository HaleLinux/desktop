/*
    What somebody is working on, each with its own windows: the virtual desktops of KWin. Plasma can
    list them; adding, leaving and closing one goes through KWin itself.
*/
pragma Singleton

import QtQuick
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

Item {
    id: works

    readonly property var ids: Array.from(info.desktopIds)
    readonly property var names: Array.from(info.desktopNames)
    readonly property var current: info.currentDesktop
    readonly property bool several: ids.length > 1

    // The name of one, "" while nobody gave it any: KWin numbers them.
    function named(index: int): string {
        const name = String(names[index] ?? "");
        return /^(Desktop|Masaüstü|Arbeitsfläche|Bureau|Virtual Desktop|Sanal Masaüstü)?\s*\d*$/i.test(name) ? "" : name;
    }

    function go(id: var): void {
        const message = { service: "org.kde.KWin", path: "/VirtualDesktopManager", iface: "org.freedesktop.DBus.Properties", member: "Set",
            signature: "(ssv)", arguments: [new DBus.string("org.kde.KWin.VirtualDesktopManager"), new DBus.string("current"),
                new DBus.variant(new DBus.string(String(id)))] };
        DBus.SessionBus.asyncCall(message, () => {}, () => {});
    }

    // The new one comes behind the others, and one goes there at once.
    function add(): void {
        awaited = true;
        call("createDesktop", "(us)", [new DBus.uint32(ids.length), new DBus.string(Words.newWork)]);
    }
    property bool awaited: false
    onIdsChanged: if (awaited && ids.length > 0) {
        awaited = false;
        go(ids[ids.length - 1]);
    }

    // Its windows go to the one before.
    function remove(id: var): void {
        if (several) {
            call("removeDesktop", "(s)", [new DBus.string(String(id))]);
        }
    }

    function call(member: string, signature: string, args: var): void {
        DBus.SessionBus.asyncCall({ service: "org.kde.KWin", path: "/VirtualDesktopManager", iface: "org.kde.KWin.VirtualDesktopManager",
            member: member, signature: signature, arguments: args }, () => {}, () => awaited = false);
    }

    TaskManager.VirtualDesktopInfo {
        id: info
    }
}
