// Laid over a page made with QML, whose root is app. The bar above the page only stays where it holds something to press.
import QtQuick
import org.kde.kirigami as Kirigami

QtObject {
    id: quiet

    required property var app
    readonly property var row: app.pageStack
    readonly property var first: row && row.depth > 0 ? row.get(0) : null
    readonly property bool deep: row ? row.currentIndex > 0 : false
    readonly property bool needed: deep || (first?.actions ?? []).some(action => action && action.visible)
    property Component nothing: Component { Item {} }

    onFirstChanged: if (first) first.titleDelegate = nothing
    property Binding style: Binding {
        when: quiet.row !== null
        target: quiet.row ? quiet.row.globalToolBar : null
        property: "style"
        value: quiet.needed ? Kirigami.ApplicationHeaderStyle.ToolBar : Kirigami.ApplicationHeaderStyle.None
    }
}
