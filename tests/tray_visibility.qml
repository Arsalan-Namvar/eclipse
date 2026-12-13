import QtQuick
import QtTest
import Quickshell
import Quickshell.Io
import "services"
import "settings"

ShellRoot {
    id: root
    readonly property string fixtureId: "eclipse-tray-fixture"
    readonly property string mode: Quickshell.env("TRAY_TEST_MODE")
    property int loads: 0

    Connections {
        target: SettingsService.file
        function onLoaded() { root.loads++ }
    }

    Process {
        id: control
        property int exitCode: 0
        onExited: (code, status) => { exitCode = code }
    }

    FloatingWindow {
        implicitWidth: 1050
        implicitHeight: 2800
        visible: true

        BarSection {
            id: section
            width: 1000
            tab: "layout"
        }
        TestCase { id: pointer; when: false }
    }

    Timer {
        interval: 80
        repeat: true
        running: true
        property int phase: 0
        property int ticks: 0
        property int reloadsBefore: 0
        property double clickedAt: 0

        function expect(ok, message) {
            if (!ok) throw new Error(message)
        }
        function descendants(item, predicate) {
            let found = predicate(item) ? [item] : []
            for (const child of item.children ?? [])
                found = found.concat(descendants(child, predicate))
            return found
        }
        function rows() {
            return descendants(section, item => item.modelData !== undefined
                && item.modelData.id === root.fixtureId && item.shown !== undefined)
        }
        function toggle(row) {
            return descendants(row, item => item.checked !== undefined
                && typeof item.toggled === "function")[0]
        }
        function hidden() {
            return Array.from(SettingsService.trayHidden).includes(root.fixtureId)
        }
        function contains(items) {
            return items.some(item => item.id === root.fixtureId)
        }
        function state(shown) {
            expect(contains(TrayService.all), "Application disappeared from Settings list")
            expect(contains(TrayService.items) === shown, "Wrong bar visibility at phase " + phase
                + "; expected shown=" + shown + ", hidden=" + JSON.stringify(SettingsService.trayHidden))
            expect(hidden() === !shown, "Hidden preference disagrees with visibility")
            expect(rows().length === 1 && rows()[0].visible, "Hidden application has no Settings row")
            expect(toggle(rows()[0]).checked === shown, "Settings switch is stale")
        }
        function click() {
            const switchItem = toggle(rows()[0])
            expect(!!switchItem, "Missing tray switch")
            // Separate deliberate toggles from Qt's double-click gesture.
            clickedAt = Date.now()
            pointer.mouseClick(switchItem, switchItem.width / 2, switchItem.height / 2)
        }
        function invoke(method, args) {
            control.exitCode = 0
            control.command = ["gdbus", "call", "--session", "--dest", "org.eclipse.TrayFixture",
                "--object-path", "/Fixture", "--method", "org.eclipse.TrayFixture." + method]
                .concat((args ?? []).map(value => JSON.stringify(value)))
            control.running = true
        }
        function finish() {
            console.log("TRAY_VISIBILITY_PASSED", root.mode)
            Qt.quit()
        }
        onTriggered: {
            try {
                if (Date.now() - clickedAt < 450) return
                if (++ticks > 160) throw new Error("Tray visibility timed out at " + root.mode + ":" + phase)
                if (!SettingsService.arrived || control.running) return
                expect(control.exitCode === 0, "Fixture DBus command failed")
                expect(!TrayService.all.some(item => item.id === "eclipse-passive-fixture"),
                    "Passive fixture leaked into Settings")
                expect(!TrayService.items.some(item => item.id === "eclipse-passive-fixture"),
                    "Passive fixture leaked into the bar")

                if (root.mode === "visible") {
                    if (!contains(TrayService.all) || rows().length !== 1) return
                    state(true)
                    finish()
                    return
                }
                if (root.mode === "restore") {
                    if (!contains(TrayService.all) || rows().length !== 1) return
                    if (phase === 0) {
                        state(false)
                        click()
                        phase++
                    } else {
                        state(true)
                        finish()
                    }
                    return
                }

                if (phase === 0) {
                    if (!contains(TrayService.all) || rows().length !== 1) return
                    expect(SettingsService.trayHidden.length === 0, "Missing preference did not default to []")
                    state(true)
                    expect(rows()[0].label === "Eclipse tray fixture", "Tooltip title not used")
                    click()
                } else if (phase === 1) {
                    state(false)
                    click()
                } else if (phase === 2) {
                    state(true)
                    click()
                } else if (phase === 3) {
                    state(false)
                    invoke("SetStatus", ["Passive"])
                } else if (phase === 4) {
                    if (contains(TrayService.all) || rows().length !== 0) return
                    expect(!contains(TrayService.items), "Passive hidden icon remains visible")
                    expect(hidden(), "Becoming passive cleared the preference")
                    invoke("SetStatus", ["Active"])
                } else if (phase === 5) {
                    if (!contains(TrayService.all) || rows().length !== 1) return
                    state(false)
                    invoke("Unregister")
                } else if (phase === 6) {
                    if (contains(TrayService.all) || rows().length !== 0) return
                    expect(!contains(TrayService.items) && hidden(), "Unregister lost hidden preference")
                    invoke("Register")
                } else if (phase === 7) {
                    if (!contains(TrayService.all) || rows().length !== 1) return
                    state(false)
                    expect(rows()[0].label === "Eclipse tray fixture", "Re-registered row title is stale")
                    invoke("SetLabels", ["", "Fixture title"])
                } else if (phase === 8) {
                    if (rows()[0].label !== "Fixture title") return
                    state(false)
                    invoke("SetLabels", ["", ""])
                } else if (phase === 9) {
                    if (rows()[0].label !== root.fixtureId) return
                    state(false)
                    reloadsBefore = root.loads
                    SettingsService.file.reload()
                } else if (phase === 10) {
                    if (root.loads <= reloadsBefore) return
                    state(false)
                    expect(SettingsService.captureNames === "time" && SettingsService.weatherUnits === "u",
                        "Reload lost earlier settings additions")
                    finish()
                }
                phase++
            } catch (error) {
                console.error(root.mode + ":" + phase, error)
                Qt.exit(1)
            }
        }
    }
}
