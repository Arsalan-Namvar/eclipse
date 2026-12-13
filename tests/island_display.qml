import QtQuick
import QtTest
import Quickshell
import "bar"
import "bar/island"
import "services"

ShellRoot {
    Bar { id: bar; live: true; screen: Quickshell.screens[0] }
    TestCase { id: test; when: false }
    function find(item, predicate) {
        if (predicate(item)) return item
        for (const child of item.children ?? []) {
            const found = find(child, predicate)
            if (found) return found
        }
        return null
    }
    Timer {
        interval: 50; running: true; repeat: true
        onTriggered: {
            if (!SettingsService.arrived) return
            stop()
            try {
                SettingsService.set("islandSummary", false)
                SettingsService.set("islandActivities", ["media"])
                SettingsService.set("barLeft", ["volume"])
                SettingsService.set("barRight", ["volume", "launcher"])
                SettingsService.set("chipFigure", "hover")
                SettingsService.set("chipHover", "card")
                test.wait(150)
                const chip = find(bar.contentItem, item => item.moduleId === "volume" && item.peekEligible !== undefined)
                test.verify(chip !== null, "Volume chip is present")
                const button = find(bar.contentItem, item => item.moduleId === "launcher" && item.peekEligible !== undefined)
                test.verify(button !== null, "Launcher button is present")
                const card = find(bar.contentItem, item => item.anchorX !== undefined && item.liveText !== undefined)
                test.verify(card !== null, "Real bar renders a hover card")
                for (const style of ["grouped", "spread", "island", "bezel"]) {
                    SettingsService.set("barStyle", style)
                    test.mouseMove(chip, chip.width / 2, chip.height / 2)
                    test.wait(340)
                    test.compare(ModuleService.peekSource, chip, style + " owns card")
                    test.verify(card.visible && card.width > 0, style + " card is visible")
                    test.compare(chip.reveal, 0, "Card does not widen chip")
                    test.verify(card.x >= 0 && card.x + card.width <= bar.width, "Card fits output")
                    test.mouseMove(chip, -100, 100)
                    test.wait(180)
                    test.compare(ModuleService.peekSource, null, "Leaving clears card")
                }
                const other = find(bar.contentItem, item => item !== chip && item.moduleId === "volume" && item.peekEligible !== undefined)
                test.verify(other !== null, "Second chip is present")
                ModuleService.showPeek(chip, "First chip")
                test.wait(100)
                ModuleService.showPeek(other, "Other chip")
                test.wait(100)
                test.compare(card.anchorX, other.mapToItem(null, other.width / 2, 0).x,
                    "Card follows a new chip without a hidden frame")
                test.compare(card.label, "Other chip", "Handoff updates card value")
                ModuleService.hidePeek(chip)
                test.compare(ModuleService.peekSource, other, "Old chip cannot clear new owner")
                ModuleService.hidePeek(other)
                test.mouseMove(chip, chip.width / 2, chip.height / 2)
                test.wait(60)
                test.mouseMove(chip, -100, 100)
                test.wait(300)
                test.compare(ModuleService.peekSource, null, "Passing chip shows no delayed card")
                test.mouseMove(chip, chip.width / 2, chip.height / 2)
                test.wait(340)
                SettingsService.set("chipHover", "widen")
                test.wait(180)
                test.compare(ModuleService.peekSource, null, "Changing mode clears hovered card")
                test.compare(chip.reveal, 1, "Inline widens hovered chip")
                SettingsService.set("chipHover", "card")
                test.wait(340)
                test.compare(ModuleService.peekSource, chip, "Changing back while hovered works")
                ModuleService.peekText = "Long value ".repeat(300)
                test.wait(80)
                test.verify(card.x >= 0 && card.x + card.width <= bar.width, "Long values stay on output")
                test.mouseClick(chip, chip.width / 2, chip.height / 2)
                test.wait(80)
                test.compare(ModuleService.peekSource, null, "Click clears card")
                bar.island.state.close()
                test.mouseMove(button, button.width / 2, button.height / 2)
                test.wait(340)
                test.compare(ModuleService.peekSource, null, "Buttons have no card")
                test.mouseMove(button, -100, 100)
                MediaService.playing = true
                test.wait(120)
                const before = CavaService.watchers
                test.verify(before > 0, "Music subscribes to spectrum")
                SettingsService.set("islandSpectrum", false)
                test.wait(120)
                test.compare(CavaService.watchers, 0, "Still music releases analyser")
                const glyph = find(bar.contentItem, item => item.text === "󰝚")
                test.verify(glyph !== null, "Music note is rendered")
                CavaService.subscribe()
                SettingsService.set("islandSpectrum", true)
                test.wait(120)
                test.compare(CavaService.watchers, before + 1, "Re-enabling adds only music subscriptions")
                SettingsService.set("islandSpectrum", false)
                test.wait(120)
                test.compare(CavaService.watchers, 1, "Other spectrum consumers remain subscribed")
                CavaService.release()
                test.wait(2150)
                test.verify(!CavaService.active, "Analyser stops after linger")
                SettingsService.set("islandSpectrum", true)
                test.wait(100)
                MediaService.playing = false
                test.wait(120)
                test.compare(CavaService.watchers, 0, "Pausing removes resting music subscription")
                MediaService.playing = true
                test.wait(100)
                test.verify(CavaService.watchers > 0, "Resuming restores music subscription")
                SettingsService.set("islandSpectrum", false)
                console.log("ISLAND_DISPLAY_PASSED")
                Qt.quit()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
