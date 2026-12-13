import QtQuick
import QtTest
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    KeysWindow { id: window }
    FloatingWindow {
        id: islandHost
        visible: true
        implicitWidth: 620
        implicitHeight: 600
        KeysPanel { id: panel; anchors.fill: parent }
    }
    Timer {
        interval: 100
        running: true
        onTriggered: {
            try { test.exercise() }
            catch (error) { console.error(String(error) + "\n" + error.stack); Qt.exit(1) }
        }
    }
    TestCase {
        id: test
        parent: window.contentItem
        when: false
        function verify(value, message) { if (!value) throw new Error(message || "Verification failed") }
        function compare(a, b) { verify(a === b, `${a} != ${b}`) }
        function items(item) {
            let out = [item]
            for (const child of item.children ?? []) out = out.concat(items(child))
            return out
        }
        function input(item) { return items(item).find(child => typeof child.cursorPosition === "number") }
        function bind(description, key, modmask) { return { description, key, modmask: modmask ?? 64 } }
        function exercise() {
            const core = [bind("Shell · Open the launcher", "space"),
                bind("Workspaces · Focus workspace 1", "1"), bind("Workspaces · Focus workspace 2", "2"),
                bind("Session · Lid closed", "switch:on:Lid Switch"), bind("Shell · Unbound", "")]
            HyprlandService.binds = core
            wait(30)
            verify(!ShortcutService.sheetTabbed)
            compare(ShortcutService.sheetCount, 2)
            compare(ShortcutService.sheetGroups("workspace 2")[0].rows[0].caps.slice(-1)[0], "1…2")
            compare(ShortcutService.sheetFind("super + lau").filter(row => !row.heading)[0].action, "Open the launcher")
            const custom = [bind("Shell: Personal console", "Return"), bind("Personal utility", "F8", 4)]
            HyprlandService.binds = core.concat(custom)
            wait(30)
            verify(ShortcutService.sheetTabbed)
            compare(ShortcutService.tabCount("core"), 2)
            compare(ShortcutService.tabCount("custom"), 2)
            compare(ShortcutService.sheetGroups("console").length, 0)
            ShortcutService.sheetTab = "custom"
            wait(30)
            compare(ShortcutService.sheetGroups("shell return")[0].rows[0].action, "Personal console")
            compare(ShortcutService.sheetGroups("other utility")[0].rows[0].action, "Personal utility")
            compare(panel.shown, 2)
            const panelInput = input(panel)
            panelInput.text = "nonexistent"
            wait(20)
            compare(panel.shown, 0)
            panelInput.text = ""
            window.toggle()
            wait(60)
            verify(window.visible)
            compare(window.groups.length, 2)
            // The real compositor may enforce its title-based window rule.
            compare(window.columnCount, window.width < 900 ? 2 : 3)
            const field = input(window.contentItem)
            verify(field)
            field.forceActiveFocus()
            for (const code of [Qt.Key_C, Qt.Key_O, Qt.Key_N, Qt.Key_S, Qt.Key_O, Qt.Key_L, Qt.Key_E])
                keyClick(code)
            wait(20)
            compare(window.filter.toLowerCase(), "console")
            compare(window.groups[0].rows[0].action, "Personal console")
            keyClick(Qt.Key_Escape)
            wait(20)
            compare(window.filter, "")
            verify(window.visible)
            keyClick(Qt.Key_Escape)
            wait(20)
            verify(!window.visible && !window.shown)
            window.toggle()
            wait(30)
            verify(window.visible)
            window.visible = false
            wait(20)
            verify(!window.shown)
            HyprlandService.binds = custom
            wait(20)
            verify(!ShortcutService.sheetTabbed)
            compare(ShortcutService.sheetCount, 2)
            HyprlandService.binds = []
            wait(20)
            verify(!ShortcutService.sheetTabbed)
            compare(ShortcutService.sheetFind("").length, 0)
            window.toggle()
            wait(20)
            verify(items(window.contentItem).some(item => item.text === "Reading the keys…" && item.visible))
            window.shown = false
            islandHost.visible = false
            console.log("KEY_SHEET_PASSED")
            Qt.quit()
        }
    }
}
