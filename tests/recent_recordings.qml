import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import "services"
import "theme"
import "components"
import "bar/island"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 700; implicitHeight: 650; visible: true
        property int completed: 0
        property int backed: 0
        property var entry: ControlsService.tileOf("record")
        QuickTile {
            id: tile
            width: 260; height: 75
            icon: window.entry.icon; label: window.entry.label; detail: window.entry.detail
            active: window.entry.active; available: window.entry.available; expandable: window.entry.expandable
            onToggled: window.entry.activate()
            onExpanded: page.visible = true
        }
        RecordDetail {
            id: page
            x: 10; y: 100
            width: RecorderService.panelWidth - 2 * Theme.panelPadding
            height: RecorderService.panelHeight - 2 * Theme.panelPadding
            visible: false
            onBack: { window.backed++; page.visible = false }
            onDone: { window.completed++; page.visible = false }
        }
        Process {
            id: fixture
            property bool finished: true
            property int code: 0
            function run(command) {
                finished = false
                fixture.command = ["recording-fixture", command]
                running = true
            }
            onExited: (exitCode, exitStatus) => { code = exitCode; finished = true }
        }
        TestCase { id: pointer; when: false }
        Timer {
            interval: 100; repeat: true; running: true
            property int phase: 0
            property int ticks: 0
            property real emptyHeight: 0
            function expect(ok, message) { if (!ok) throw new Error(message) }
            function all(item, predicate) {
                let result = predicate(item) ? [item] : []
                for (const child of item.children ?? []) result = result.concat(all(child, predicate))
                return result
            }
            function rows() { return all(page, item => typeof item.picked === "function") }
            function click(item) { expect(!!item, "Missing click target"); pointer.mouseClick(item, item.width / 2, item.height / 2) }
            function openPage() { pointer.mouseClick(tile, tile.width - 12, tile.height / 2) }
            function names() {
                let found = []
                for (let i = 0; i < RecorderService.recentShown; ++i)
                    found.push(RecorderService.takes.get(i, "fileName"))
                return found.join(",")
            }
            onTriggered: {
                try {
                    if (++ticks > 150) throw new Error("Recent recordings timed out at phase " + phase)
                    if (!SettingsService.arrived || !RecorderService.available || RecorderService.directory === "") return
                    if (Quickshell.env("FIXTURE_EXISTING") === "1") {
                        if (RecorderService.recentShown !== 1) return
                        expect(names() === "2026-01-06-120000.mp4", "Existing startup take missing")
                        if (phase === 0) { openPage(); phase++; return }
                        expect(rows().length === 2 && rows()[0].aside === "6.0 KiB", "Existing take absent from detail")
                        console.log("RECENT_RECORDINGS_PASSED"); Qt.quit(); return
                    }
                    if (!fixture.finished) return
                    expect(fixture.code === 0, "Filesystem fixture failed")
                    if (phase === 0) {
                        SettingsService.set("captureNames", "time")
                        expect(RecorderService.directory === Quickshell.env("FIXTURE_FOLDER"), "Ignored record.py directory")
                        expect(tile.expandable && window.entry.panel === "record", "Record chevron unavailable")
                        expect(RecorderService.recentShown === 0, "Uncreated directory not empty")
                        emptyHeight = RecorderService.panelHeight
                        openPage()
                    } else if (phase === 1) {
                        expect(page.visible && !RecorderService.recording, "Chevron started recording")
                        expect(all(page, item => item.text === "Nothing recorded yet" && item.visible).length === 1, "Missing empty message")
                        click(rows()[0])
                        expect(window.completed === 1 && !page.visible, "Folder activation did not close detail")
                        fixture.run("populate")
                    } else if (phase === 2) {
                        if (RecorderService.takes.count !== 6) return
                        expect(RecorderService.recentShown === 4, "More than four takes shown")
                        expect(names() === "2026-01-06-120000.mp4,2026-01-05-120000_impasto.mp4,2026-01-04-120000.mp4,2026-01-03-120000_impasto.mp4", "Mixed suffix order/filter wrong: " + names())
                        expect(RecorderService.panelHeight > emptyHeight, "List height not updated")
                        openPage()
                    } else if (phase === 3) {
                        expect(rows().length === 5, "Detail not capped at four takes plus folder")
                        expect(rows()[0].text === "6 Jan · 12:00" && rows()[0].aside === "6.0 KiB", "Missing date/size: " + rows()[0].text + " / " + rows()[0].aside)
                        click(rows()[0])
                        expect(window.completed === 2 && !page.visible, "Take activation did not close detail")
                        SettingsService.set("captureNames", "impasto")
                        fixture.run("create")
                    } else if (phase === 4) {
                        if (RecorderService.takes.count !== 7) return
                        expect(names().startsWith("2026-01-07-120000_impasto.mp4,2026-01-06-120000.mp4"), "Watcher missed new take or suffix preference hid old ones")
                        if (rows()[0].text !== "7 Jan · 12:00" || rows()[0].aside !== "7.0 KiB") return
                        fixture.run("remove")
                    } else if (phase === 5) {
                        if (RecorderService.takes.count !== 6) return
                        expect(names().startsWith("2026-01-06-120000.mp4"), "Watcher retained removed take")
                        openPage()
                        expect(page.visible, "Detail not open during file growth")
                        fixture.run("grow")
                    } else if (phase === 6) {
                        expect(RecorderService.takes.count === 6, "Size update changed the file count")
                        expect(page.visible, "File growth closed the detail")
                        if (rows()[0].aside !== "9.0 KiB") return
                        fixture.run("clear")
                    } else if (phase === 7) {
                        if (RecorderService.recentShown !== 0) return
                        openPage()
                    } else if (phase === 8) {
                        expect(rows().length === 1 && RecorderService.panelHeight === emptyHeight, "Empty state retained old rows/height")
                        const heading = all(page, item => typeof item.back === "function")[1]
                        // DetailHeading's left-hand arrow is the existing back control.
                        pointer.mouseClick(heading, 12, heading.height / 2)
                        expect(window.backed === 1 && !page.visible, "Back control did not return to controls")
                        console.log("RECENT_RECORDINGS_PASSED"); Qt.quit()
                    }
                    phase++
                } catch (error) { console.error(error); Qt.exit(1) }
            }
        }
    }
}
