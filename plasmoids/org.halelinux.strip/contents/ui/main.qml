/*
    The strip: the same widgets on every desktop of Hale, arranged by its style.

    A containment of its own, because the stock panel lays its widgets out in a row while here each
    desktop has an order of its own, see Level, Rail and Bars.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

ContainmentItem {
    id: root

    readonly property int corner: Hale.Look.apart
    // widgets by place; anything a person adds goes in front of the status icons
    property var places: ({ left: [], middle: [], right: [] })
    readonly property rect area: Containment.screenGeometry

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    // only as wide as what stands on it
    readonly property bool compact: Hale.Look.strip.compact
    readonly property bool loose: compact || Hale.Look.strip.floating
    readonly property int narrow: (arrangement.item as Level)?.narrow ?? area.width
    readonly property bool upright: Hale.Look.upright

    // Where it is on the screen, for the sheets that open beside it.
    readonly property var view: Window.window
    readonly property rect bar: width > 0 && height > 0 && view
        ? Qt.rect(view.x + Kirigami.ScenePosition.x, view.y + Kirigami.ScenePosition.y, width, height) : Qt.rect(0, 0, 0, 0)

    Layout.fillWidth: !compact && !upright
    Layout.fillHeight: upright
    Layout.minimumWidth: upright ? -1 : compact ? Math.min(narrow, area.width) : 640
    Layout.minimumHeight: upright ? 480 : -1
    Layout.preferredWidth: upright ? -1 : compact ? Math.min(narrow, area.width) : area.width
    Layout.preferredHeight: upright ? area.height : Hale.Look.stripHeight

    // Stock widgets take their colours from here, so status icons match the mood of the strip.
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Window
    Kirigami.Theme.textColor: Hale.Look.text2
    Kirigami.Theme.disabledTextColor: Hale.Look.text3
    Kirigami.Theme.highlightColor: Hale.Look.accent
    Kirigami.Theme.backgroundColor: Hale.Look.sky
    Kirigami.Theme.negativeTextColor: Hale.Look.red
    Kirigami.Theme.positiveTextColor: Hale.Look.green

    function placeOf(plugin: string): string {
        if (!Hale.Look.plain) {
            return plugin === "org.halelinux.field" ? "left" : "right";
        }
        return plugin === "org.halelinux.field" ? "middle" : ["org.halelinux.clock", "org.halelinux.panel"].includes(plugin) ? "left" : "right";
    }

    // What closes the row, whatever a person added in front of it. Each desktop has its order.
    readonly property var closing: ({
        line: ["org.halelinux.panel", "org.kde.plasma.systemtray", "org.halelinux.flow"],
        tan: ["org.halelinux.panel", "org.halelinux.flow", "org.kde.plasma.systemtray", "org.halelinux.clock"],
        ada: ["org.kde.plasma.systemtray", "org.halelinux.panel", "org.halelinux.flow", "org.halelinux.clock"],
        pano: ["org.halelinux.panel", "org.kde.plasma.systemtray", "org.halelinux.clock", "org.halelinux.flow"]
    })[Hale.Look.style]
    onClosingChanged: arrange()
    function rank(plugin: string): int {
        return closing.indexOf(plugin);
    }

    function arrange(): void {
        const order = String(Plasmoid.configuration.AppletOrder).split(";");
        const found = { left: [], middle: [], right: [] };
        for (const applet of Containment.applets) {
            found[placeOf(applet.pluginName)].push(applet);
        }
        for (const place in found) {
            found[place].sort((a, b) => rank(a.pluginName) - rank(b.pluginName)
                || order.indexOf(String(a.id)) - order.indexOf(String(b.id)) || a.id - b.id);
        }
        places = found;
    }

    Containment.onAppletAdded: Qt.callLater(root.arrange)
    Containment.onAppletRemoved: Qt.callLater(root.arrange)
    Component.onCompleted: arrange()

    Binding {
        target: Hale.Look
        property: "wish"
        value: Hale.Session.present ? Hale.Session.mood : ""
    }
    Binding {
        target: Hale.Look
        property: "rail"
        value: root.upright ? root.width : 0
    }
    Binding {
        target: Hale.Look
        property: "slim"
        value: root.upright && root.width > 0 && root.width < 160
    }
    Binding {
        target: Hale.Look
        property: "above"
        value: Plasmoid.location === PlasmaCore.Types.TopEdge
    }
    // What the person chose stays while the service is away for a moment.
    Binding {
        target: Hale.Look
        property: "wishes"
        value: Hale.Session.design
        when: Hale.Session.present
        restoreMode: Binding.RestoreNone
    }

    Loader {
        id: arrangement
        anchors.fill: parent
        sourceComponent: ({ line: level, tan: rail, ada: bars, pano: bars })[Hale.Look.style]
    }
    Component {
        id: level
        Level { strip: root }
    }
    Component {
        id: rail
        Rail { strip: root }
    }
    Component {
        id: bars
        Bars { strip: root }
    }

    Mark {}
    Reach {}

    Keep {
        applets: root.places.left.concat(root.places.middle, root.places.right)
    }
    TrayKeeper {
        strip: root
        applets: root.places.right
    }

    PlasmaCore.Action {
        id: configure
        text: Hale.Words.settings
        icon.name: "configure"
    }
}
