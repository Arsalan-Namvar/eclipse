import QtQuick
import QtTest
import Quickshell
import "services"
import "components"
import "bar/island"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 850; implicitHeight: 650; visible: true
        property int toggles: 0
        property int menus: 0
        QuickTile {
            id: tile
            width: 280; height: 75
            label: "Fixture"; detail: "State"; expandable: true
            onToggled: window.toggles++
            onExpanded: window.menus++
        }
        ControlsPanel {
            id: panel
            x: 300; width: 540; height: 600
        }
        TopRowEditor {
            id: editor
            y: 120; width: 280
        }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 60; repeat: true; running: true
            property int phase: 0
            property int ticks: 0
            property string originalSides: ""
            function expect(ok, message) { if (!ok) throw new Error(message) }
            function texts(item) {
                let result = item.visible && typeof item.text === "string" ? [item.text] : []
                for (const child of item.children ?? []) result = result.concat(texts(child))
                return result
            }
            function click(x) { pointer.mouseClick(tile, x, tile.height / 2) }
            function piece(item, name) {
                if (item.pieceId === name) return item
                for (const child of item.children ?? []) {
                    const found = piece(child, name)
                    if (found) return found
                }
                return null
            }
            function drag(name, x) {
                const target = piece(editor, name)
                expect(!!target, "Missing drag target " + name)
                pointer.mousePress(target, target.width / 2, target.height / 2)
                pointer.mouseMove(editor, x, 20)
                expect(isFinite(editor.markX) && editor.markX >= 0, "Drag marker lost its position")
                pointer.mouseRelease(editor, x, 20)
            }
            onTriggered: {
                try {
                    if (++ticks > 80) throw new Error("Settings never arrived")
                    if (!SettingsService.arrived) return
                    if (phase === 0) {
                        originalSides = JSON.stringify(ControlsService.topSides)
                        drag("lock", 260)
                        expect(ControlsService.topSides.left.length === 0
                            && ControlsService.topSides.right.join(",") === "notes,lock", "Cross-side drop lost ordering")
                        drag("lock", 20)
                        expect(JSON.stringify(ControlsService.topSides) === originalSides, "Return drop changed order")
                        click(140); click(29); click(270)
                        expect(window.toggles === 2 && window.menus === 1, "Default click routing changed")
                        SettingsService.set("tileMenuOnLabel", true)
                        click(140); click(29); click(270)
                        expect(window.toggles === 3 && window.menus === 3, "Split click routing duplicated or lost an action")
                        tile.available = false
                        click(140); click(29); click(270)
                        expect(window.toggles === 3 && window.menus === 3, "Unavailable tile acted")
                        tile.available = true; tile.expandable = false
                        click(140); click(29)
                        expect(window.toggles === 5 && window.menus === 3, "Non-menu tile stopped toggling")
                        SettingsService.set("controlsClock", true)
                        SettingsService.set("controlsBattery", true)
                    } else if (phase === 1) {
                        expect(texts(panel).indexOf("73%") >= 0, "Battery percentage missing")
                        expect(texts(panel).some(text => /^\d{2}:\d{2}$/.test(text)), "Clock missing")
                        expect(JSON.stringify(ControlsService.topSides) === originalSides, "Readouts moved buttons")
                        expect(ControlsService.rowHeight === 64, "Readouts crowd buttons")
                        BatteryService.available = false
                    } else if (phase === 2) {
                        expect(texts(panel).indexOf("73%") < 0, "Unavailable battery shown")
                        SettingsService.set("controlsClock", false)
                    } else if (phase === 3) {
                        expect(ControlsService.rowHeight === 28, "Readout space retained")
                        SettingsService.set("centreTop", {left: [], right: []})
                    } else if (phase === 4) {
                        expect(!ControlsService.topShown, "Empty top row retained")
                        SettingsService.set("controlsClock", true)
                        SettingsService.set("clockShowsSeconds", true)
                    } else if (phase === 5) {
                        expect(ControlsService.topShown && ControlsService.rowHeight === 28, "Clock-only row not sized")
                        expect(texts(panel).some(text => /^\d{2}:\d{2}:\d{2}$/.test(text)), "Seconds not followed")
                        ControlsService.edit(true)
                    } else if (phase === 6) {
                        expect(ControlsService.topShown && ControlsService.rowHeight === 28, "Editing row unavailable")
                        expect(!texts(panel).some(text => /^\d{2}:\d{2}/.test(text)), "Readout overlays editor")
                        ControlsService.edit(false)
                        BatteryService.available = true
                    } else if (phase === 7) {
                        expect(texts(panel).indexOf("73%") >= 0, "Battery did not return")
                    } else {
                        console.log("CONTROLS_READOUTS_PASSED")
                        Qt.quit()
                    }
                    phase++
                } catch (error) { console.error(error, error.stack); Qt.exit(1) }
            }
        }
    }
}
