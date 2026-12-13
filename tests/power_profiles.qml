import QtQuick
import QtTest
import Quickshell
import "services"
import "theme"
import "components"
import "bar/modules"
import "bar/island"
import "powerfixture"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 950; implicitHeight: 600; visible: true
        property var entry: ControlsService.tileOf("power")
        QuickTile {
            id: tile
            width: 260; height: 75
            icon: window.entry.icon; label: window.entry.label; detail: window.entry.detail
            active: window.entry.active; available: window.entry.available; expandable: window.entry.expandable
            onToggled: window.entry.activate()
            onExpanded: page.visible = true
        }
        PowerDetail {
            id: page
            x: 450; y: 10
            width: SystemService.panelWidth - 2 * Theme.panelPadding
            height: SystemService.panelHeight - 2 * Theme.panelPadding
            visible: false
        }
        BatteryModule {
            id: battery
            y: 100; width: Theme.cardWidth
            height: ModuleService.openSize("battery").height
        }
        SegmentedControl {
            id: modes
            y: 450
            options: [{id: "a", label: "Alpha", icon: "A"}, {id: "b", label: "Beta", icon: "B"}]
        }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 90; repeat: true; running: true
            property int phase: 0
            property int ticks: 0
            property real fullHeight: 0
            function expect(ok, message) { if (!ok) throw new Error(message) }
            function all(item, predicate) {
                let result = predicate(item) ? [item] : []
                for (const child of item.children ?? []) result = result.concat(all(child, predicate))
                return result
            }
            function segments(control) { return all(control, item => item.iconOnly !== undefined) }
            function choices() { return all(page, item => typeof item.picked === "function") }
            function selector() { return all(battery, item => item.labelled === true && item.stretch === true)[0] }
            function click(item) { expect(!!item, "Missing pointer target"); pointer.mouseClick(item, item.width / 2, item.height / 2) }
            function checkProfile(id, lit) {
                expect(SystemService.powerProfile === id, "Wrong profile: " + SystemService.powerProfile + " expected " + id)
                expect(tile.active === lit, "Wrong tile active state")
                expect(tile.detail === SystemService.powerLabel && tile.icon === SystemService.powerIcon, "Stale tile reading")
                expect(selector().current === id, "Stale battery selection")
            }
            onTriggered: {
                try {
                    if (++ticks > 120) throw new Error("Power regression timed out")
                    if (!SettingsService.arrived || !SystemService.ready || !selector()) return
                    if (phase === 0) {
                        SettingsService.set("powerTileProfile", "power-saver")
                        PowerProfiles.profile = PowerProfile.Balanced
                    } else if (phase === 1) {
                        checkProfile("balanced", false)
                        expect(tile.expandable && tile.available, "Power tile lacks chevron")
                        click(tile)
                    } else if (phase === 2) {
                        checkProfile("power-saver", true); click(tile)
                    } else if (phase === 3) {
                        checkProfile("balanced", false)
                        pointer.mouseClick(tile, tile.width - 12, tile.height / 2)
                    } else if (phase === 4) {
                        expect(page.visible && choices().length === 3, "Chevron did not expose all profiles")
                        click(choices()[2])
                    } else if (phase === 5) {
                        checkProfile("performance", true)
                        expect(SettingsService.powerTileProfile === "performance", "Performance not remembered")
                        expect(choices()[2].chosen, "Detail lacks active check")
                        click(tile)
                    } else if (phase === 6) {
                        checkProfile("balanced", false); click(tile)
                    } else if (phase === 7) {
                        checkProfile("performance", true)
                        click(segments(selector())[0])
                    } else if (phase === 8) {
                        checkProfile("power-saver", true)
                        expect(SettingsService.powerTileProfile === "power-saver", "Battery pick not remembered")
                        PowerProfiles.profile = PowerProfile.Balanced
                    } else if (phase === 9) {
                        checkProfile("balanced", false)
                        expect(SettingsService.powerTileProfile === "power-saver", "External update overwrote target")
                        PowerProfiles.profile = PowerProfile.Performance
                    } else if (phase === 10) {
                        checkProfile("performance", true)
                        expect(choices()[2].chosen, "External update not pushed to detail")
                        PowerProfiles.profile = PowerProfile.Balanced
                        PowerProfiles.hasPerformanceProfile = false
                        SettingsService.set("powerTileProfile", "performance")
                    } else if (phase === 11) {
                        expect(choices().length === 2 && selector().options.length === 2, "Unsupported performance offered")
                        SystemService.setPowerProfile("performance")
                        expect(PowerProfiles.profile === PowerProfile.Balanced, "Unsupported profile written")
                        click(tile)
                    } else if (phase === 12) {
                        checkProfile("power-saver", true)
                        click(tile)
                        SettingsService.set("powerTileProfile", "balanced")
                    } else if (phase === 13) {
                        click(tile)
                    } else if (phase === 14) {
                        checkProfile("power-saver", true)
                        click(tile)
                        SettingsService.set("powerTileProfile", "invalid")
                    } else if (phase === 15) {
                        click(tile)
                    } else if (phase === 16) {
                        checkProfile("power-saver", true)
                        const control = selector()
                        const bounds = control.mapToItem(battery, 0, control.height)
                        expect(bounds.y <= battery.height - Theme.cardPadding + 1, "Battery selector exceeds declared card")
                        const parts = segments(control)
                        expect(Math.abs(parts[0].width - parts[1].width) < 1, "Stretched segments are not equal")
                        fullHeight = battery.height
                        BatteryService.healthKnown = false
                    } else if (phase === 17) {
                        expect(battery.height < fullHeight, "Health row retained its height")
                        fullHeight = battery.height
                        SystemService.ingest('{"wifi":null,"bluetooth":null,"powerProfile":null}')
                    } else if (phase === 18) {
                        expect(!selector().visible && !tile.available && !tile.expandable, "Missing daemon left controls available")
                        expect(choices().length === 0, "Absent daemon still offers profiles")
                        expect(battery.height === fullHeight - Theme.cardRowGap - Theme.segmentHeight, "Hidden selector retains card height")
                        const before = PowerProfiles.profile
                        click(tile); SystemService.setPowerProfile("balanced")
                        expect(PowerProfiles.profile === before, "Unavailable daemon received write")
                        expect(!tile.active && SystemService.powerProfile === "", "Absent daemon shows active profile")
                        modes.labelled = true; modes.stretch = true; modes.width = 380
                    } else if (phase === 19) {
                        const parts = segments(modes)
                        expect(parts.every(part => !part.iconOnly), "Labelled mode hides labels")
                        expect(Math.abs(parts[0].width - parts[1].width) < 1, "Labelled stretch unequal")
                        modes.labelled = false; modes.stretch = false
                    } else if (phase === 20) {
                        expect(segments(modes).every(part => part.iconOnly), "Icon mode not restored")
                        modes.options = [{id: "a", label: "Alpha"}, {id: "b", label: "Beta"}]
                    } else if (phase === 21) {
                        expect(segments(modes).every(part => !part.iconOnly && !part.glyph), "Text-only mode broken")
                        console.log("POWER_PROFILES_PASSED"); Qt.quit()
                    }
                    phase++
                } catch (error) { console.error(error); Qt.exit(1) }
            }
        }
    }
}
