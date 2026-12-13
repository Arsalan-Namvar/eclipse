// Keyboard layout piece adapted from Impasto b95a07b (Oussama).
// github.com/andreumassanet/impasto
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../../theme"
import "../../services"
import "../../components"

Item {
    id: root

    implicitWidth: Theme.cardWidth
    implicitHeight: ModuleService.openSize("keyboard").height

    Component.onCompleted: KeyboardService.refresh()

    ModuleCard {
        title: Tr.t("Keyboard")
        subtitle: KeyboardService.error ? Tr.t(KeyboardService.error) : KeyboardService.layout
        figure: KeyboardService.shortCode

        mark: Text {
            anchors.centerIn: parent
            text: "󰌌"
            font.family: Theme.fontMono
            font.pixelSize: 20
            color: Theme.indicator
        }

        Flickable {
            id: choices
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: Math.min(6, Math.max(1, KeyboardService.layoutList.length))
                * (Theme.cardRow + Theme.cardRowGap) - Theme.cardRowGap
            contentWidth: width
            contentHeight: rows.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

            Column {
                id: rows
                width: choices.width
                spacing: Theme.cardRowGap

                Repeater {
                    model: KeyboardService.layoutList

                    CardChoice {
                        required property var modelData
                        required property int index
                        width: rows.width
                        height: Theme.cardRow
                        text: modelData.name
                        chosen: index === KeyboardService.activeIndex
                        enabled: !KeyboardService.switching
                        onPicked: KeyboardService.select(index)
                    }
                }

                Text {
                    visible: !KeyboardService.available
                    width: rows.width
                    height: visible ? Theme.cardRow : 0
                    text: Tr.t("No keyboard layouts available")
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.textMuted
                }
            }
        }
    }
}
