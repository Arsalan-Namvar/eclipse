import QtQuick
import QtTest
import Quickshell
import "services"
import "settings"
import "bar/widgets"

ShellRoot {
    FloatingWindow {
        id: window
        visible: true
        width: 1100
        height: 900
        BarSection { id: section; width: parent.width; tab: "workspaces" }
        WorkspacesWidget { id: strip; y: 800; chromeless: true }
        WorkspacesWidget { id: preview; preview: true; y: 840; chromeless: true }
        TestCase {
            name: "WorkspaceApplications"
            when: window.visible && SettingsService.arrived
            function find(item, predicate) {
                if (predicate(item)) return item
                for (const child of item.children ?? []) {
                    const found = find(child, predicate)
                    if (found) return found
                }
                return null
            }
            function test_hold_numbers() {
                const row = find(section, item => item.label === "Numbers while Super is held")
                verify(row !== null)
                const toggle = find(row, item => item.checked !== undefined && item.toggled !== undefined)
                verify(toggle !== null)
                SettingsService.set("workspaceStyle", "roman")
                HyprlandService.superHeld = true
                compare(strip.style, "roman", "Disabled reveal must keep the selected style")
                mouseClick(toggle)
                compare(strip.style, "numbers")
                compare(preview.style, "roman", "Style preview must not follow the modifier")
                compare(SettingsService.workspaceStyle, "roman", "Reveal must not overwrite the saved style")
                HyprlandService.superHeld = false
                compare(strip.style, "roman", "Release must restore the selected style")
                HyprlandService.superHeld = true
                mouseClick(toggle)
                compare(strip.style, "roman", "Disabling during a hold must restore the style")
                HyprlandService.superHeld = false
                SettingsService.set("workspaceStyle", "dots")
            }
            function test_icons() {
                wait(150)
                const row = find(section, item => item.label === "Applications")
                verify(row !== null)
                const toggle = find(row, item => item.checked !== undefined && item.toggled !== undefined)
                verify(toggle !== null)
                HyprlandService.activeId = 1
                HyprlandService.activeByMonitor = ({})
                HyprlandService.clients = [
                    {class: "kitty", workspace: {id: 1}},
                    {class: "kitty", workspace: {id: 1}},
                    {class: "org.gnome.Nautilus", workspace: {id: 1}},
                    {class: "", initialClass: "org.kde.dolphin", workspace: {id: 1}},
                    {class: "eclipse-unknown-app", workspace: {id: 1}},
                    {class: "fifth-app", workspace: {id: 1}},
                    {class: "other-workspace", workspace: {id: 2}}
                ]
                compare(strip.appIcons.length, 0)
                mouseClick(toggle)
                compare(strip.appIcons.length, 4, "Duplicates, cap or workspace filtering failed")
                for (const icon of strip.appIcons) verify(icon.length > 0, "Missing fallback icon")
                for (const style of ["dots", "bars", "rings", "numbers", "roman", "kanji", "greek"]) {
                    strip.style = style
                    wait(250)
                    const slot = find(strip, item => item.workspaceId === 1 && item.icons !== undefined)
                    verify(slot !== null)
                    compare(slot.icons.length, 4)
                    const icons = []
                    function collect(item) {
                        if (item.modelData !== undefined && typeof item.modelData === "string") icons.push(item)
                        for (const child of item.children ?? []) collect(child)
                    }
                    collect(slot)
                    compare(icons.length, 4)
                    for (const icon of icons) {
                        verify(icon.width > 0 && icon.height > 0)
                        const point = icon.mapToItem(slot, 0, 0)
                        verify(point.x >= 0 && point.x + icon.width <= slot.width + 1,
                            style + " icon clipped horizontally")
                    }
                }
                HyprlandService.clients = [{class: "", workspace: {id: 1}},
                    {class: "kitty", workspace: {id: 2}}]
                compare(strip.appIcons.length, 0, "Empty class or foreign workspace displayed")
                HyprlandService.clients = [{class: "kitty", workspace: {id: 1}},
                    {class: "KITTY", workspace: {id: 1}}]
                compare(strip.appIcons.length, 1, "Case variants duplicated")
                mouseClick(toggle)
                compare(strip.appIcons.length, 0, "Disabled setting still draws icons")
                HyprlandService.clients = []
                mouseClick(toggle)
                compare(strip.appIcons.length, 0, "Empty workspace has icons")
                HyprlandService.clients = [{class: "kitty", workspace: {id: 1}}]
                compare(strip.appIcons.length, 1, "New window did not appear")
                HyprlandService.clients = []
                compare(strip.appIcons.length, 0, "Closed window remains")
                wait(500)
            }
            function test_scratchpad_indicators() {
                wait(150)
                const monitor = strip.screenName || HyprlandService.focusedMonitor || "eDP-1"
                HyprlandService.focusedMonitor = monitor
                HyprlandService.monitors = [{name: monitor, specialWorkspace: {name: ""}}]
                HyprlandService.specialClients = []
                compare(strip.specialNames.length, 0, "Empty hidden pads must not occupy the bar")
                HyprlandService.specialClients = [
                    {address: "0xabc", class: "kitty", workspace: {name: "special:music"}},
                    {address: "0xdef", class: "KITTY", workspace: {name: "special:music"}},
                    {address: "0x123", class: "eclipse-unknown-app", workspace: {name: "special:scratchpad"}}
                ]
                tryCompare(strip, "specialNames", ["special:music", "special:scratchpad"])
                compare(preview.specialNames.length, 0, "Settings previews must stay static")
                let music = find(strip, item => item.shortName === "music")
                verify(music !== null)
                compare(music.icons.length, 1, "Deduplicate app class case variants")
                verify(music.icons[0].length > 0)
                compare(music.opened, false)
                HyprlandService.monitors = [{name: monitor, specialWorkspace: {name: "special:music"}}]
                tryCompare(music, "opened", true)
                HyprlandService.specialClients = []
                tryCompare(strip, "specialNames", ["special:music"])
                music = find(strip, item => item.shortName === "music")
                verify(music !== null, "Open empty pad must remain hideable")
                compare(music.icons.length, 0, "Closed windows must disappear")
                HyprlandService.monitors = [{name: monitor, specialWorkspace: {name: ""}},
                    {name: "other", specialWorkspace: {name: "special:elsewhere"}}]
                tryCompare(strip, "specialNames", [])
                compare(strip.openSpecial, "", "Another monitor's open pad must not light this strip")
                HyprlandService.specialClients = [{address: "0x123", class: "kitty",
                    workspace: {name: "special:scratchpad"}}]
                wait(50)
                const pad = find(strip, item => item.shortName === "scratchpad")
                verify(pad !== null)
                SettingsService.set("language", "es")
                compare(pad.label, "Bloc auxiliar")
                SettingsService.set("language", "en")
                compare(pad.label, "Scratchpad")
                HyprlandService.specialClients = []
            }
            function cleanupTestCase() {
                console.log("WORKSPACE_APPS_FINISHED")
                Qt.quit()
            }
        }
    }
}
