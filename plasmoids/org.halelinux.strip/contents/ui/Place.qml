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
    width: upright ? parent?.width ?? 1 : Math.round(limit > 0 ? Math.min(share, limit) : share)
    height: upright ? Math.round(limit > 0 ? limit : share) : own ? tall : 32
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
    // On a wide upright strip Plasma spreads the icons over the whole width, with the arrow below them. Here they
    // stand together in rows of five, and the arrow behind them.
    readonly property bool gathered: upright && !Hale.Look.slim && icons !== null && arrow !== null
    readonly property int five: 34
    Binding {
        target: place.icons
        when: place.gathered
        property: "cellWidth"
        value: place.five
    }
    Binding {
        target: place.icons
        when: place.gathered
        property: "implicitWidth"
        value: place.five * Math.max(1, Math.min(5, place.icons?.["count"] ?? 1))
    }
    // Its place in the grid of Plasma: behind the icons or below them. Once set it has to be set for the
    // other desktops as well.
    function seat(): void {
        const behind = !upright || gathered;
        if (arrow && (upright || arrow.Layout.row !== 0)) {
            arrow.Layout.row = behind ? 0 : 1;
            arrow.Layout.column = behind ? 1 : 0;
            arrow.Layout.fillWidth = !behind;
            arrow.Layout.preferredWidth = behind ? 30 : -1;
        }
    }
    onGatheredChanged: seat()
    onArrowChanged: seat()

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
