import QtQuick
import QtTest
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    id: root
    property int escapes: 0
    FloatingWindow {
        id: window
        implicitWidth: 760
        implicitHeight: 240
        visible: true
        FocusScope {
            anchors.fill: parent
            Keys.onEscapePressed: root.escapes++
            AppearancePanel {
                id: panel
                anchors.fill: parent
                // Match the island's reuse of this component for named pages.
                onPanelRequested: name => panel.page = name === "palette" ? "palette" : "wallpaper"
            }
        }
        TestCase { id: keyboard; when: false }
    }

    function expect(condition, message) {
        if (!condition) throw new Error(message)
    }
    function equal(actual, expected, message) {
        expect(JSON.stringify(actual) === JSON.stringify(expected), message + ": " + JSON.stringify(actual))
    }
    function key(code, modifiers) { keyboard.keyClick(code, modifiers ?? Qt.NoModifier) }
    function type(text) {
        for (const character of text)
            keyboard.keyClick(character)
    }
    function names(entries) { return entries.map(entry => entry.name) }
    function find(item, predicate) {
        if (predicate(item)) return item
        for (const child of item.children ?? []) {
            const found = find(child, predicate)
            if (found) return found
        }
        return null
    }

    Timer {
        interval: 45
        repeat: true
        running: true
        property int phase: 0
        property int ticks: 0
        onTriggered: {
            try {
                expect(++ticks < 100, "Wallpaper search timed out")
                if (!SettingsService.arrived || !window.visible) return
                // QtTest key/pointer helpers can spin a nested event loop.
                // Stop this repeating driver until the whole phase completes.
                running = false
                if (phase === 0) {
                    expect(panel.centredWallpaper.path === "/ocean.png", "Initial scan did not settle on applied entry")
                    panel.forceActiveFocus()
                    keyboard.keyClick("N")
                    type("l")
                } else if (phase === 1) {
                    equal(panel.query, "Nl", "Printable typing did not start footer search")
                    equal(names(panel.wallView), ["NL Observatory", "Northern Lights", "Night Lake"], "Case-insensitive fuzzy ranking")
                    expect(panel.centredWallpaper.path === "/observatory.png", "Best match was not selected")
                    expect(WallpaperService.calls.length === 0, "Typing applied wallpaper")
                    key(Qt.Key_Right)
                    key(Qt.Key_Return)
                } else if (phase === 2) {
                    equal(WallpaperService.calls, ["/north.png"], "Filtered Enter applied wrong unfiltered item")
                    key(Qt.Key_Left)
                    expect(panel.centredWallpaper.path === "/observatory.png", "Left arrow did not navigate search")
                    type("zzz")
                    key(Qt.Key_Enter)
                } else if (phase === 3) {
                    expect(panel.wallView.length === 0 && panel.centredWallpaper === null, "No match retained stale entry")
                    equal(WallpaperService.calls, ["/north.png"], "No-match Enter applied unrelated wallpaper")
                    key(Qt.Key_Escape)
                } else if (phase === 4) {
                    expect(panel.query === "" && panel.centredWallpaper.path === "/north.png", "First Escape did not restore applied entry")
                    expect(root.escapes === 0, "First Escape closed instead of clearing")
                    key(Qt.Key_Escape)
                    expect(root.escapes === 1, "Second Escape did not bubble to existing close handler")
                    type("x")
                    key(Qt.Key_Backspace)
                } else if (phase === 5) {
                    expect(panel.query === "" && panel.centredWallpaper.path === "/north.png", "Backspace clear did not restore applied entry: " + panel.query + " / " + panel.centredWallpaper?.path)
                    type("night")
                    key(Qt.Key_A, Qt.ControlModifier)
                    type("nl")
                } else if (phase === 6) {
                    expect(panel.query === "nl", "Footer editing did not replace selected query")
                    key(Qt.Key_Down)
                } else if (phase === 7) {
                    expect(panel.onPalette && panel.query === "", "Switch to palette retained hidden query")
                    expect(panel.strip.count === ThemeService.availableThemes.length, "Wallpaper search filtered palettes")
                    const index = panel.strip.current
                    type("nl")
                    expect(panel.query === "" && panel.strip.current === index, "Palette typing changed wallpaper search")
                    key(Qt.Key_Right)
                    key(Qt.Key_Return)
                    expect(ThemeService.calls.length === 1, "Palette arrows/Enter stopped working")
                    key(Qt.Key_Up)
                } else if (phase === 8) {
                    expect(panel.shown === "wallpaper" && panel.query === "", "Return to static page retained query")
                    type("nl")
                    key(Qt.Key_Up)
                } else if (phase === 9) {
                    expect(panel.onAnimated && panel.query === "", "Static-to-animated retained hidden search")
                    type("nl")
                } else if (phase === 10) {
                    equal(names(panel.animationView), ["NL Motion", "Night Loop"], "Animated names were not searched independently")
                    expect(panel.centredAnimation.path === "/nl.webm", "Animated best match not selected")
                    key(Qt.Key_Right)
                    key(Qt.Key_Return)
                } else if (phase === 11) {
                    equal(WallpaperService.calls, ["/north.png", "/loop.webm"], "Animated filtered Enter applied wrong entry")
                    key(Qt.Key_Down)
                } else if (phase === 12) {
                    expect(panel.shown === "wallpaper" && panel.query === "", "Animated-to-static retained search")
                    type("nl")
                    // Scan returns while filtering, followed by externally chosen state.
                    WallpaperService.wallpapers = [
                        {name: "NL New", path: "/new.png"},
                        {name: "Other", path: "/other.png"},
                        {name: "Night Lake", path: "/lake.png"}
                    ]
                    WallpaperService.chosen = "/lake.png"
                } else if (phase === 13) {
                    expect(panel.query === "nl" && panel.centredWallpaper.path === "/lake.png", "Refresh/chosen did not settle within filtered model")
                    WallpaperService.chosen = "/other.png"
                } else if (phase === 14) {
                    expect(panel.centredWallpaper.path === "/new.png", "Chosen outside results did not settle to first valid match")
                    WallpaperService.wallpapers = [{name: "Other", path: "/other.png"}]
                } else if (phase === 15) {
                    expect(panel.centredWallpaper === null, "Refresh with no match left stale selection")
                    key(Qt.Key_Return)
                    equal(WallpaperService.calls, ["/north.png", "/loop.webm"], "Refresh no-match Enter applied old result")
                    // A later scan arrival must make the first result reachable.
                    WallpaperService.wallpapers = [{name: "NL Arrived", path: "/arrived.png"}, {name: "Other", path: "/other.png"}]
                } else if (phase === 16) {
                    expect(panel.centredWallpaper.path === "/arrived.png", "Async arrival did not select valid filtered result")
                    key(Qt.Key_Escape)
                } else if (phase === 17) {
                    expect(panel.centredWallpaper.path === "/other.png", "Clearing refreshed search did not restore latest chosen")
                    type("nl")
                    panel.page = "palette"
                } else if (phase === 18) {
                    expect(panel.onPalette && panel.query === "", "Externally requested page retained query")
                    key(Qt.Key_Up)
                    key(Qt.Key_Up)
                    type("nl")
                    WallpaperService.animated = []
                } else if (phase === 19) {
                    expect(panel.onAnimated && panel.centredAnimation === null, "Empty animated refresh left stale result")
                    key(Qt.Key_Return)
                    equal(WallpaperService.calls, ["/north.png", "/loop.webm"], "Empty animated Enter applied old item")
                    WallpaperService.animated = [{name: "NL Arriving Motion", path: "/arriving.webm", poster: "/arriving.png"}]
                    WallpaperService.chosen = "/arriving.webm"
                } else if (phase === 20) {
                    expect(panel.query === "nl" && panel.centredAnimation.path === "/arriving.webm", "Animated arrival/chosen did not settle under search")
                    key(Qt.Key_Escape)
                } else if (phase === 21) {
                    expect(panel.query === "" && panel.centredAnimation.path === "/arriving.webm", "Animated clear did not restore chosen")
                    type("nl")
                    const door = find(panel, item => item.glyph === "󰅀")
                    expect(door !== null, "Missing down page control")
                    keyboard.mouseClick(door, door.width / 2, door.height / 2)
                } else if (phase === 22) {
                    expect(panel.shown === "wallpaper" && panel.query === "", "Pointer page switch retained hidden query")
                    WallpaperService.wallpapers = [
                        {name: "Nested Sky", path: "/sky.png", folder: "nature/night"},
                        {name: "Root", path: "/root.png", folder: ""}
                    ]
                } else if (phase === 23) {
                    equal(names(panel.wallView), ["nature", "Root"], "Root folder grouping")
                    panel.strip.goTo(0)
                    key(Qt.Key_Return)
                } else if (phase === 24) {
                    expect(panel.folder === "nature", "Enter applied instead of entering folder")
                    equal(names(panel.wallView), ["..", "night"], "Intermediate folder missing")
                    key(Qt.Key_Return)
                } else if (phase === 25) {
                    expect(panel.folder === "nature/night", "Nested folder navigation failed")
                    equal(names(panel.wallView), ["..", "Nested Sky"], "Nested file missing")
                    key(Qt.Key_Return)
                    equal(WallpaperService.calls, ["/north.png", "/loop.webm", "/sky.png"], "Nested Enter applied wrong path")
                    key(Qt.Key_Backspace)
                } else if (phase === 26) {
                    expect(panel.folder === "nature", "Backspace did not go up")
                    panel.strip.goTo(0)
                    key(Qt.Key_Return)
                } else if (phase === 27) {
                    expect(panel.folder === "", "Parent tile did not return to root")
                    type("nested")
                } else if (phase === 28) {
                    equal(names(panel.wallView), ["Nested Sky"], "Search did not cross folders")
                    key(Qt.Key_Return)
                    key(Qt.Key_Escape)
                    key(Qt.Key_Up)
                    WallpaperService.animated = [{name: "Nested Motion", path: "/nested.webm", poster: "/poster.png", folder: "clips/deep"}]
                } else if (phase === 29) {
                    equal(names(panel.animationView), ["clips"], "Animated folder missing")
                    key(Qt.Key_Return)
                } else if (phase === 30) {
                    expect(panel.animationFolder === "clips", "Animated folder Enter failed")
                    key(Qt.Key_Return)
                } else if (phase === 31) {
                    expect(panel.animationFolder === "clips/deep", "Animated nested folder failed")
                    key(Qt.Key_Return)
                    expect(WallpaperService.calls.slice(-1)[0] === "/nested.webm", "Animated nested apply failed")
                    key(Qt.Key_Backspace)
                } else if (phase === 32) {
                    expect(panel.animationFolder === "clips", "Animated Backspace failed")
                    expect(panel.folder === "", "Animated browsing changed static folder")
                    console.log("WALLPAPER_SEARCH_PASSED")
                    Qt.quit()
                }
                phase++
                restart()
            } catch (error) {
                console.error("phase " + phase + ": " + error)
                Qt.exit(1)
            }
        }
    }
}
