import QtQuick
import QtTest
import Quickshell
import Quickshell.Wayland
import "bar"
import "services"

ShellRoot {
    Commands {}
    Component {
        id: hoverSource
        Item { width: 40; height: 24 }
    }
    Bar {
        id: bar
        live: true
        screen: Quickshell.screens[0]
    }
    BarReserve { id: reserve; screen: bar.screen }
    TestCase {
        id: revealTest
        when: false
        function verify(value, message) { if (!value) throw new Error(message) }
        function compare(actual, expected, message) {
            verify(actual === expected, (message || "Values differ") + ": " + actual + " != " + expected)
        }
        function exercise() {
            bar.island.state.transientActive = false
            bar.island.state.close()
            const source = hoverSource.createObject(bar.contentItem)
            ModuleService.showPeek(source, "Hover fixture")
            wait(20)
            ModuleService.hidePeek(source)
            source.destroy()
            wait(20)
            SettingsService.set("barAutohide", true)
            wait(350)
            verify(bar.away && bar.edgeArmed, "Hidden bar lost its reveal strip")
            compare(reserve.exclusiveZone, 0, "Autohide must give its band to windows")
            for (const style of ["grouped", "spread", "island", "bezel"]) {
                SettingsService.set("barStyle", style)
                bar.edgePeek = true
                wait(250)
                verify(!bar.away && !bar.zen, style + " did not reveal")
                compare(reserve.exclusiveZone, 0, "Reveal must not re-tile windows")
                bar.edgePeek = false
                wait(250)
                verify(bar.away, style + " did not retract")
            }
            bar.island.state.open("controls")
            wait(100)
            verify(bar.panelOpen && !bar.zen, "Panel must hold the bar visible")
            bar.island.state.close()
            wait(500)
            verify(bar.away, "Closed panel left the bar visible")
            OsdService.requested("", "Autohide readout", 0.5)
            wait(50)
            verify(bar.zen && !bar.away, "Readout must show only the island")
            bar.island.state.transientActive = false
            SettingsService.set("barHidden", true)
            verify(!bar.edgeArmed, "Manual zen must not arm pointer reveal")
            SettingsService.set("barHidden", false)
            DesktopService.editing = true
            verify(!bar.edgeArmed && bar.inert, "Edge editing must own input")
            DesktopService.editing = false
            LockService.locked = true
            verify(!bar.edgeArmed, "Lock must disable reveal")
            LockService.locked = false
            SettingsService.set("barEverywhere", false)
            bar.live = false
            verify(!bar.edgeArmed, "Unpainted bar must not claim input")
            bar.live = true
            HyprlandService.clients = [{workspace: {id: 1}, fullscreen: 2}]
            wait(50)
            verify(bar.covered && !bar.edgeArmed, "Fullscreen must disable reveal")
            HyprlandService.clients = []
            SettingsService.set("barAutohide", false)
            wait(350)
            verify(!bar.zen && !bar.edgeArmed, "Disabling must restore the normal bar")
            verify(reserve.exclusiveZone > 0, "Normal bar must restore its reserved band")
        }
    }
    Timer {
        interval: 25
        repeat: true
        running: true
        property int ticks: 0
        property int phase: 0
        property int since: 0
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        function covered(value) {
            HyprlandService.clients = value ? [{workspace: {id: 1}, fullscreen: 2}] : []
        }
        onTriggered: {
            try {
                if (++ticks > 200) throw new Error("Fullscreen bar lifecycle timed out")
                if (!SettingsService.arrived) return
                if (phase === 0) {
                    SettingsService.set("barHidden", false)
                    HyprlandService.noteActive(bar.screen.name, 1)
                    covered(true)
                    phase = 1
                    since = ticks
                } else if (phase === 1 && ticks - since > 15) {
                    OsdService.requested("", "Fullscreen readout", 0.5)
                    phase = 2
                } else if (phase === 2) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Overlay,
                        "Fullscreen readout remains below the fullscreen window")
                    expect(bar.zen, "Clock and side capsules are not hidden in fullscreen")
                    bar.island.state.transientActive = false
                    phase = 3
                } else if (phase === 3) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Overlay,
                        "Readout lowered before its exit animation finished")
                    bar.island.state.open("controls")
                    phase = 4
                } else if (phase === 4) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Top,
                        "Panel inherited readout overlay priority")
                    bar.island.state.close()
                    phase = 5
                    since = ticks
                } else if (phase === 5 && ticks - since > 15) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Top,
                        "Bar remained overlay after exit")
                    OsdService.requested("", "Second readout", 0.5)
                    phase = 6
                } else if (phase === 6) {
                    NotificationService.current = fakeNotification
                    phase = 7
                } else if (phase === 7) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Top,
                        "Notification inherited readout overlay priority")
                    NotificationService.dismiss()
                    bar.island.state.transientActive = false
                    bar.island.state.open("auth")
                    phase = 8
                } else if (phase === 8) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Overlay,
                        "Authentication no longer rises above fullscreen")
                    bar.island.state.close()
                    covered(false)
                    OsdService.requested("", "Normal readout", 0.5)
                    phase = 9
                } else if (phase === 9) {
                    expect(bar.WlrLayershell.layer === WlrLayer.Top,
                        "Normal readout unnecessarily raises the bar")
                    expect(!bar.zen, "Bar did not leave fullscreen mode")
                    stop()
                    revealTest.exercise()
                    console.log("FULLSCREEN_BAR_PASSED")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
    QtObject {
        id: fakeNotification
        property int id: 999
        property string appName: "Fixture"
        property string summary: "Notification"
        property string body: "Must stay below fullscreen"
        property string image: ""
        property string appIcon: ""
        property string desktopEntry: ""
        property int urgency: 1
        property var actions: []
        signal closed(int reason)
    }
}
