// Peripheral battery card adapted from Impasto 1ba7c03 (Oussama).
// github.com/andreumassanet/impasto
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../theme"
import "../../services"
import "../../components"

Item {
    implicitWidth: Theme.cardWidth
    implicitHeight: ModuleService.openSize("devices").height

    ModuleCard {
        anchors.fill: parent
        title: Tr.t("Devices")
        subtitle: Tr.t("Connected device batteries")
        mark: Text {
            anchors.centerIn: parent
            text: "󰂯"
            font.family: Theme.fontMono
            font.pixelSize: 20
            color: Theme.indicator
        }
        Flickable {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: rows.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            Column {
                id: rows
                width: scroll.width
                spacing: Theme.cardRowGap
                Repeater {
                    model: DeviceService.devices
                    CardLimit {
                        required property var modelData
                        width: rows.width
                        height: Theme.cardRow
                        name: `${modelData.glyph}  ${modelData.name}`
                        fraction: modelData.level
                        tint: modelData.level < 0.2 ? Theme.indicatorBad : Theme.indicatorGood
                        note: modelData.charging ? Tr.t("Charging") : ""
                    }
                }
            }
        }
    }
}
