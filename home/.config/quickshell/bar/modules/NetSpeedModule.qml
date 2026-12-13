// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   N E T   S P E E D   M O D U L E                                        │
// │   aggregate traffic · current counters and IPv4 route metadata          │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import QtQuick.Layouts

import "../../theme"
import "../../services"
import "../../components"

// The resident sampler counts all non-loopback interfaces, not just the
// default route. Counters can reset when interfaces restart or disappear.
Item {
    id: root

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    readonly property real ceiling: Math.max(1024,
        ...StatsService.downHistory, ...StatsService.upHistory)

    ModuleCard {
        id: card

        anchors.fill: parent
        title: Tr.t("Network speed")
        subtitle: `${Tr.t("All non-loopback interfaces")} · ${StatsService.window}`

        mark: RingIndicator {
            anchors.fill: parent
            thickness: 3
            progress: 0
            trackColor: Theme.indicatorDim

            Text {
                anchors.centerIn: parent
                text: "󰓅"
                font.family: Theme.fontMono
                font.pixelSize: 18
                color: Theme.indicator
            }
        }

        CardFact {
            name: Tr.t("Now")
            value: `↓ ${StatsService.rate(StatsService.networkDown)}   ↑ ${StatsService.rate(StatsService.networkUp)}`
        }

        CardFact {
            name: Tr.t("Since interfaces up")
            value: `↓ ${StatsService.bytes(StatsService.networkReceived)}   ↑ ${StatsService.bytes(StatsService.networkSent)}`
        }

        CardFact {
            name: Tr.t("IPv4 route")
            value: StatsService.networkInterface || Tr.t("No IPv4 default route")
            valueColor: StatsService.networkInterface ? Theme.text : Theme.textMuted
        }

        CardFact {
            name: Tr.t("IPv4 address")
            value: StatsService.networkAddress || Tr.t("Unavailable")
            valueColor: StatsService.networkAddress ? Theme.text : Theme.textMuted
        }

        // Down in the accent and up muted, sharing one scale.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 36

            Sparkline {
                anchors.fill: parent
                values: StatsService.downHistory
                maximum: root.ceiling
            }

            Sparkline {
                anchors.fill: parent
                values: StatsService.upHistory
                maximum: root.ceiling
                stroke: Theme.textMuted
                showDot: false
            }
        }
    }
}
