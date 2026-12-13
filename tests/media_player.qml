import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import "bar"
import "bar/island"
import "services"

ShellRoot {
    Bar { id: bar; live: true; screen: Quickshell.screens[0] }
    FloatingWindow {
        id: window
        implicitWidth: 980; implicitHeight: 330; visible: true
        Loader {
            id: player
            anchors.fill: parent
            active: false
            sourceComponent: MediaPanel { onClosed: player.active = false }
        }
        TestCase {
            id: input
            when: false
            function expect(value, message) { if (!value) throw new Error(message) }
            function find(item, predicate) {
                if (predicate(item)) return item
                for (const child of item.children ?? []) {
                    const match = find(child, predicate)
                    if (match) return match
                }
                return null
            }
            function exercise() {
                SettingsService.set("lyrics", false)
                SettingsService.file.watchChanges = false
                const baseline = MediaService.watchers
                const words = LyricsService.watchers
                const first = MediaService.players.find(p => p.identity === "Eclipse fixture 1")
                const second = MediaService.players.find(p => p.identity === "Eclipse fixture 2")
                expect(MediaService.active === first, "Playing player was not selected automatically")
                expect(SettingsService.mediaDesign === "card", "Existing compact default changed")
                SettingsService.set("mediaDesign", "panel")
                bar.island.open("media")
                wait(550)
                expect(bar.island.state.openPanel === "player", "Media entry did not route to wide player")
                bar.dismiss()
                wait(550)
                expect(MediaService.watchers === baseline, "Routed panel leaked subscriptions")
                player.active = true
                wait(100)
                expect(MediaService.watchers === baseline + 1, "Panel duplicated position subscriptions")
                expect(LyricsService.watchers === words + 1, "Panel lost lyrics subscription")
                const lyrics = find(player.item, item => item.text === "Lyrics are off")
                expect(lyrics !== null && lyrics.width > 100, "Lyrics column lost its space")
                MediaService.choose(second)
                wait(150)
                expect(MediaService.active === second && !MediaService.playing, "Paused player choice was ignored")
                expect(!MediaService.positionTimer.running, "Paused choice kept polling")
                player.item.Window.window.requestActivate()
                wait(150)
                player.item.forceActiveFocus()
                keyClick(Qt.Key_Space)
                wait(150)
                expect(MediaService.playing && MediaService.active === second, "Space did not resume the selected player")
                expect(MediaService.positionTimer.running, "Playing panel did not poll")
                keyClick(Qt.Key_Right)
                wait(120)
                expect(Math.abs(MediaService.position - 15) < 1, "Right did not seek five seconds")
                keyClick(Qt.Key_Left)
                wait(120)
                expect(Math.abs(MediaService.position - 10) < 1, "Left did not seek back five seconds")
                keyClick(Qt.Key_Space)
                wait(100)
                expect(!MediaService.playing, "Space did not pause the selected player")
                MediaService.seek(-1)
                wait(100)
                expect(MediaService.position === 0, "Seek crossed the track start")
                MediaService.seek(2)
                wait(100)
                expect(MediaService.position === 120, "Seek crossed the track end")
                remove.running = true
                wait(250)
                expect(MediaService.active === first, "Removed choice did not fall back")
                MediaService.choose(first)
                keyClick(Qt.Key_Escape)
                wait(100)
                expect(!player.active, "Escape did not close the player")
                expect(MediaService.chosen === null, "Panel close retained explicit selection")
                expect(MediaService.watchers === baseline && LyricsService.watchers === words, "Panel leaked subscribers")
                expect(!MediaService.positionTimer.running, "No-view playback kept polling")
                SettingsService.set("mediaDesign", "card")
                bar.island.open("media")
                wait(100)
                expect(bar.island.state.openPanel === "module" && ModuleService.openId === "media", "Card option lost old routing")
                bar.dismiss()
                console.log("MEDIA_PLAYER_PASSED")
                Qt.quit()
            }
        }
        Timer {
            interval: 25; running: true; repeat: true
            property int ticks: 0
            onTriggered: {
                try {
                    if (++ticks > 120) throw new Error("MPRIS players did not arrive")
                    if (!SettingsService.arrived || MediaService.players.length !== 2) return
                    stop()
                    input.exercise()
                } catch (error) { console.error(error); Qt.exit(1) }
            }
        }
    }
    Process {
        id: remove
        command: ["gdbus", "call", "--session", "--dest", "org.eclipse.MediaFixture",
            "--object-path", "/fixture", "--method", "org.eclipse.MediaFixture.RemoveSecond"]
    }
}
