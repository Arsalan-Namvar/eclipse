// Invoked by test_workspace_state.py with isolated state and compositor IPC.
import QtQuick
import Quickshell
import "services"

ShellRoot {
    Timer {
        interval: 10
        running: true
        repeat: true
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        onTriggered: {
            if (!SettingsService.arrived) return
            stop()
            try {
                const custom = { "Shell · Open the notes": "alt + meta + left",
                    "Shell · Capture a region": "", "Shell · Open settings": "SUPER + ALT + S" }
                const resolved = SettingsService.migrateKeys(custom, SettingsService.currentKeymapVersion)
                expect(resolved["Screens · Focus the screen left"] === "", "Current profile leaves a conflicting default active")
                expect(resolved["Shell · Open the notes"] === custom["Shell · Open the notes"], "Custom chord lost")
                expect(resolved["Shell · Capture a region"] === "", "Explicit unbinding lost")
                expect(resolved["Shell · Open settings"] === custom["Shell · Open settings"], "Current customization remigrated")
                expect(custom["Screens · Focus the screen left"] === undefined, "Input mutated")
                const plain = SettingsService.migrateKeys({}, SettingsService.currentKeymapVersion)
                expect(plain["Screens · Focus the screen left"] === undefined, "No-profile default suppressed")
                const explicit = SettingsService.migrateKeys({ "Shell · Open the notes": "SUPER + ALT + left",
                    "Screens · Focus the screen left": "SUPER + ALT + left" }, SettingsService.currentKeymapVersion)
                expect(explicit["Screens · Focus the screen left"] === "SUPER + ALT + left", "Explicit saved chord discarded")
                SettingsService.set("workspaceMode", "screen")
                const normal = [
                    {id: 1, type: "normal", name: "1", monitor: "left", windows: 1},
                    {id: 11, type: "normal", name: "11", monitor: "right", windows: 2}
                ]
                HyprlandService.noteActive("left", 1)
                HyprlandService.noteActive("right", 11)
                for (const special of [
                    {type: "special", name: "special:scratchpad", monitor: "left", windows: 1},
                    {type: "special", name: "special:scratchpad", monitor: "right", windows: 1},
                    {id: -99, name: "special:scratchpad", monitor: "left", windows: 1}
                ]) {
                    HyprlandService.updateWorkspaces(normal.concat([special]))
                    expect(Number.isFinite(HyprlandService.span), "Scratchpad collapsed strip span")
                    expect(HyprlandService.named.length === 2, "Special workspace entered numbered list")
                    expect(JSON.stringify(HyprlandService.occupiedIds) === "[1,11]", "Wrong occupied slots")
                    expect(HyprlandService.activeOn("left") === 1, "Left active workspace lost")
                    expect(HyprlandService.activeOn("right") === 11, "Right active workspace lost")
                    expect(HyprlandService.isVisibleOn(1, "left"), "Left strip missing")
                    expect(HyprlandService.isVisibleOn(11, "right"), "Right strip missing")
                }
                HyprlandService.updateWorkspaces(normal)
                expect(Number.isFinite(HyprlandService.span), "Strip did not survive scratchpad removal")
                for (const workspace of [
                    {type: "special", name: "special:scratchpad"},
                    {id: -99, name: "special:scratchpad"}
                ]) {
                    HyprlandService.updateClients([
                        {mapped: true, address: "0x1", workspace: {id: 1, name: "1"}},
                        {mapped: true, address: "0x2", title: "old", workspace: workspace},
                        {mapped: true, address: "0x3", workspace: {name: "special:notes"}},
                        {mapped: false, address: "0x4", workspace: workspace}
                    ])
                    expect(HyprlandService.clientsOn(1).length === 1, "Numbered windows lost")
                    expect(HyprlandService.clients.length === 1, "Overlay leaked into numbered consumers")
                    expect(HyprlandService.specialClientsOf("special:scratchpad").length === 1, "Overlay missing or unmapped window counted")
                    expect(HyprlandService.scratchpads.includes("special:notes"), "Named occupied scratchpad missing")
                    HyprlandService.retitle("2,new,title")
                    expect(HyprlandService.specialClientsOf("special:scratchpad")[0].title === "new,title", "Overlay title not refreshed")
                }
                HyprlandService.updateClients([])
                expect(JSON.stringify(HyprlandService.scratchpads) === '["special:scratchpad"]', "Empty default drop target missing or stale named pad retained")
                console.log("WORKSPACE_STATE_PASSED")
                Qt.quit()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
