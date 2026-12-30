/*
    What the parts of the desktop on one screen know of each other. The dock shows the applications
    of the field and opens it, although Plasma keeps both apart.
*/
pragma Singleton

import QtQuick

QtObject {
    id: fronts

    // { from, place, tasks, toggle }
    property var all: []

    function tell(from: QtObject, place: string, tasks: var, toggle: var): void {
        const others = all.filter(one => one.from !== from);
        all = place === "" ? others : others.concat([{ from: from, place: place, tasks: tasks, toggle: toggle }]);
    }

    // that of this screen, or another one while this screen has none
    function at(place: string): var {
        return all.find(one => one.place === place) ?? all[0] ?? null;
    }
}
