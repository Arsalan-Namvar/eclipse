import QtQuick
import QtTest
import Quickshell
import "bar"
import "bar/island/controls"
import "services"
ShellRoot {
    Bar { id: bar; live: true; screen: Quickshell.screens[0] }
    FloatingWindow {
        id: window
        implicitWidth: 700; implicitHeight: 260; visible: true
        BlockFace {
            id: media
            width: (parent.width - 10) / 2; height: parent.height
            blockId: "media"; size: "2x3"
            onPanelRequested: panel => bar.island.open(panel)
        }
        BlockFace {
            id: weather
            x: media.width + 10; width: media.width; height: parent.height
            blockId: "weather"; size: "2x3"
            onPanelRequested: panel => bar.island.open(panel)
        }
        TestCase { id: pointer; when: false }
        Timer {
            // Separate deliberate card clicks from Qt's double-click gesture.
            interval: 450; repeat: true; running: true
            property int phase: 0
            property int ticks: 0
            function expect(condition, message) { if (!condition) throw new Error(message) }
            function find(item, predicate) {
                if (predicate(item)) return item
                for (const child of item.children ?? []) {
                    const found = find(child, predicate)
                    if (found) return found
                }
                return null
            }
            function click(item) {
                expect(item !== null, "Missing clickable card content")
                const point = item.mapToItem(null, item.width / 2, item.height / 2)
                expect(point.x >= 0 && point.x < window.width && point.y >= 0 && point.y < window.height,
                    "Pointer target lies outside the compositor-allocated test window")
                pointer.mouseClick(item, item.width / 2, item.height / 2)
            }
            onTriggered: {
                try {
                    if (++ticks > 80) throw new Error("Card navigation timed out")
                    if (!SettingsService.arrived) return
                    if (phase === 0) {
                        bar.island.open("controls")
                        WeatherService.available = false
                    } else if (phase === 1) {
                        click(weather)
                        expect(bar.island.state.openPanel === "controls", "Unavailable weather closed controls")
                        WeatherService.available = true
                    } else if (phase === 2) {
                        click(weather)
                    } else if (phase === 3) {
                        expect(ModuleService.openId === "weather" && bar.island.state.openPanel === "module", "Weather click did not open its detail")
                        bar.island.open("controls")
                        ModuleService.close()
                    } else if (phase === 4) {
                        click(find(media, item => item.width === 58 && item.height === 58))
                    } else if (phase === 5) {
                        expect(ModuleService.openId === "media" && bar.island.state.openPanel === "module", "Cover click did not open media detail")
                        bar.island.open("controls")
                        ModuleService.close()
                    } else if (phase === 6) {
                        click(find(media, item => item.icon === "󰐊" && typeof item.clicked === "function"))
                        expect(MediaService.toggles === 1, "Playback button did not control player")
                        expect(bar.island.state.openPanel === "controls" && ModuleService.openId === "", "Playback button navigated")
                    } else if (phase === 7) {
                        click(find(media, item => item.icon === "󰒮" && typeof item.clicked === "function"))
                        click(find(media, item => item.icon === "󰒭" && typeof item.clicked === "function"))
                        expect(MediaService.previousCalls === 1 && MediaService.nextCalls === 1, "Track controls did not reach player")
                        expect(ModuleService.openId === "", "Track controls navigated")
                        media.enabled = false
                        weather.enabled = false
                    } else if (phase === 8) {
                        click(weather)
                        click(find(media, item => item.width === 58 && item.height === 58))
                        expect(ModuleService.openId === "", "Disabled editing card navigated")
                        console.log("CARD_NAVIGATION_PASSED")
                        Qt.quit()
                    }
                    phase++
                } catch (error) {
                    console.error(error)
                    Qt.exit(1)
                }
            }
        }
    }
}
