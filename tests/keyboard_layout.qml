import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import "services"
import "bar/modules"
import "settings"
import "theme"

ShellRoot {
    id: root

    FileView { id: report; path: Quickshell.env("HOME") + "/keyboard-report.json" }
    FileView { id: hotplug; path: Quickshell.env("HOME") + "/keyboard-hotplug" }
    FileView { id: calls; path: Quickshell.env("HOME") + "/keyboard-calls.jsonl"; blockLoading: true }

    FloatingWindow {
        id: window
        visible: true
        implicitWidth: 1000
        implicitHeight: 780
        Module {
            id: detail
            moduleId: "keyboard"
            width: ModuleService.openSize("keyboard").width
            height: ModuleService.openSize("keyboard").height
        }
        LayoutEditor { id: editor; y: 380; width: 1000 }
    }

    Timer {
        interval: 100
        running: true
        onTriggered: {
            try {
                test.test_main_layout_and_card()
            } catch (error) {
                console.error(String(error) + "\n" + error.stack)
                Qt.exit(1)
            }
        }
    }

    TestCase {
        id: test
        name: "KeyboardLayout"
        when: false

        function verify(condition, message) {
            if (!condition) throw new Error(message || "Verification failed")
        }
        function compare(actual, expected, message) {
            if (actual !== expected) throw new Error((message || "Values differ") + `: ${actual} != ${expected}`)
        }
        function tryVerify(predicate, timeout) {
            let elapsed = 0
            while (!predicate() && elapsed < (timeout ?? 1500)) {
                wait(20)
                elapsed += 20
            }
            verify(predicate(), "Timed out: " + predicate.toString())
        }
        function tryCompare(item, key, value, timeout) {
            tryVerify(() => item[key] === value, timeout)
            compare(item[key], value, key)
        }

        function descendants(item) {
            let result = [item]
            for (const child of item.children ?? [])
                result = result.concat(descendants(child))
            return result
        }
        function device(changes) {
            return Object.assign({ name: "main keyboard; literal", main: true, layout: "us,us,ir",
                variant: ",intl,winkeys", active_keymap: "English (US, intl., with dead keys)", active_layout_index: 1 }, changes ?? {})
        }
        function write(devices, extra) {
            report.setText(JSON.stringify(Object.assign({ keyboards: devices }, extra ?? {})))
            wait(15)
        }
        function refresh(devices, extra) {
            write(devices, extra)
            KeyboardService.refresh()
            wait(140)
        }
        function commandLog() {
            calls.reload()
            wait(15)
            return calls.text().trim().split("\n").filter(line => line).map(line => JSON.parse(line))
        }
        function reads() { return commandLog().filter(argv => argv[0] === "devices").length }
        function switches() { return commandLog().filter(argv => argv[0] === "switchxkblayout") }
        function choices() { return descendants(detail).filter(item => typeof item.chosen === "boolean" && typeof item.picked === "function") }

        function test_main_layout_and_card() {
            tryVerify(() => SettingsService.arrived)
            // No fallback to a secondary keyboard when main has not arrived.
            refresh([device({main: false})])
            verify(!KeyboardService.available)
            compare(KeyboardService.layoutList.length, 0)
            // Startup settling picks up the late main without another event.
            write([device({main: false}), device()])
            tryCompare(KeyboardService, "keyboard", "main keyboard; literal", 1100)
            tryVerify(() => !KeyboardService.reading)
            compare(KeyboardService.activeIndex, 1)
            compare(KeyboardService.variants[0], "")
            compare(KeyboardService.layoutList[1].name, "English (US, intl., with dead keys)")
            compare(KeyboardService.layoutList[2].name, "Persian (Windows)")
            compare(ModuleService.valueOf("keyboard"), "US")
            verify(ModuleService.glyphOf("keyboard") !== "")
            verify(ModuleService.has("keyboard") && editor.catalogueIds.includes("keyboard"))
            verify(!editor.leftItems.concat(editor.rightItems).some(item => item.id === "keyboard"))
            const oldRight = editor.rightItems.length
            editor.heldFrom = "tray"
            editor.heldItem = {id: "keyboard", shape: "", figure: "", when: ""}
            editor.overSide = "right"
            editor.overIndex = oldRight
            editor.commit()
            wait(20)
            compare(editor.rightItems[oldRight].id, "keyboard")
            compare(choices().filter(item => item.chosen).length, 1)
            verify(choices()[1].chosen)

            wait(800) // allow the bounded startup settle burst to finish
            const before = reads()
            KeyboardService.handleEvent("activelayout", "other,Wrong, comma name")
            KeyboardService.handleEvent("activelayout", "malformed")
            wait(130)
            compare(reads(), before)
            compare(KeyboardService.layout, "English (US, intl., with dead keys)")
            write([device({active_layout_index: 0, active_keymap: "English (US)"})])
            KeyboardService.handleEvent("activelayout", "main keyboard; literal,English (US, intl., with dead keys)")
            compare(KeyboardService.layout, "English (US, intl., with dead keys)")
            tryCompare(KeyboardService, "activeIndex", 0)

            // Duplicate displayed names must use the installed API's index.
            refresh([device({layout: "us,us", variant: ",", active_keymap: "English (US)", active_layout_index: 1})])
            compare(KeyboardService.activeIndex, 1)
            refresh([device({layout: "us,us", variant: ",", active_keymap: "English (US)", active_layout_index: undefined})])
            compare(KeyboardService.activeIndex, -1)
            refresh([device({layout: "us,ir,us", variant: ",winkeys,", active_layout_index: 2})])
            compare(KeyboardService.variants.join("|"), "|winkeys|")
            compare(KeyboardService.layoutList[2].name, "English (US)")

            // Missing XKB entries retain a clear code+variant fallback.
            refresh([device({layout: "zz", variant: "custom", active_layout_index: 0})])
            compare(KeyboardService.layoutList[0].name, "ZZ (custom)")
            const names = KeyboardService.descriptions
            KeyboardService.descriptions = ({})
            refresh([device()])
            compare(KeyboardService.layoutList[0].name, "US")
            compare(KeyboardService.layoutList[1].name, "US (intl)")
            KeyboardService.descriptions = names
            refresh([device({name: "reloaded", layout: "ir,us", variant: "winkeys,", active_layout_index: 0})])
            write([device({name: "after reload", layout: "ir,us", variant: "winkeys,", active_layout_index: 1})])
            KeyboardService.handleEvent("configreloaded", "")
            tryCompare(KeyboardService, "keyboard", "after reload")
            compare(KeyboardService.activeIndex, 1)
            write([device({name: "hotplugged", active_layout_index: 2})])
            hotplug.setText("input event")
            tryCompare(KeyboardService, "keyboard", "hotplugged")

            // An event during an in-flight read must not be overwritten by
            // its old snapshot or silently lost when Process is already busy.
            write([device({name: "hotplugged", active_layout_index: 0})], {delay: 0.18})
            KeyboardService.refresh()
            tryVerify(() => KeyboardService.reading)
            wait(65)
            write([device({name: "hotplugged", active_layout_index: 2})])
            KeyboardService.handleEvent("activelayout", "hotplugged,Persian (Windows)")
            tryCompare(KeyboardService, "activeIndex", 2)
            tryVerify(() => !KeyboardService.reading)

            // Card clicks dispatch exactly one argv switch and display only
            // the compositor's confirmed group, never optimistic success.
            refresh([device({active_layout_index: 0, active_keymap: "English (US)"})])
            wait(30)
            mouseClick(choices()[1], 40, choices()[1].height / 2)
            tryCompare(KeyboardService, "activeIndex", 1)
            compare(switches().length, 1)
            compare(JSON.stringify(switches()[0]), JSON.stringify(["switchxkblayout", "main keyboard; literal", "1"]))
            KeyboardService.select(-1)
            KeyboardService.select(3)
            KeyboardService.select(1.5)
            KeyboardService.select("0")
            KeyboardService.select(NaN)
            KeyboardService.select(1)
            wait(100)
            compare(switches().length, 1)
            write([device({active_layout_index: 1})], {switchError: true})
            KeyboardService.select(0)
            tryVerify(() => KeyboardService.error !== "")
            compare(KeyboardService.activeIndex, 1)
            verify(descendants(detail).some(item => item.text === "Could not switch keyboard layout"))
            write([device({active_layout_index: 1})], {switchExit: true})
            KeyboardService.select(0)
            tryVerify(() => !KeyboardService.switching)
            verify(KeyboardService.error !== "")
            compare(KeyboardService.activeIndex, 1)

            // All choices remain reachable while the island has bounded size.
            refresh([device({layout: "us,ir,fr,de,es,it,gb,ru", variant: ",winkeys", active_layout_index: 0})])
            compare(ModuleService.openSize("keyboard").height, Theme.cardHeight(6, 0))
            const scroller = descendants(detail).find(item => item.contentHeight !== undefined && item.contentY !== undefined)
            verify(scroller !== undefined && scroller.contentHeight > scroller.height)
            scroller.contentY = scroller.contentHeight - scroller.height
            wait(20)
            const last = choices()[7]
            const position = last.mapToItem(scroller, 0, 0)
            verify(position.y >= 0 && position.y + last.height <= scroller.height + 1)

            refresh([])
            verify(!KeyboardService.available && !ModuleService.has("keyboard"))
            const count = switches().length
            KeyboardService.select(0)
            wait(90)
            compare(switches().length, count)
            report.setText("malformed json")
            KeyboardService.refresh()
            wait(140)
            verify(!KeyboardService.available)
            refresh([device({layout: "us,,ir"})])
            verify(!KeyboardService.available)
            report.setText("{}")
            KeyboardService.refresh()
            wait(140)
            verify(!KeyboardService.available)
            refresh([device()], {readError: true})
            verify(!KeyboardService.available)
            wait(800)
            const stopped = reads()
            wait(350)
            compare(reads(), stopped)
            console.log("KEYBOARD_LAYOUT_PASSED")
            Qt.quit()
        }
    }
}
