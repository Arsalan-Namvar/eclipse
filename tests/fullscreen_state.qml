import QtQuick
import Quickshell
import "services"

ShellRoot {
    Timer {
        interval: 20
        repeat: true
        running: true
        property int phase: 0
        property int ticks: 0
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        onTriggered: {
            try {
                if (++ticks > 200) throw new Error("Fullscreen state did not refresh")
                if (!SettingsService.arrived) return
                if (phase === 0) {
                    HyprlandService.noteActive("fixture", 1)
                    // The initial client query must not depend on edge widgets.
                    expect(!DesktopService.coveredOn("fixture"), "Unexpected initial coverage")
                    phase = 1
                } else if (phase === 1 && HyprlandService.clients.length === 1) {
                    expect(!DesktopService.coveredOn("fixture"), "Ordinary window covers edge decorations")
                    HyprlandService.events.onRawEvent({name: "fullscreen", data: "1"})
                    phase = 2
                } else if (phase === 2 && HyprlandService.clients[0]?.fullscreen === 2) {
                    expect(DesktopService.coveredOn("fixture"), "Fullscreen window does not hide edge decorations")
                    HyprlandService.events.onRawEvent({name: "fullscreen", data: "0"})
                    phase = 3
                } else if (phase === 3 && HyprlandService.clients[0]?.fullscreen === 0) {
                    expect(!DesktopService.coveredOn("fixture"), "Edge decorations remain hidden after fullscreen")
                    console.log("FULLSCREEN_STATE_PASSED")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
