import QtQuick
import Quickshell
import Quickshell.Io
import "services"

ShellRoot {
    id: root
    property var restoredEntry: null
    property var liveEntry: null
    // Construct the singleton before the first timer tick; its desktop scan
    // publishes results on the event loop independently of settings/history.
    readonly property var desktopApplications: DesktopEntries.applications
    FileView { id: launches; blockAllReads: true; printErrors: false; path: Quickshell.env("ECLIPSE_NOTIFICATION_LAUNCHES") }
    function launchCount(): int {
        launches.reload()
        return launches.text().trim().split("\n").filter(line => line !== "").length
    }
    function expect(condition, message) {
        if (!condition) throw new Error(message)
    }
    function senderEdges(): void {
        const known = {live: false, desktopEntry: "org.eclipse.NotifySender.desktop", appName: "Unregistered label"}
        expect(NotificationService.senderEntry(known.desktopEntry, known.appName)?.id === "org.eclipse.NotifySender",
            "Explicit desktop entry was not resolved")
        expect(NotificationService.senderEntry("missing-entry", "Eclipse Regression Sender")?.id === "org.eclipse.NotifySender",
            "Missing desktop entry prevented app-name fallback")
        expect(NotificationService.iconOf("", known.appName, known.desktopEntry) === Quickshell.env("ECLIPSE_NOTIFICATION_ICON"),
            "Sender desktop icon was not resolved")
        expect(NotificationService.siteIcon("not a host\nmessage") === "", "Arbitrary body became a site icon")
        expect(!NotificationService.opens(null) && !NotificationService.open(null), "Empty entry was actionable")
        const unknown = {live: false, appName: "eclipse-unknown-regression-sender"}
        expect(!NotificationService.opens(unknown) && !NotificationService.open(unknown), "Unknown sender was actionable")
        HyprlandService.clients = [
            {address: "0xprefix", class: "NotifySenderWindow-extra", focusHistoryID: 0},
            {address: "0xolder", class: "NotifySenderWindow", focusHistoryID: 4},
            {address: "0xrecent", class: "changed", initialClass: "NotifySenderWindow", focusHistoryID: 1}
        ]
        expect(NotificationService.senderWindow(known.desktopEntry, known.appName)?.address === "0xrecent",
            "Sender did not choose its most recently focused exact window")
        HyprlandService.focusedAddress = "0xolder"
        expect(NotificationService.senderWindow(known.desktopEntry, known.appName)?.address === "0xolder",
            "Sender did not prefer its currently focused window")
        expect(NotificationService.open(known), "Known sender with a window could not open")
        HyprlandService.focusedAddress = ""
        HyprlandService.clients = [{address: "0xunknown", class: unknown.appName}]
        expect(NotificationService.opens(unknown) && NotificationService.open(unknown), "Uninstalled sender's window could not open")
        HyprlandService.clients = [{address: "0xwrong", class: "NotifySenderWindow-extra"}]
        expect(NotificationService.senderWindow(known.desktopEntry, known.appName) === null,
            "Prefix collision focused another application")
        HyprlandService.clients = []
        HyprlandService.specialClients = [{address: "0xspecial", class: "NotifySenderWindow", workspace: {name: "special:scratchpad"}}]
        HyprlandService.monitors = [{specialWorkspace: {name: "special:scratchpad"}}]
        expect(NotificationService.senderWindow(known.desktopEntry, known.appName)?.address === "0xspecial",
            "Special-workspace sender was not found")
        expect(NotificationService.open(known), "Visible special-workspace sender could not open")
        HyprlandService.monitors = []
        expect(NotificationService.open(known), "Hidden special-workspace sender could not open")
        HyprlandService.specialClients = []
    }
    Process {
        id: sender
        property bool shortLived: false
        property bool withAction: true
        command: ["gdbus", "call", "--session", "--dest", "org.freedesktop.Notifications",
            "--object-path", "/org/freedesktop/Notifications", "--method", "org.freedesktop.Notifications.Notify",
            "Unregistered label", "0", "", "History action", "Disposable notification",
            withAction ? "['default', 'Open']" : "[]",
            shortLived ? "{'transient': <true>}" : "{'desktop-entry': <'org.eclipse.NotifySender'>}", "50"]
    }
    Timer {
        interval: 20
        repeat: true
        running: true
        property int ticks: 0
        property int phase: 0
        property int elapsed: 0
        onTriggered: {
            try {
                if (++ticks > 250) throw new Error("Notification lifecycle timed out")
                if (!SettingsService.arrived || !NotificationService.restored) return
                if (!root.desktopApplications.values.some(app => app.id === "org.eclipse.NotifySender")) return
                if (phase === 0 && Quickshell.env("ECLIPSE_NOTIFICATION_RESTORE") === "1") {
                    root.expect(NotificationService.history.length === 1, "Saved history did not survive restart")
                    const entry = NotificationService.history[0]
                    root.expect(!entry.live && entry.desktopEntry === "org.eclipse.NotifySender", "Saved sender identity did not survive restart")
                    root.expect(NotificationService.openOf(entry) === null, "Restored history retained a live action")
                    root.expect(NotificationService.opens(entry) && NotificationService.open(entry), "Restarted history cannot launch sender")
                    phase = 20
                    elapsed = ticks
                } else if (phase === 20 && ticks - elapsed > 5) {
                    root.expect(root.launchCount() === 3, "Restarted sender did not launch exactly once")
                    NotificationService.clearHistory()
                    root.expect(NotificationService.history.length === 0, "Restored history clear failed")
                    console.log("NOTIFICATION_HISTORY_RESTORED")
                    Qt.quit()
                } else if (phase === 0) {
                    root.expect(NotificationService.history.length === 1, "Seeded history was not restored")
                    root.restoredEntry = NotificationService.history[0]
                    root.expect(!root.restoredEntry.live, "Restored entry retained its stale live flag")
                    root.expect(root.restoredEntry.desktopEntry === "org.eclipse.NotifySender", "Restored desktop entry lost")
                    root.senderEdges()
                    sender.running = true
                    phase = 1
                } else if (phase === 1 && NotificationService.history.length === 2) {
                    root.liveEntry = NotificationService.history[0]
                    root.expect(root.liveEntry.desktopEntry === "org.eclipse.NotifySender", "Live desktop entry was not recorded")
                    // A restored ID may collide with the daemon's new ID sequence.
                    root.restoredEntry.id = root.liveEntry.id
                    root.expect(NotificationService.openOf(root.restoredEntry) === null, "Restored ID matched live notification")
                    root.expect(NotificationService.opens(root.restoredEntry) && NotificationService.open(root.restoredEntry),
                        "Restored sender could not launch")
                    phase = 2
                    elapsed = ticks
                } else if (phase === 2 && ticks - elapsed > 10) {
                    root.expect(root.launchCount() === 1, "Focus path launched or restored path failed to launch")
                    root.expect(!NotificationService.active, "Popup did not time out")
                    root.expect(NotificationService.defaultAction(NotificationService.openOf(root.liveEntry)) !== null,
                        "Popup timeout destroyed the history action")
                    root.expect(NotificationService.open(root.liveEntry), "History action cannot be invoked")
                    phase = 3
                    elapsed = ticks
                } else if (phase === 3 && ticks - elapsed > 5) {
                    root.expect(root.launchCount() === 1, "Live default action launched sender instead")
                    root.expect(NotificationService.openOf(root.liveEntry) === null, "Live default action was not invoked")
                    NotificationService.clearHistory()
                    sender.shortLived = true
                    sender.running = true
                    phase = 4
                    elapsed = ticks
                } else if (phase === 4 && !sender.running && ticks - elapsed > 10) {
                    root.expect(!NotificationService.active, "Transient popup did not expire")
                    root.expect(NotificationService.history.length === 0, "Transient entered history")
                    root.expect(NotificationService.server.trackedNotifications.values.length === 0,
                        "Transient or cleared notification remained open")
                    sender.shortLived = false
                    sender.withAction = false
                    sender.running = true
                    phase = 5
                } else if (phase === 5 && NotificationService.history.length === 1) {
                    root.liveEntry = NotificationService.history[0]
                    root.expect(NotificationService.openOf(root.liveEntry) !== null, "No-action notification was not live")
                    root.expect(NotificationService.opens(root.liveEntry) && NotificationService.open(root.liveEntry),
                        "Live sender without default action could not launch")
                    phase = 6
                    elapsed = ticks
                } else if (phase === 6 && ticks - elapsed > 5) {
                    root.expect(root.launchCount() === 2, "No-action sender did not launch exactly once")
                    root.expect(NotificationService.openOf(root.liveEntry) !== null, "Fallback closed the live notification")
                    // Removing old history with the same numeric ID must not hide a new popup.
                    const old = Object.assign({}, root.liveEntry, {live: false})
                    NotificationService.history = NotificationService.history.concat([old])
                    NotificationService.current = NotificationService.openOf(root.liveEntry)
                    NotificationService.remove(old)
                    root.expect(NotificationService.active, "Removing stale history hid a live popup")
                    console.log("NOTIFICATION_HISTORY_SAVED")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
