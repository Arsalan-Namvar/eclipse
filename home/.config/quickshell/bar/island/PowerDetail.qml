// Power profiles, adapted from Impasto (github.com/andreumassanet/impasto).
import QtQuick
import QtQuick.Layouts

import "../../theme"
import "../../services"

// The tile switches balanced and the remembered other profile; this page
// offers every supported profile. SystemService also declares its size.
ColumnLayout {
    id: root
    signal back()
    spacing: Theme.detailGap

    DetailHeading {
        title: Tr.t("Power")
        detail: Tr.t(SystemService.powerLabel)
        onBack: root.back()
    }

    DetailSection {
        title: Tr.t("Profile")
        Repeater {
            model: SystemService.powerAvailable ? SystemService.powerProfiles : []
            DetailChoice {
                required property var modelData
                text: `${modelData.icon}   ${Tr.t(modelData.label)}`
                chosen: SystemService.powerProfile === modelData.id
                onPicked: SystemService.setPowerProfile(modelData.id)
            }
        }
    }
    Item { Layout.fillHeight: true }
}
