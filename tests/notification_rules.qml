import QtQuick
import Quickshell
import Quickshell.Io
import "services"

ShellRoot {
    id: root
    property int phase: 0
    property int ticks: 0
    property int sentAt: 0
    property int index: 0
    property var cases: [
        { rule: "silent", popup: false, kept: true },
        { rule: "", popup: true, kept: true },
        { rule: "mute", popup: false, kept: false },
        { rule: "popup", popup: true, kept: false },
        { rule: "silent", critical: true, popup: false, kept: true },
        { rule: "mute", critical: true, popup: false, kept: false },
        { rule: "", dnd: true, popup: false, kept: true },
        { rule: "", dnd: true, critical: true, popup: true, kept: true },
        { rule: "popup", dnd: true, popup: false, kept: false },
        { rule: "silent", transient: true, popup: false, kept: false },
        { rule: "", transient: true, popup: true, kept: false }
    ]
    function expect(ok, message) {
        if (!ok) throw new Error(message)
    }
    FileView { id: picture; blockAllReads: true; printErrors: false }
    Process {
        id: sender
        command: ["gdbus", "call", "--session", "--dest", "org.freedesktop.Notifications",
            "--object-path", "/org/freedesktop/Notifications", "--method", "org.freedesktop.Notifications.Notify",
            "Eclipse policy regression", "0", "", "Disposable notification", "Policy test",
            "['default', 'Open']", "{}", "300"]
    }
    Process { id: remover; command: ["rm", "--", Quickshell.env("ECLIPSE_NOTIFICATION_IMAGE")] }
    Timer {
        interval: 20
        repeat: true
        running: true
        onTriggered: {
            try {
                if (++root.ticks > 350) throw new Error("Notification policy test timed out")
                if (!SettingsService.arrived || !NotificationService.restored) return
                if (root.phase === 0) {
                    if (Quickshell.env("ECLIPSE_NOTIFICATION_RESTORE") === "1") {
                        root.expect(NotificationService.history.length === 1, "History did not survive restart")
                        const entry = NotificationService.history[0]
                        root.expect(!entry.live, "Restored entry matched a new notification ID")
                        picture.path = entry.image
                        root.expect(picture.text().includes("notification fixture"), "Restored picture was lost")
                        NotificationService.clearHistory()
                        console.log("NOTIFICATION_PICTURES_RESTORED")
                        Qt.quit()
                        return
                    }
                    NotificationService.clearHistory()
                    root.phase = 1
                } else if (root.phase === 1) {
                    const c = root.cases[root.index]
                    SettingsService.set("notificationRules", c.rule ? { "Eclipse policy regression": c.rule } : ({}))
                    SettingsService.set("doNotDisturb", !!c.dnd)
                    sender.command[15] = "{'urgency': <byte " + (c.critical ? "2" : "1")
                        + ">, 'transient': <" + (!!c.transient) + ">}"
                    sender.running = true
                    root.sentAt = root.ticks
                    root.phase = 2
                } else if (root.phase === 2 && !sender.running && root.ticks - root.sentAt > 4) {
                    const c = root.cases[root.index]
                    root.expect(NotificationService.active === c.popup, "Wrong popup policy at case " + root.index)
                    root.expect((NotificationService.history.length === 1) === c.kept, "Wrong history policy at case " + root.index)
                    root.expect(NotificationService.applications.includes("Eclipse policy regression"), "Sender vanished from application controls")
                    root.phase = 3
                } else if (root.phase === 3 && root.ticks - root.sentAt > 18) {
                    const c = root.cases[root.index]
                    if (!c.critical) {
                        root.expect(!NotificationService.active, "Popup timeout failed")
                        root.expect(NotificationService.server.trackedNotifications.values.length === (c.kept ? 1 : 0), "Wrong notification lifetime")
                    }
                    NotificationService.clearHistory()
                    NotificationService.close()
                    if (++root.index < root.cases.length) {
                        root.phase = 1
                    } else {
                        SettingsService.set("notificationRules", ({}))
                        SettingsService.set("doNotDisturb", false)
                        sender.command[15] = "{'image-path': <'" + Quickshell.env("ECLIPSE_NOTIFICATION_IMAGE") + "'>}"
                        sender.running = true
                        root.phase = 4
                    }
                } else if (root.phase === 4 && !sender.running && NotificationService.history.length === 1) {
                    const entry = NotificationService.history[0]
                    root.expect(entry.image !== Quickshell.env("ECLIPSE_NOTIFICATION_IMAGE")
                        && entry.image.includes("notification-pictures/"), "Temporary image was not copied")
                    picture.path = entry.image
                    root.expect(picture.text().includes("notification fixture"), "Copied image data differs")
                    remover.running = true
                    root.phase = 5
                } else if (root.phase === 5 && !remover.running) {
                    picture.reload()
                    root.expect(picture.text().includes("notification fixture"), "Sender deletion removed history image")
                    console.log("NOTIFICATION_RULES_PASSED")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
