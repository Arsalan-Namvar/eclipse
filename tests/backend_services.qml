// Exercise the real service consumers with deterministic backend reports.
import QtQuick
import Quickshell
import Quickshell.Io
import "services"

ShellRoot {
    property var reports: null
    Process {
        command: ["cat", Quickshell.shellPath("backend-reports.json")]
        running: true
        stdout: StdioCollector {
            onStreamFinished: reports = JSON.parse(text)
        }
    }
    Timer {
        interval: 20
        repeat: true
        running: true
        function expect(condition, message) {
            if (!condition) throw new Error(message)
        }
        onTriggered: {
            if (!SettingsService.arrived || reports === null || LauncherService.applications.length === 0)
                return
            stop()
            try {
                const apps = LauncherService.search("eclipse fixture").filter(entry => entry.kind === "app")
                expect(apps.length === 1 && apps[0].name === "Eclipse Fixture", "Launcher lost repeated-key application")
                expect(apps[0].exec === "fixture --new", "Launcher kept obsolete Exec")
                WeatherService.take(JSON.stringify(reports.weather))
                expect(WeatherService.available && WeatherService.glyph === "󰖔", "Weather consumer lost night icon")
                expect(WeatherService.hourly[1].glyph === "󰖨", "Forecast day icon changed")
                LyricsService.take(JSON.stringify(reports.lyrics))
                expect(LyricsService.synced && LyricsService.lines[0].text === "First line", "Lyrics consumer lost timed line")
                expect(LyricsService.lines[0].t === 1, "Lyrics timestamp changed")
                console.log("BACKEND_SERVICES_PASSED")
                Qt.quit()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
