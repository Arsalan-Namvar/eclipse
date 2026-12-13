// Keyboard layout piece adapted from Impasto b95a07b (Oussama).
// github.com/andreumassanet/impasto
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Hyprland owns keyboard configuration. This service only reads devices and
// switches the main keyboard's live XKB group; it never writes input options.
Singleton {
    id: root

    property string keyboard: ""
    property string layout: ""
    property var codes: []
    property bool capsLock: false
    property var variants: []
    property var descriptions: ({})
    property int reportedIndex: -1
    property string error: ""
    readonly property bool available: root.keyboard !== "" && root.codes.length > 0
    property bool switchPending: false
    readonly property bool switching: root.switchPending
    readonly property var layoutList: root.codes.map((code, index) => {
        const variant = root.variants[index] ?? ""
        const key = variant ? `${code}(${variant})` : code
        return { code: code, name: root.descriptions[key] ?? (variant ? `${code.toUpperCase()} (${variant})` : code.toUpperCase()) }
    })
    readonly property int activeIndex: {
        if (root.reportedIndex >= 0 && root.reportedIndex < root.layoutList.length)
            return root.reportedIndex
        const matches = root.layoutList.map((entry, index) => entry.name === root.layout ? index : -1).filter(index => index >= 0)
        return matches.length === 1 ? matches[0] : -1
    }
    readonly property string shortCode: root.activeIndex >= 0
        ? root.layoutList[root.activeIndex].code.toUpperCase() : (root.layout.slice(0, 2).toUpperCase() || "--")

    property bool reading: false
    property bool pending: false
    property int settleReads: 0

    signal capsToggled(bool enabled)
    property bool capsRequested: false

    // Hyprland updates Caps Lock on release and has no socket event for it.
    function capsReleased(): void { capsSettle.restart() }
    readonly property Timer capsSettle: Timer {
        interval: 80
        onTriggered: {
            root.capsRequested = true
            root.refresh()
        }
    }

    function clear(): void {
        root.capsRequested = false
        root.keyboard = ""
        root.layout = ""
        root.capsLock = false
        root.codes = []
        root.variants = []
        root.reportedIndex = -1
    }

    function ingest(text: string): void {
        try {
            const report = JSON.parse(text)
            if (!Array.isArray(report.keyboards))
                throw new Error("Missing keyboards")
            // Do not mistake a power button for a main keyboard during startup.
            const main = report.keyboards.find(device => device && device.main === true)
            if (!main) {
                root.clear()
                return
            }
            if (typeof main.name !== "string" || !main.name || typeof main.layout !== "string"
                || typeof main.active_keymap !== "string" || (main.variant !== undefined && typeof main.variant !== "string"))
                throw new Error("Malformed main keyboard")
            const codes = main.layout.split(",").map(code => code.trim())
            if (codes.some(code => !code))
                throw new Error("Missing layout code")
            const capsChanged = root.capsRequested && root.keyboard === main.name
                && root.capsLock !== (main.capsLock === true)
            root.capsRequested = false
            root.keyboard = main.name
            root.codes = codes
            // Empty slots matter: `,winkeys,` applies only to the second group.
            root.variants = (main.variant ?? "").split(",").map(variant => variant.trim())
            root.layout = main.active_keymap
            root.capsLock = main.capsLock === true
            root.reportedIndex = Number.isInteger(main.active_layout_index)
                && main.active_layout_index >= 0 && main.active_layout_index < codes.length ? main.active_layout_index : -1
            if (capsChanged)
                root.capsToggled(root.capsLock)
        } catch (error) {
            root.clear()
            console.warn("Cannot read main keyboard:", error)
        }
    }

    // Coalesce bursts, but retain an event arriving while hyprctl is reading.
    // Its old snapshot is discarded and exactly one follow-up query is queued.
    function refresh(): void {
        root.pending = true
        if (!root.reading)
            refreshSoon.start()
    }

    function devicesChanged(): void {
        root.settleReads = 3
        settle.restart()
        root.refresh()
    }

    function handleEvent(name: string, data: string): void {
        if (name === "configreloaded") {
            root.devicesChanged()
            return
        }
        if (name !== "activelayout")
            return
        const comma = data.indexOf(",")
        if (comma <= 0)
            return
        const device = data.slice(0, comma)
        if (!root.keyboard) {
            root.devicesChanged()
        } else if (device === root.keyboard) {
            root.layout = data.slice(comma + 1)
            // The event has no group index; duplicate names need a device query.
            root.reportedIndex = -1
            root.refresh()
        }
    }

    function select(index: var): void {
        if (!root.available || root.switching || !Number.isInteger(index)
            || index < 0 || index >= root.layoutList.length || index === root.activeIndex)
            return
        root.error = ""
        root.switchPending = true
        switcher.command = ["hyprctl", "switchxkblayout", root.keyboard, String(index)]
        switcher.running = true
    }

    Component.onCompleted: root.devicesChanged()

    Timer {
        id: refreshSoon
        interval: 60
        onTriggered: {
            if (root.reading || !root.pending)
                return
            root.pending = false
            root.reading = true
            reader.running = true
        }
    }

    // Hotplug/reload can precede main-keyboard promotion. Three settling reads,
    // then stop completely; there is no resident devices polling loop.
    Timer {
        id: settle
        interval: 250
        repeat: true
        onTriggered: {
            root.refresh()
            if (--root.settleReads <= 0)
                stop()
        }
    }

    Process {
        id: reader
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!root.pending)
                    root.ingest(text)
            }
        }
        onExited: code => {
            if (code !== 0 && !root.pending)
                root.clear()
            root.reading = false
            if (root.pending)
                refreshSoon.start()
        }
    }

    Process {
        id: switcher
        stdout: StdioCollector { id: switchOutput }
        onExited: code => {
            // hyprctl may return an error message even if the process exits 0.
            if (code !== 0 || switchOutput.text.trim() !== "ok") {
                root.error = "Could not switch keyboard layout"
                root.switchPending = false
                return
            }
            root.refresh()
            root.switchPending = false
        }
    }

    // Socket2 has no keyboard-added/removed event in Hyprland 0.57. Observe
    // input lifecycle changes without polling or installing a compositor hook.
    Process {
        running: true
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=input"]
        stdout: SplitParser {
            onRead: line => {
                if (line.startsWith("KERNEL["))
                    root.devicesChanged()
            }
        }
    }

    // XKB's descriptions are optional. A missing rules list leaves explicit
    // code/variant names rather than ambiguous or blank choices.
    Process {
        running: true
        command: ["awk", '/^! layout/{s="l";next} /^! variant/{s="v";next} /^!/{s="";next} '
            + 's=="l"{code=$1;$1="";sub(/^ +/,"");print code "\\t" $0} '
            + 's=="v"{lay=$2;sub(/:$/,"",lay);name=$0;sub(/^[^:]*: */,"",name);print lay "(" $1 ")\\t" name}',
            "/usr/share/X11/xkb/rules/evdev.lst"]
        stdout: StdioCollector {
            onStreamFinished: {
                const names = {}
                for (const line of text.split("\n")) {
                    const tab = line.indexOf("\t")
                    if (tab > 0)
                        names[line.slice(0, tab)] = line.slice(tab + 1)
                }
                root.descriptions = names
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event): void { root.handleEvent(event.name, String(event.data)) }
    }
}
