/*
    Glass: what lies below shines through, blurred and in the colour of the paper. KWin blurs only
    behind windows whose ground Plasma draws, so the glass looks at the wallpaper itself. It is drawn
    once and stands still. Without shaders, or over a wallpaper it does not know, it is plain paper.
*/
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

Item {
    id: glass

    property real radius: 0
    // where this stands on its screen
    property point at: Qt.point(0, 0)
    property color tint: Look.sheet
    property real density: Math.max(0.35, Look.strip.opacity)
    property bool outlined: true
    readonly property url picture: Skies.picture(Screen.name)
    readonly property bool clear: Look.glass && String(picture) !== "" && GraphicsInfo.api !== GraphicsInfo.Software && GraphicsInfo.api !== GraphicsInfo.Unknown

    Loader {
        anchors.fill: parent
        active: glass.clear
        sourceComponent: Item {
            Item {
                id: below
                anchors.fill: parent
                visible: false
                clip: true
                layer.enabled: true
                Image {
                    x: -glass.at.x
                    y: -glass.at.y
                    width: glass.Screen.width
                    height: glass.Screen.height
                    source: glass.picture
                    // small: it gets blurred anyway
                    sourceSize: Qt.size(320, 320)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    retainWhileLoading: true
                    smooth: true
                }
            }
            Rectangle {
                id: form
                anchors.fill: parent
                radius: glass.radius
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                source: below
                autoPaddingEnabled: false
                blurEnabled: true
                blur: 1
                blurMax: 40
                saturation: 0.25
                maskEnabled: glass.radius > 0
                maskSource: form
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: glass.clear ? Look.faint(glass.tint, glass.density) : glass.tint
    }
    Rectangle {
        visible: glass.outlined
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"
        border { width: 1; color: glass.clear ? Look.faint(Look.lightInk, Look.day ? 0.7 : 0.18) : Look.over(glass.tint, Look.hairline) }
    }
}
