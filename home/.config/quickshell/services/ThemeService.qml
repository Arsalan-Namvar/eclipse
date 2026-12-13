// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   T H E M E   S E R V I C E                                              │
// │   active palette · persistence and adaptive colours                      │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import "../theme"

// Owns which palette is active and keeps that choice across restarts.
QtObject {
    id: root

    readonly property string script: Quickshell.shellPath("scripts/theme_manager.py")

    property string activeId: "adaptive"
    property var dynamicColors: null

    // The adaptive entry has no static colours: they come from the wallpaper.
    readonly property var adaptiveTheme: ({
        id: "adaptive",
        name: "Adaptive (Wallpaper)",
        badge: "From Wallpaper",
        adaptive: true,
        colors: null
    })

    // Built from Palettes so a palette is described exactly once.
    readonly property var availableThemes: [root.adaptiveTheme].concat(Palettes.list)

    // The wallpaper colours once extracted, the current theme until then.
    readonly property var adaptiveSwatches: root.dynamicColors
        ? [root.dynamicColors.background, root.dynamicColors.surface,
           root.dynamicColors.accent, root.dynamicColors.text]
        : [Theme.background, Theme.surface, Theme.accent, Theme.text]

    // Restores the persisted choice on startup.
    readonly property Process stateProcess: Process {
        command: [root.script, "get-state"]
        running: true
        stdout: StdioCollector {
            // streamFinished, not textChanged: the collector fires per chunk
            // and JSON.parse on half a document throws.
            onStreamFinished: {
                const state = root.parseJson(text, "shell state")
                if (state && state.activeTheme)
                    root.setTheme(state.activeTheme, false)
            }
        }
    }

    readonly property Process extractProcess: Process {
        command: [root.script, "extract-colors"]
        stdout: StdioCollector {
            onStreamFinished: {
                const colors = root.parseJson(text, "wallpaper colours")
                if (!colors)
                    return
                root.dynamicColors = colors
                if (root.activeId === "adaptive") {
                    Theme.apply(colors, root.adaptiveTheme.name)
                    root.pushTerminal(colors)
                }
            }
        }
    }

    readonly property Process persistProcess: Process {}

    // Palette, font and native backgrounds share one writer. A request during
    // a push is coalesced, never dropped or allowed to race another writer.
    property bool pendingPush: false
    property bool pendingPalette: false
    readonly property Process terminalProcess: Process {
        onExited: if (root.pendingPush) root.pushTimer.restart()
    }
    readonly property Timer pushTimer: Timer {
        interval: 0
        onTriggered: root.flushPush()
    }

    readonly property string terminalFont: SettingsService.fontMono
    readonly property string themeTargets: JSON.stringify(SettingsService.themeTargets ?? null)
    onTerminalFontChanged: root.requestPush(false)
    onThemeTargetsChanged: root.requestPush()

    Component.onCompleted: root.requestPush()
    readonly property Connections settingsArrival: Connections {
        target: SettingsService
        function onArrivedChanged(): void { root.requestPush() }
    }

    function currentColors(): var {
        return root.activeId === "adaptive" ? root.dynamicColors
            : Palettes.byId(root.activeId)?.colors ?? null
    }

    function requestPush(palette = true): void {
        if (!SettingsService.arrived)
            return
        root.pendingPush = true
        root.pendingPalette = root.pendingPalette || palette
        if (!root.terminalProcess.running)
            root.pushTimer.restart()
    }

    function flushPush(): void {
        if (!root.pendingPush || root.terminalProcess.running || !SettingsService.arrived)
            return
        root.pendingPush = false
        // Capture every setting used by this push together, before the next
        // settings-file write. Queued work captures the latest values on exit.
        root.terminalProcess.environment = ({ IMPASTO_THEME_SETTINGS: JSON.stringify({
            themeTargets: SettingsService.themeTargets ?? null,
            fontMono: SettingsService.fontMono
        }) })
        const colors = root.pendingPalette ? root.currentColors() : null
        root.pendingPalette = false
        root.terminalProcess.command = colors
            ? [root.script, "push-terminal-palette", JSON.stringify(colors)]
            : [root.script, "push-app-settings"]
        root.terminalProcess.running = true
    }

    function pushTerminal(colors: var): void {
        if (colors)
            root.requestPush()
    }

    function parseJson(text: string, what: string): var {
        if (!text || text.trim() === "")
            return null
        try {
            return JSON.parse(text)
        } catch (error) {
            console.warn(`Cannot parse ${what}:`, error)
            return null
        }
    }

    function reloadAdaptiveColors(): void {
        root.extractProcess.running = true
    }

    function setTheme(themeId: string, persist = true): void {
        root.activeId = themeId
        Theme.activeId = themeId

        if (themeId === "adaptive") {
            if (root.dynamicColors) {
                Theme.apply(root.dynamicColors, root.adaptiveTheme.name)
                root.pushTerminal(root.dynamicColors)
            } else {
                root.reloadAdaptiveColors()
            }
        } else {
            const palette = Palettes.byId(themeId)
            if (palette) {
                Theme.apply(palette.colors, palette.name)
                root.pushTerminal(palette.colors)
            } else {
                console.warn("Unknown palette:", themeId)
            }
        }

        if (persist) {
            root.persistProcess.command = [root.script, "set-theme", themeId]
            root.persistProcess.running = true
        }
    }
}
