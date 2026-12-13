pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../theme"

Singleton {
    id: root

    property int watchers: 0
    property var sessions: []
    property string selectedId: ""
    property var lastSelected: null
    property string error: ""

    // Hosts need their final shape before loading the panel. Keep this shared
    // by the island and module detail rather than reserving a full empty page.
    readonly property int panelWidth: 520
    readonly property int sessionRows: Math.min(3, root.sessions.length)
    readonly property int sessionListHeight: root.sessionRows * 54
        + Math.max(0, root.sessionRows - 1) * 6
    readonly property int panelHeight: 40 + 36 + 12 + root.sessionListHeight
        + (root.error !== "" ? 44 : 0)
        + (root.selected !== null ? 304 : root.sessions.length > 0 ? 64 : 76)
    readonly property var selected: {
        const row = root.sessions.find(entry => entry.id === root.selectedId)
        return row ?? root.lastSelected
    }
    readonly property string state: {
        if (!root.selectedId)
            return "Choose a session"
        if (!root.sessions.some(entry => entry.id === root.selectedId))
            return "disconnected"
        return root.selected?.state ?? "disconnected"
    }
    readonly property real contextFraction: root.selected?.context?.percent !== null
        && root.selected?.context?.percent !== undefined
        ? Math.max(0, Math.min(1, root.selected.context.percent / 100)) : 0
    readonly property string figure: !root.selectedId ? "OMP"
        : root.state === "disconnected" ? Tr.tIn("omp", root.state)
        : typeof root.selected?.context?.percent === "number" ? `${Math.round(root.selected.context.percent)}%` : Tr.tIn("omp", root.state)

    function select(id: string): void {
        const row = root.sessions.find(entry => entry.id === id)
        if (!row)
            return
        root.selectedId = id
        root.lastSelected = row
    }

    function subscribe(): void {
        root.watchers += 1
        root.refresh()
    }

    function release(): void {
        root.watchers = Math.max(0, root.watchers - 1)
    }

    function refresh(): void {
        if (!query.running)
            query.running = true
    }

    function launch(): void {
        Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/omp-launch.sh"), "--general"])
    }

    function count(value: var): string {
        return typeof value === "number" && isFinite(value) ? Math.round(value).toLocaleString(Qt.locale(Tr.language), "f", 0) : Tr.t("Unavailable")
    }

    readonly property Timer poller: Timer {
        interval: 2000
        repeat: true
        running: root.watchers > 0
        onTriggered: root.refresh()
    }

    function receive(report: var): void {
        const rows = report.sessions ?? []
        const chosen = rows.find(entry => entry.id === root.selectedId)
        if (chosen?.state === "ended") {
            root.selectedId = ""
            root.lastSelected = null
        } else if (chosen) {
            root.lastSelected = chosen
        }
        root.sessions = rows.filter(entry => entry.state !== "ended")
        root.error = report.error ?? ""
    }

    readonly property Process query: Process {
        command: ["python3", Quickshell.shellPath("scripts/omp_status.py")]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.receive(JSON.parse(text))
                } catch (error) {
                    root.error = "Cannot read OMP status"
                    root.sessions = []
                }
            }
        }
    }
}
