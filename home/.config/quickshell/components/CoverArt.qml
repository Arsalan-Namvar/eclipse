// Shared playing artwork. Position polling belongs to consumers displaying
// progress, not images: MediaService pushes artwork changes without a subscription.
import QtQuick
import Quickshell
import Quickshell.Widgets

import "../theme"
import "../services"

Item {
    id: root

    property real cornerScale: 1
    property bool spin: false
    // Set a fixed edge for animated slots so resizing never decodes per frame.
    property int sourceEdge: 0
    property color fallbackColor: Theme.accent
    property color fallbackBackground: Theme.surfaceHoverIn(QsWindow.window)
    property real fallbackSize: Math.round(root.size * 0.38)

    readonly property real size: Math.min(root.width, root.height)
    readonly property bool circle: SettingsService.mediaCover === "circle"
    readonly property bool ready: MediaService.artUrl !== "" && art.status === Image.Ready

    ClippingRectangle {
        anchors.centerIn: parent
        width: root.circle ? root.size : root.width
        height: root.circle ? root.size : root.height
        radius: root.circle ? root.size / 2 : width * Theme.pictureCorner * root.cornerScale
        // Logos on transparency must not acquire an opaque backing tile.
        color: root.ready ? "transparent" : root.fallbackBackground

        Image {
            id: art
            anchors.fill: parent
            source: MediaService.artUrl
            visible: root.ready
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: root.sourceEdge > 0 ? root.sourceEdge : Math.ceil(root.size * 2 / 64) * 64
            sourceSize.height: root.sourceEdge > 0 ? root.sourceEdge : Math.ceil(root.size * 2 / 64) * 64
            rotation: root.spin && root.circle ? turn.angle : 0
        }

        Item {
            id: turn
            property real angle: 0
            NumberAnimation on angle {
                from: 0
                to: 360
                duration: 24000
                loops: Animation.Infinite
                running: root.spin && root.circle && root.ready && root.visible && Theme.motion > 0
                paused: running && !MediaService.playing
            }
        }

        Text {
            anchors.centerIn: parent
            visible: !root.ready
            text: "󰎇"
            font.family: Theme.fontMono
            font.pixelSize: root.fallbackSize
            color: root.fallbackColor
        }
    }
}
