/*
    The place of one widget on the strip. Its size follows from what the widget wants.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.halelinux.desktop as Hale
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

Item {
    id: place

    required property ContainmentItem strip
    required property var modelData
    // the most it may take of the row, 0 for no limit
    property real limit: 0
    // the height of the row
    property real tall: 0
    // in an upright strip it has the width of its place and as much height as it wants
    property bool upright: false
    readonly property var widget: strip.itemFor(modelData)
    readonly property bool own: modelData.pluginName.startsWith("org.halelinux.")
    // never 0: Plasma does not create what a widget shows before it has some size
    readonly property real wanted: !widget ? 1
            : upright ? Math.max(widget.Layout.preferredHeight, widget.Layout.minimumHeight, 32)
        : Math.max(widget.Layout.preferredWidth, widget.Layout.minimumWidth, own ? 1 : 24)

    // Some widgets of others want a width that follows from the one they have. They get it a
    // moment later, so that this comes to rest instead of going round.
    property real settled: 1
    function settle(): void {
        settled = wanted;
    }
    onWantedChanged: if (!own) {
        Qt.callLater(settle);
    }
    readonly property real share: own ? wanted : settled

    // Status icons and widgets of others get a height that keeps them in one row.
    width: gathered ? row : upright ? parent?.width ?? 1 : Math.round(limit > 0 ? Math.min(share, limit) : share)
    x: gathered ? Math.round(((parent?.width ?? 0) - row - 34) / 2) : 0
    height: gathered ? icons.implicitHeight : upright ? Math.round(limit > 0 ? limit : share) : own ? tall : 32
    y: upright ? 0 : Math.round((tall - height) / 2)
    visible: modelData.status !== PlasmaCore.Types.HiddenStatus

    // The arrow of the status icons has a narrower place than the icons beside it, which looks like a
    // mistake in the row. It gets the same; a Plasma without such an arrow simply keeps its own way.
    function part(item: Item, property: string): Item {
        if (!item || item.hasOwnProperty(property)) {
            return item;
        }
        for (const child of item.children) {
            const found = part(child, property);
            if (found) {
                return found;
            }
        }
        return null;
    }
    property Item icons: null
    property Item arrow: null
    function even(): void {
        icons = part(widget, "smallSizeCellLength");
        arrow = part(widget, "arrowAnimationDuration");
        if (icons && arrow && icons["cellWidth"] > 0 && !upright) {
            arrow.Layout.minimumWidth = icons["cellWidth"];
            // it fills what it gets, and would be larger than the icons
            arrow.Layout.maximumHeight = 24;
        }
    }
    // On a wide upright strip Plasma spreads the icons over the whole width, with the arrow below them. Here the tray
    // gets only the width of its icons, up to five in a row, and the arrow is drawn behind them. Nothing in Plasma's own
    // grid is written: a value there would stay, and spoil the row after a change of the desktop.
    readonly property bool gathered: upright && !Hale.Look.slim && icons !== null && arrow !== null
    readonly property int row: 34 * Math.max(1, Math.min(5, icons?.["count"] ?? 1))
    Binding {
        target: place.arrow
        property: "transform"
        value: Translate {
            x: place.gathered ? Math.round(place.row / 2) + 20 : 0
            y: place.gathered ? Math.round((34 - (place.arrow?.height ?? 0)) / 2) - (place.arrow?.y ?? 0) : 0
        }
    }

    Component.onCompleted: {
        attach();
        settle();
    }
    // Asking for a widget can create it, in the middle of finding out how wide this is.
    onWidgetChanged: Qt.callLater(attach)

    function attach(): void {
        if (widget) {
            widget.parent = place;
            widget.anchors.fill = place;
            widget.visible = true;
            if (modelData.pluginName === "org.kde.plasma.systemtray") {
                Qt.callLater(even);
            }
        }
    }

    Binding {
        target: place.widget
        when: place.widget?.hasOwnProperty("bar") ?? false
        property: "bar"
        value: place.strip.bar
    }
    Binding {
        target: place.widget
        when: place.widget?.hasOwnProperty("room") ?? false
        property: "room"
        value: place.limit
    }
}
