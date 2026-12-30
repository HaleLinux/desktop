/*
    Which screens show the living sky, and of which time of day. The wallpaper says it and the strip
    asks: only on such a sky its words stand without a ground. Plasma announces a new wallpaper only
    when its own settings changed it, not when a design did.
*/
pragma Singleton

import QtQuick

QtObject {
    id: heaven

    property var skies: []
    // the picture that lies on a screen instead, by the name of the screen
    property var pictures: ({})

    function lay(place: string, file: url): void {
        if (place !== "" && String(pictures[place] ?? "") !== String(file)) {
            pictures = Object.assign({}, pictures, { [place]: file });
        }
    }
    function picture(place: string): url {
        return pictures[place] ?? "";
    }

    function tell(from: QtObject, place: string, day: bool): void {
        const others = skies.filter(sky => sky.from !== from);
        skies = place === "" ? others : others.concat([{ from: from, place: place, day: day }]);
    }

    // whether this screen shows the sky of this time of day
    function clear(place: string, day: bool): bool {
        return skies.some(sky => sky.place === place && sky.day === day);
    }
}
