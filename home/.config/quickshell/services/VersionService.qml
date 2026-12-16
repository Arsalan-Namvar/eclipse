// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   V E R S I O N   S E R V I C E                                          │
// │   what is installed · and what the checkout it came from has waiting     │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// The applied desktop version and what its update source has waiting.
// Real updates run in a terminal and can reload this shell.
Singleton {
    id: root

    // Half an hour, the pending packages' own interval: opening the page
    // again within it reads the last answer rather than the network.
    readonly property int freshness: 1800000

    // ── WHAT IS INSTALLED ───────────────────────────────────────────────────
    //
    // The version, the branch it came from, the checkout it was copied out
    // of, and the tree copied, a line each. Missing until the first sync; the
    // last two only where the installer records them.

    readonly property FileView file: FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/impasto/version`
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }

    readonly property var lines: (root.file.loaded ? root.file.text() : "").trim().split("\n")
    readonly property string version: (root.lines[0] ?? "").trim()
    readonly property string branch: (root.lines[1] ?? "").trim()
    readonly property string repo: (root.lines[2] ?? "").trim()
    // The tree that sync copied, edits included.
    readonly property string tree: (root.lines[3] ?? "").trim()

    // Resolve package presence before using a legacy checkout recorded in
    // state, so migrating a source install never fetches its old remote.
    property bool packageResolved: false
    property string packageVersion: ""
    readonly property FileView packageFile: FileView {
        path: "/usr/share/eclipse/version"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            root.packageVersion = text().trim()
            root.packageResolved = true
        }
        onLoadFailed: {
            root.packageVersion = ""
            root.packageResolved = true
        }
    }

    readonly property bool packaged: root.packageVersion !== ""
    readonly property bool applyPending: root.packaged && root.packageVersion !== root.version
    readonly property string setup: {
        if (!root.packageResolved)
            return ""
        if (root.packaged)
            return "/usr/share/eclipse/setup"
        return root.repo !== "" && root.repo !== "/usr/share/eclipse" ? `${root.repo}/setup` : ""
    }
    readonly property string checkKey: root.setup === "" ? "" : root.packaged ? root.packageVersion
        : [root.repo, root.version, root.tree].join("\n")
    onCheckKeyChanged: {
        root.answered = false
        root.target = ""
        Qt.callLater(root.checkStale)
    }

    // ── WHAT IS WAITING ─────────────────────────────────────────────────────

    // A check has come back, whatever it said.
    property bool answered: false
    // The checkout is there, and it is a repository. A path recorded by a
    // sync and since deleted is the case this tells apart.
    property bool available: false
    property bool checking: false
    // The remote did not answer. The counts below are then the last fetch's.
    property bool offline: false

    property int behind: 0
    // Commits of your own the remote has not: what stops a fast-forward.
    property int ahead: 0
    property string upstream: ""
    // The branch the checkout is on, which is what the counts are against.
    // Not the one the version file records: a checkout moved to another
    // branch offers from there.
    property string checkoutBranch: ""
    // What the version would read after the update, `git describe`'s shape.
    property string target: ""
    // `{ hash, subject }`, newest first, the first few of `behind`.
    property var commits: []
    // 0 until the first answer.
    property real checkedAt: 0
    // A package replacement or source sync can invalidate the answer.
    property string checkedFor: ""

    function check(): void {
        if (root.checking || root.setup === "")
            return
        root.checking = true
        root.checkedFor = root.checkKey
        root.query.command = root.packaged
            ? ["/usr/bin/python3", "/usr/share/eclipse/home/.config/quickshell/scripts/version.py", "package-check"]
            : [Quickshell.shellPath("scripts/version.py"), "check", root.repo, root.version, root.tree]
        root.query.running = true
    }

    // What opening the page asks for: the network only when the last answer
    // is old enough to be worth another.
    function checkStale(): void {
        if (root.checkedAt <= 0 || root.checkedFor !== root.checkKey
                || Date.now() - root.checkedAt > root.freshness)
            root.check()
    }

    readonly property Process query: Process {
        onExited: {
            root.checking = false
            if (root.checkedFor !== root.checkKey)
                Qt.callLater(root.checkStale)
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.checkedFor !== root.checkKey)
                    return
                let report = null
                try {
                    report = JSON.parse(text)
                } catch (error) {
                    console.warn("Cannot parse the version report:", error)
                    return
                }
                root.answered = true
                root.available = report.available === true
                root.upstream = report.upstream ?? ""
                root.checkoutBranch = report.branch ?? ""
                root.behind = report.behind ?? 0
                root.ahead = report.ahead ?? 0
                root.target = report.target ?? ""
                root.commits = report.commits ?? []
                root.offline = report.offline === true
                // An unavailable checkout may come back; check again next time.
                root.checkedAt = root.available ? Date.now() : 0
            }
        }
    }

    // ── THE UPDATE ──────────────────────────────────────────────────────────

    // Detached, never a `Process`: the install ends by reloading this shell,
    // and a child of it would go with the reload halfway through.
    //
    // The packages panel's terminal, down to the line it ends on: one window
    // for everything the shell hands to a command that asks questions and
    // wants a password. The window rule floats it.
    function update(): void {
        if (root.setup === "")
            return
        Quickshell.execDetached(["kitty", "--class", "impasto-update",
                                 "--title", "Eclipse update",
                                 "sh", "-c", PackagesService.holdScript, "sh",
                                 root.packaged ? "/usr/bin/eclipse" : root.setup, "update"])
    }

    // ── YOUR CHANGES ────────────────────────────────────────────────────────
    //
    // The installed files under $HOME deleted or edited since, as `setup
    // files list` finds them against its manifest. Asked when the page opens,
    // and again whenever the manifest is rewritten, which every action and
    // every sync ends with.

    // Paths under $HOME.
    property var deleted: []
    // `{ path, waiting }`: waiting when a newer version is beside it as .new.
    property var edited: []
    // An action is running; cleared when the manifest it rewrites changes.
    property bool changing: false

    readonly property FileView manifest: FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/impasto/home.manifest`
        printErrors: false
        watchChanges: true
        onFileChanged: {
            root.changing = false
            root.listFiles()
        }
    }

    readonly property Process lister: Process {
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const found = JSON.parse(text)
                    root.deleted = found.deleted ?? []
                    root.edited = found.edited ?? []
                } catch (error) {
                    console.warn("Cannot parse the changed files:", error)
                }
            }
        }
    }

    // Asked before the version file is read, the list waits for it.
    property bool listWanted: false
    onSetupChanged: {
        if (root.listWanted && root.setup !== "")
            root.listFiles()
    }

    function listFiles(): void {
        root.listWanted = root.setup === ""
        if (root.setup === "" || root.lister.running)
            return
        root.lister.command = [root.setup, "files", "list"]
        root.lister.running = true
    }

    // Detached for the update's reason: putting back one of the shell's own
    // files reloads it, and a child of this shell would go with the reload.
    function changeFiles(action: string, paths: var): void {
        if (root.setup === "" || root.changing || paths.length === 0)
            return
        root.changing = true
        root.settle.restart()
        Quickshell.execDetached([root.setup, "files", action].concat(paths))
    }

    // An action that failed before rewriting the manifest must not leave the
    // buttons stopped.
    readonly property Timer settle: Timer {
        interval: 5000
        onTriggered: {
            root.changing = false
            root.listFiles()
        }
    }
}
