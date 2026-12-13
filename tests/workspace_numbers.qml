// Real settings row and number consumers, with a deterministic three-screen topology.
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
        WorkspacesWidget { id: strip; visible: false }
        TestCase {
            name: "WorkspaceNumbers"
            when: window.visible && SettingsService.arrived
            function find(item, predicate) {
                if (predicate(item)) return item
                for (const child of item.children ?? []) {
                    const found = find(child, predicate)
                    if (found) return found
                }
                return null
            }
            function test_numbers() {
                compare(SettingsService.workspaceNumbers, "block")
                SettingsService.set("workspaceMode", "screen")
                const row = find(section, item => item.label === "Workspace numbers")
                verify(row !== null, "Workspace numbers row missing")
                const control = find(row, item => item.options?.some(option => option.id === "real"))
                verify(control !== null, "Workspace numbers choices missing")
                verify(!row.locked)
                const before = HyprlandService.screensText
                HyprlandService.noteActive("right", 13)
                HyprlandService.updateWorkspaces([{id: 13, monitor: "right", windows: 1},
                    {id: 33, monitor: "right", windows: 1}])
                const active = JSON.stringify(HyprlandService.activeByMonitor)
                const occupied = JSON.stringify(HyprlandService.occupiedIds)
                for (const [monitor, base] of [["left", 0], ["right", 10], ["third", 20]]) {
                    for (const offset of [1, 3, 10])
                        compare(HyprlandService.numberOn(base + offset, monitor), offset)
                    compare(HyprlandService.numberOn(33, monitor), 33)
                }
                compare(HyprlandService.numberOn(13, "third"), 13)
                const real = find(control, item => item.modelData?.id === "real")
                verify(real !== null)
                mouseClick(real)
                compare(SettingsService.workspaceNumbers, "real")
                for (const [monitor, base] of [["left", 0], ["right", 10], ["third", 20]])
                    for (const offset of [1, 3, 10])
                        compare(HyprlandService.numberOn(base + offset, monitor), base + offset)
                for (const [style, expected] of [["numbers", "23"], ["roman", "XXIII"],
                        ["kanji", "二十三"], ["greek", "ψ"]]) {
                    strip.style = style
                    compare(strip.glyphOf(HyprlandService.numberOn(23, "third")), expected)
                }
                compare(HyprlandService.screensText, before, "Presentation rewrote keyboard routing")
                compare(JSON.stringify(HyprlandService.activeByMonitor), active, "Presentation changed focus")
                compare(JSON.stringify(HyprlandService.occupiedIds), occupied, "Presentation moved windows")
                verify(HyprlandService.isVisibleOn(33, "right"), "Foreign workspace vanished")
                verify(!("workspaceNumbers" in SettingsService.snapshot()), "Preference leaked into export")
                verify(!("workspaceNumbers" in SettingsService.complete({workspaceNumbers: "block"})),
                    "Imported profile contains machine preference")
                verify(SettingsService.adopt({workspaceNumbers: "block", workspaceStyle: "roman"}))
                compare(SettingsService.workspaceNumbers, "real", "Profile replaced machine preference")
                SettingsService.reset()
                compare(SettingsService.workspaceNumbers, "real", "Reset replaced machine preference")
                SettingsService.set("workspaceMode", "shared")
                verify(row.locked)
                verify(row.reason.length > 0, "Locked preference has no reason")
                verify(!control.enabled)
                const block = find(control, item => item.modelData?.id === "block")
                mouseClick(block)
                compare(SettingsService.workspaceNumbers, "real", "Locked control changed preference")
                for (const monitor of ["left", "right", "third"])
                    for (const id of [1, 13, 23, 33])
                        compare(HyprlandService.numberOn(id, monitor), id)
                SettingsService.set("workspaceMode", "screen")
                verify(control.enabled)
                mouseClick(block)
                compare(SettingsService.workspaceNumbers, "block")
                compare(HyprlandService.numberOn(23, "third"), 3)
                strip.style = "roman"
                compare(strip.glyphOf(HyprlandService.numberOn(23, "third")), "III")
                SettingsService.set("workspaceMode", "shared")
                for (const monitor of ["left", "right", "third"])
                    for (const id of [1, 13, 23, 33])
                        compare(HyprlandService.numberOn(id, monitor), id)
                SettingsService.set("workspaceMode", "screen")
                SettingsService.set("workspaceNumbers", "real")
                wait(500)
            }
            function cleanupTestCase() {
                console.log("WORKSPACE_NUMBERS_FINISHED")
                Qt.quit()
            }
        }
    }
}
