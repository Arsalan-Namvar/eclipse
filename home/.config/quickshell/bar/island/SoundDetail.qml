// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S O U N D   D E T A I L                                                │
// │   the level, the output, every application's level and the microphone    │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯


import QtQuick
import QtQuick.Layouts

import "../../theme"
import "../../services"

// Opened from the control centre's volume, as a phone opens its volume into a
// page: the level, every application playing, then outputs and inputs to choose
// from, each a titled section. The microphone still has its own level page
// behind its tile. Every level is a `LevelRow`, so the
// bars are one size and start at one place. Sizes are `AudioService`'s.
ColumnLayout {
    id: root

    signal back()

    Component.onCompleted: root.forceActiveFocus()
    Keys.onPressed: event => {
        if ((event.modifiers & ~Qt.KeypadModifier) !== Qt.NoModifier
                || event.key < Qt.Key_1 || event.key > Qt.Key_9)
            return
        event.accepted = true
        if (!event.isAutoRepeat) {
            const output = AudioService.outputs[event.key - Qt.Key_1]
            if (output) AudioService.choose(output)
        }
    }

    spacing: Theme.detailGap

    DetailHeading {
        title: Tr.t("Sound")
        detail: AudioService.ready ? AudioService.outputName(AudioService.sink) : ""
        onBack: root.back()
    }

    DetailSection {
        title: Tr.t("Volume")

        LevelRow {
            glyph: AudioService.icon
            name: AudioService.ready ? AudioService.outputName(AudioService.sink) : ""
            value: AudioService.volume
            to: AudioService.ceiling
            available: AudioService.ready
            dimmed: AudioService.muted
            onMoved: value => AudioService.setVolume(value)
            onMarkClicked: AudioService.toggleMute()
        }
    }

    DetailSection {
        title: Tr.t("Apps")
        visible: AudioService.streams.length > 0

        Repeater {
            model: AudioService.streams

            LevelRow {
                id: app

                required property var modelData

                picture: AudioService.streamIcon(app.modelData)
                name: AudioService.streamName(app.modelData)
                value: app.modelData.audio ? Math.round(app.modelData.audio.volume * 100) : 0
                to: AudioService.ceiling
                dimmed: app.modelData.audio ? app.modelData.audio.muted : false
                onMoved: value => AudioService.setStreamVolume(app.modelData, value)
                onMarkClicked: AudioService.toggleStreamMute(app.modelData)
            }
        }
    }

    DetailSection {
        title: Tr.t("Output")

        Text {
            text: Tr.t("1–9 · choose an output")
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
        }

        Repeater {
            model: AudioService.outputs

            DetailChoice {
                required property var modelData

                text: AudioService.outputName(modelData)
                chosen: AudioService.sink === modelData
                onPicked: AudioService.choose(modelData)
            }
        }
    }

    DetailSection {
        title: Tr.t("Input")
        visible: AudioService.inputs.length > 0

        Repeater {
            model: AudioService.inputs

            DetailChoice {
                required property var modelData

                text: AudioService.outputName(modelData)
                chosen: AudioService.source === modelData
                onPicked: AudioService.chooseInput(modelData)
            }
        }
    }

    Item { Layout.fillHeight: true }
}
