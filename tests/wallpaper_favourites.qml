import QtQuick
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    id: root
    property int phase: 0
    property int ticks: 0
    FloatingWindow {
        visible: true
        implicitWidth: 760
        implicitHeight: 240
        AppearancePanel { id: panel; anchors.fill: parent }
    }
    function expect(condition, message) {
        if (!condition) throw new Error(message)
    }
    function paths(entries) { return JSON.stringify(entries.map(entry => entry.path)) }
    Timer {
        interval: 100
        repeat: true
        running: true
        onTriggered: {
            try {
                expect(++root.ticks < 60, "Favourites timed out")
                if (!SettingsService.arrived || root.ticks < 4) return
                if (root.phase === 0 && (WallpaperService.wallpapers.length !== 2
                        || WallpaperService.animated.length !== 1)) return
                if (Quickshell.env("FAVOURITES_STAGE") === "save") {
                    if (root.phase === 0) {
                        WallpaperService.toggleFavourite("/sky.png")
                        WallpaperService.toggleFavourite("/loop.webm")
                        WallpaperService.toggleFavourite("/absent.png")
                    } else {
                        expect(paths(WallpaperService.favourites) === '["/sky.png","/loop.webm"]', "Missing path displayed or media lost")
                        console.log("WALLPAPER_FAVOURITES_SAVED")
                        Qt.quit()
                    }
                } else if (root.phase === 0) {
                    expect(JSON.stringify(SettingsService.wallpaperFavourites) === '["/sky.png","/loop.webm","/absent.png"]', "Saved paths did not survive restart")
                    expect(paths(WallpaperService.favourites) === '["/sky.png","/loop.webm"]', "Restart included absent path")
                    expect(SettingsService.snapshot().wallpaperFavourites === undefined, "Favorites leaked into visual profile")
                    SettingsService.set("themeTargets", ["omp"])
                    expect(SettingsService.snapshot().themeTargets === undefined, "App ownership leaked into visual profile")
                    SettingsService.adopt({wallpaperFavourites: [], themeTargets: []})
                    expect(JSON.stringify(SettingsService.wallpaperFavourites) === '["/sky.png","/loop.webm","/absent.png"]', "Profile switch erased favorites")
                    expect(JSON.stringify(SettingsService.themeTargets) === '["omp"]', "Profile switch changed app ownership")
                    SettingsService.reset()
                    expect(WallpaperService.isFavourite("/sky.png"), "Profile reset erased favorites")
                    expect(JSON.stringify(SettingsService.themeTargets) === '["omp"]', "Profile reset changed app ownership")
                    panel.folder = "nature"
                    panel.favouritesOnly = true
                } else if (root.phase === 1) {
                    expect(paths(panel.wallView) === '["/sky.png"]', "Favourites did not flatten nested folders or separate media")
                    panel.query = "root"
                } else if (root.phase === 2) {
                    expect(panel.wallView.length === 0, "Search escaped favourites filter")
                    panel.query = "sky"
                } else if (root.phase === 3) {
                    expect(paths(panel.wallView) === '["/sky.png"]', "Search failed across favourite folders")
                    panel.query = ""
                    panel.shown = "animated"
                } else if (root.phase === 4) {
                    expect(paths(panel.animationView) === '["/loop.webm"]', "Animated favourite missing")
                    WallpaperService.toggleFavourite("/loop.webm")
                } else if (root.phase === 5) {
                    expect(panel.animationView.length === 0 && panel.centredAnimation === null, "Unstar left stale selection")
                    expect(!WallpaperService.isFavourite("/loop.webm"), "Unstar did not remove saved path")
                    WallpaperService.wallpapers = [{name: "Root", path: "/root.png", folder: ""}]
                } else if (root.phase === 6) {
                    expect(WallpaperService.favourites.length === 0, "Absent discovered file remained visible")
                    expect(WallpaperService.isFavourite("/sky.png") && WallpaperService.isFavourite("/absent.png"), "Discovery discarded saved references")
                    WallpaperService.wallpapers = [
                        {name: "Sky", path: "/sky.png", folder: "nature/night"},
                        {name: "Root", path: "/root.png", folder: ""}
                    ]
                    panel.shown = "wallpaper"
                } else if (root.phase === 7) {
                    expect(paths(panel.wallView) === '["/sky.png"]', "Returning file did not recover its star")
                    panel.favouritesOnly = false
                } else if (root.phase === 8) {
                    expect(panel.folder === "nature" && panel.wallView[1].folder === "nature/night", "Leaving favourites lost folder location")
                    panel.query = "root"
                } else if (root.phase === 9) {
                    expect(paths(panel.wallView) === '["/root.png"]', "Normal search no longer crosses folders")
                    WallpaperService.toggleFavourite("/sky.png")
                } else if (root.phase === 10) {
                    expect(JSON.stringify(SettingsService.wallpaperFavourites) === '["/absent.png"]', "Unstar changed unrelated absent reference")
                    console.log("WALLPAPER_FAVOURITES_PASSED")
                    Qt.quit()
                }
                root.phase++
            } catch (error) {
                console.error("phase " + root.phase + ": " + error)
                Qt.exit(1)
            }
        }
    }
}
