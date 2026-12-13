import QtQuick
import QtTest
import Quickshell
import Quickshell.Services.Pipewire
import "services"
import "components"
import "bar/island"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 600; implicitHeight: 160; visible: true
        property var playback: ({type: PwNodeType.AudioOutStream, audio: {volume: 0.95}})
        property var capture: ({type: PwNodeType.AudioInStream, audio: {volume: 0.4}})
        CardLevel {
            id: card
            width: 580; height: 45
            name: "Playback"
            value: Math.round(window.playback.audio.volume * 100)
            to: AudioService.ceiling
            onMoved: value => {
                AudioService.setStreamVolume(window.playback, value)
                card.value = Math.round(window.playback.audio.volume * 100)
            }
        }
        LevelRow {
            id: row
            y: 65; width: 580
            name: "Playback"
            value: 95; to: AudioService.ceiling
            onMoved: value => {
                AudioService.setStreamVolume(window.playback, value)
                row.value = Math.round(window.playback.audio.volume * 100)
            }
        }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 70; running: true; repeat: true
            property int phase: 0
            property int ticks: 0
            function expect(ok, message) { if (!ok) throw new Error(message) }
            function slider(item) {
                if (item.visualPosition !== undefined && item.stepSize !== undefined) return item
                for (const child of item.children ?? []) {
                    const found = slider(child)
                    if (found) return found
                }
                return null
            }
            function wheel(delta) {
                const target = slider(card)
                pointer.mouseWheel(target, target.width / 2, target.height / 2, 0, delta)
            }
            onTriggered: {
                try {
                    if (++ticks > 60) throw new Error("Audio limit fixture timed out")
                    if (!SettingsService.arrived) return
                    if (phase === 0) {
                        SettingsService.file.watchChanges = false
                        expect(AudioService.ceiling === 100, "Amplification enabled by default")
                        AudioService.setStreamVolume(window.playback, 140)
                        expect(window.playback.audio.volume === 1, "Default playback limit exceeded")
                        SettingsService.set("volumeMax", 150)
                    } else if (phase === 1) {
                        expect(AudioService.ceiling === 150, "Amplification setting not observed")
                        AudioService.setStreamVolume(window.playback, 145)
                        expect(window.playback.audio.volume === 1.45, "Playback amplification capped at unity")
                        AudioService.setStreamVolume(window.playback, 200)
                        expect(window.playback.audio.volume === 1.5, "Playback exceeded 150 percent")
                        AudioService.setStreamVolume(window.capture, 145)
                        expect(window.capture.audio.volume === 1, "Recording gain amplified")
                        AudioService.setStreamVolume(window.capture, -5)
                        expect(window.capture.audio.volume === 0, "Negative recording gain")
                        card.value = 145
                        wheel(120)
                        expect(card.value === 150, "Card wheel cannot reach amplified ceiling")
                        wheel(120)
                        expect(card.value === 150, "Card wheel exceeded ceiling")
                        const control = slider(row)
                        pointer.mouseClick(control, control.width - 1, control.height / 2)
                        expect(row.value === 150, "Sound-page slider cannot reach 150 percent")
                        SettingsService.set("volumeMax", 100)
                        row.value = 50
                    } else if (phase === 2) {
                        const control = slider(row)
                        pointer.mouseClick(control, control.width - 1, control.height / 2)
                        expect(row.value === 100, "Sound-page slider retained amplified ceiling")
                        card.value = 100
                        wheel(120)
                        expect(card.value === 100, "Card wheel ignored disabled amplification")
                        card.value = 0
                        wheel(-120)
                        expect(card.value === 0, "Card wheel went below zero")
                        AudioService.setStreamVolume(window.playback, -2)
                        expect(window.playback.audio.volume === 0, "Negative playback gain")
                        console.log("AUDIO_LIMITS_PASSED")
                        Qt.quit()
                    }
                    phase++
                } catch (error) { console.error(error, error.stack); Qt.exit(1) }
            }
        }
    }
}
