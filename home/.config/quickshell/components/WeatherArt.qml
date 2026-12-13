// Weather artwork adapted from Impasto 4c4d9e1 (andreumassanet/impasto).
import QtQuick
import "../services"

// Overlay the existing glyph only once an optional Breeze image is ready.
Image {
    id: root

    property string name: ""
    property real grow: 1.2
    readonly property bool wanted: root.name !== "" && SettingsService.weatherIcons === "colour"
    readonly property bool shown: root.wanted && root.status === Image.Ready

    anchors.centerIn: parent
    width: Math.round(parent.font.pixelSize * root.grow)
    height: root.width
    sourceSize: Qt.size(root.width * 2, root.width * 2)
    source: root.wanted ? `file://${WeatherService.breezeIcons}/weather-${root.name}.svg` : ""
    fillMode: Image.PreserveAspectFit
    asynchronous: true
    smooth: true
    visible: root.shown
}
