// The window: where one is, how one gets back, and the frame of the desktop's style around the open page.
import QtQuick
import org.kde.kirigami as Kirigami
import org.halelinux.settings.native

Rectangle {
    id: root

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    color: Kirigami.Theme.backgroundColor

    // "" is the start, "area:network" a list of pages, everything else the id of a page
    property string place: ""
    property var past: []
    property var ahead: []
    property string words: ""

    readonly property var page: place === "" || place.startsWith("area:") ? null : Catalogue.page(place)
    readonly property var area: {
        Catalogue.areas; // read again when a page comes or goes
        return Catalogue.area(page ? page.area : place.startsWith("area:") ? place.slice(5) : "system");
    }
    readonly property bool canGoBack: past.length > 0

    function say(turkish, english) { return Look.turkish ? turkish : english; }

    // Called from outside: PAGE, "search:words" or nothing
    function show(where) {
        if (where.startsWith("search:")) {
            words = where.slice(7);
        } else if (where !== "") {
            go(where);
        }
    }

    function go(to) {
        if (to.startsWith("area:")) {
            const pages = Catalogue.area(to.slice(5)).pages ?? [];
            if (pages.length === 1) {
                to = pages[0].id;
            }
        }
        if (to.startsWith("center:")) {
            Host.launch(to);
            return;
        }
        if (to === place) {
            words = "";
            Host.open(to);
            return;
        }
        const from = place;
        if (enter(to)) {
            past = past.concat([from]);
            ahead = [];
        }
    }

    function enter(to) {
        if (to !== "" && !to.startsWith("area:") && Catalogue.page(to).id === undefined) {
            to = ""; // there is no such page on this computer
        }
        if (!Host.mayLeave()) {
            return false;
        }
        words = "";
        Host.close();
        place = to;
        if (page) {
            Host.open(to);
            if (Look.style === "tan") {
                Qt.callLater(Host.focusPage); // what was pressed is gone
            }
        }
        return true;
    }

    function back() {
        if (words !== "") {
            words = "";
        } else if (canGoBack) {
            const from = place, to = past[past.length - 1];
            if (enter(to)) {
                past = past.slice(0, -1);
                ahead = ahead.concat([from]);
            }
        }
    }

    function forward() {
        if (ahead.length > 0) {
            const from = place, to = ahead[ahead.length - 1];
            if (enter(to)) {
                ahead = ahead.slice(0, -1);
                past = past.concat([from]);
            }
        }
    }

    function search() { frame.item.field.forceActiveFocus(Qt.ShortcutFocusReason); }

    Loader {
        id: frame
        anchors.fill: parent
        focus: true
        sourceComponent: Look.style === "ada" ? ada : Look.style === "pano" ? pano : tan
        onLoaded: root.search()
    }
    Component { id: tan; Tan { window: root } }
    Component { id: ada; Ada { window: root } }
    Component { id: pano; Pano { window: root } }

    // Not part of the frame: an open page with changes outlives a change of the desktop.
    Stage {
        window: root
        parent: frame.item ? frame.item.slot : root
        anchors.fill: parent
        visible: root.page !== null && root.words === ""
    }
}
