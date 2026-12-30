// Puts back what a broken or edited layout has lost, and touches nothing else. It runs in Plasma's
// scripting and prints what it found: "wait", "other", "whole" or "mended". `had` says whether this
// person has had the strip before.
(function () {
    const wanted = [
        ["org.halelinux.panel", "Meta+M"],
        ["org.halelinux.field", ""],
        ["org.kde.plasma.systemtray", ""],
        ["org.halelinux.flow", "Meta+A"]
    ];
    const ours = () => panels().filter(panel => panel.type === "org.halelinux.strip");
    let mended = false;

    if (screenCount === 0) {
        // At the end of a session: Plasma crashes when it is asked for the height of a strip then.
        print("wait");
        return;
    }
    if (ours().length === 0) {
        if (panels().length > 0 && !had) {
            // somebody who arranged a desktop of their own
            print("other");
            return;
        }
        if (!last) {
            // Plasma may still be reading its layout
            print("wait");
            return;
        }
        loadTemplate("org.halelinux.strip.layout");
        print(ours().length > 0 ? "mended" : "other");
        return;
    }

    const strips = ours();
    for (const [plugin, keys] of wanted) {
        const there = strips.reduce((all, strip) => all.concat(strip.widgets(plugin)), []);
        if (there.length === 0) {
            const widget = strips[0].addWidget(plugin);
            if (!widget) {
                continue;
            }
            mended = true;
            if (plugin === "org.kde.plasma.systemtray") {
                widget.currentConfigGroup = ["General"];
                widget.writeConfig("shownItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume",
                    "org.kde.plasma.battery", "org.kde.plasma.bluetooth", "org.kde.plasma.notifications"]);
                widget.writeConfig("hiddenItems", ["org.kde.kdeconnect", "org.kde.kscreen", "org.kde.plasma.brightness",
                    "org.kde.plasma.cameraindicator", "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier",
                    "org.kde.plasma.keyboardindicator", "org.kde.plasma.keyboardlayout", "org.kde.plasma.manage-inputmethod",
                    "org.kde.plasma.mediacontroller", "org.kde.plasma.printmanager", "org.kde.plasma.vault", "org.kde.plasma.weather"]);
                widget.writeConfig("scaleIconsToFit", false);
                widget.writeConfig("iconSpacing", 3);
            }
            if (keys !== "") {
                widget.globalShortcut = keys;
            }
        } else if (keys !== "" && there.every(widget => String(widget.globalShortcut) === "")) {
            // another key is fine, none is not
            there[0].globalShortcut = keys;
            mended = true;
        }
    }
    // Where it can stand depends on the desktop of the person: the first place is the usual one.
    const look = ConfigFile("halerc", "Look");
    const style = String(look ? look.readEntry("Style") : "");
    const [places, height] = { tan: [["left", "right"], 244], ada: [["top"], 40], pano: [["bottom", "top"], 52] }[style] ?? [["bottom", "top"], 56];
    for (const strip of strips) {
        if (!places.includes(strip.location)) {
            strip.location = places[0];
            strip.height = height;
            mended = true;
        }
        if (strip.height < 40) {
            strip.height = height;
            mended = true;
        }
    }
    const docks = panels().filter(panel => panel.type === "org.halelinux.dock");
    if (style === "ada" && docks.length === 0) {
        loadTemplate("org.halelinux.dock.layout");
        mended = true;
    } else if (style !== "ada" && docks.length > 0) {
        docks.forEach(dock => dock.remove());
        mended = true;
    }
    print(mended ? "mended" : "whole");
})();
