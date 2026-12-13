import QtQuick
import Quickshell
import Quickshell.Io
import "services"

ShellRoot {
    id: root
    property int phase: 0
    property int ticks: 0

    function expect(ok, reason) {
        if (!ok) {
            console.error(reason)
            Qt.exit(1)
        }
        return ok
    }

    FileView { id: reports; path: Quickshell.shellPath("reports.json") }
    FileView { id: release; path: Quickshell.shellPath("release") }

    Component.onCompleted: {
        ThemeService.dynamicColors = { accent: "#112233" }
        SettingsService.themeTargets = []
        SettingsService.fontMono = "First Font"
        SettingsService.arrived = true
    }

    Timer {
        interval: 20
        repeat: true
        running: true
        onTriggered: {
            if (++root.ticks > 200) {
                console.error("Palette queue timed out")
                Qt.exit(1)
                return
            }
            reports.reload()
            let records
            try { records = JSON.parse(reports.text()) } catch (_) { return }
            if (root.phase === 0 && records.length === 1) {
                if (!root.expect(records[0].settings.themeTargets.length === 0,
                                 "First push ignored live opt-outs")) return
                // These changes happen while the first writer is held open.
                SettingsService.themeTargets = ["terminal"]
                SettingsService.fontMono = "Intermediate Font"
                ThemeService.dynamicColors = { accent: "#445566" }
                ThemeService.setTheme("adaptive", false)
                SettingsService.themeTargets = ["terminal", "strata"]
                SettingsService.fontMono = "Current Font"
                ThemeService.dynamicColors = { accent: "#aabbcc" }
                ThemeService.setTheme("adaptive", false)
                release.setText("go")
                root.phase = 1
            } else if (root.phase === 1 && records.length >= 2 && !ThemeService.terminalProcess.running) {
                const latest = records[records.length - 1]
                if (!root.expect(records.length === 2, "Competing palette/settings writers were launched")) return
                if (!root.expect(latest.action === "push-terminal-palette", "Queued palette was lost to a font update")) return
                if (!root.expect(latest.colors.accent === "#aabbcc", "Queued push used stale palette")) return
                if (!root.expect(latest.settings.fontMono === "Current Font", "Queued push used stale font")) return
                if (!root.expect(JSON.stringify(latest.settings.themeTargets) === '["terminal","strata"]',
                                 "Re-enabled target used stale unwritten settings")) return
                console.log("PALETTE_UPDATES_PASSED")
                Qt.exit(0)
            }
        }
    }
}
