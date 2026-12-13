import QtQuick
import QtTest
import Quickshell
import "components"
import "bar/island"
import "bar/island/controls"
import "bar/modules"
import "services"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 1000
        implicitHeight: 700
        visible: true
        color: "transparent"
        Item {
            id: stage
            anchors.fill: parent
            CoverArt {
                id: cover
                width: 120; height: 80
                sourceEdge: 192
                fallbackBackground: "#00ff00"
                fallbackColor: "#ff0000"
            }
            Loader { id: consumers; y: 100; sourceComponent: null }
        }
        Component {
            id: consumerGroup
            Item {
                width: 1000; height: 600
                MediaCard { width: 320; height: 200 }
                MediaModule { x: 330; width: 320; height: 200 }
                MediaModule { x: 670; width: 80; height: 40; compact: true }
                LyricsDetail { y: 210; width: 800; height: 350 }
                IslandSummary { x: 800; y: 210; width: 200; height: 200 }
                IslandRest { y: 570; width: 600; height: 30 }
            }
        }
        TestCase { id: pixels; when: false }
        Timer {
            interval: 30; repeat: true; running: true
            property int phase: 0
            property int ticks: 0
            property bool busy: false
            property int baseline: 0
            property var covers: []
            property var saved: ({})
            function expect(condition, message) {
                if (!condition) throw new Error(message)
            }
            function findCovers(item) {
                let found = []
                if (item.ready !== undefined && item.cornerScale !== undefined)
                    found.push(item)
                for (const child of item.children ?? []) found = found.concat(findCovers(child))
                return found
            }
            function art(item) {
                return item.children[0].children[0]
            }
            function green(image, x, y) {
                return image.green(x, y) > 240 && image.red(x, y) < 10
            }
            function white(image, x, y) {
                return image.red(x, y) > 240 && image.green(x, y) > 240
            }
            onTriggered: {
                if (busy) return
                busy = true
                try {
                    if (++ticks > 140) throw new Error("Media cover timed out at phase " + phase)
                    if (!SettingsService.arrived) return
                    if (phase === 0) {
                        expect(SettingsService.mediaCover === "__INITIAL__", "Saved/default shape was lost")
                        expect(SettingsService.complete({}).mediaCover === "rectangle", "Old profiles lost rectangle default")
                        expect(SettingsService.complete({mediaCover: "circle", lyrics: false}).mediaCover === "circle", "Saved profile shape was lost")
                        // Drive the public settings API, not asynchronous echoes
                        // of our own writes while deliberately switching rapidly.
                        SettingsService.file.watchChanges = false
                        SettingsService.set("lyrics", false)
                        SettingsService.set("mediaCover", "rectangle")
                        baseline = MediaService.watchers
                    } else if (phase === 1) {
                        expect(!cover.ready, "Empty artwork marked ready")
                        let image = pixels.grabImage(cover)
                        expect(green(image, 5, 40), "Rectangle fallback not drawn at side")
                        MediaService.artUrl = Qt.resolvedUrl("missing-cover.png").toString()
                    } else if (phase === 2) {
                        if (art(cover).status !== Image.Error) return
                        expect(!cover.ready, "Broken artwork marked ready")
                        expect(green(pixels.grabImage(cover), 5, 40), "Broken image hid fallback")
                        SettingsService.set("mediaCover", "circle")
                    } else if (phase === 3) {
                        const image = pixels.grabImage(cover)
                        expect(image.alpha(5, 40) === 0 && green(image, 60, 10), "Non-square circle fallback became a pill: side=" + image.pixel(5, 40) + " top=" + image.pixel(60, 10) + " shape=" + cover.circle)
                        MediaService.artUrl = "__ASYNC_URL__"
                    } else if (phase === 4) {
                        expect(art(cover).status === Image.Loading && !cover.ready, "Async artwork skipped loading fallback")
                        expect(green(pixels.grabImage(cover), 60, 10), "Loading artwork hid fallback")
                    } else if (phase === 5) {
                        if (!cover.ready) return
                        const image = pixels.grabImage(cover)
                        expect(white(image, 60, 40) && image.alpha(5, 40) === 0, "Ready circle pixels are wrong")
                        SettingsService.set("mediaCover", "rectangle")
                    } else if (phase === 6) {
                        expect(white(pixels.grabImage(cover), 5, 40), "Live rectangle switch did not restore full slot")
                        MediaService.artUrl = Qt.resolvedUrl("transparent-cover.svg").toString()
                    } else if (phase === 7) {
                        if (!cover.ready) return
                        const image = pixels.grabImage(cover)
                        expect(image.alpha(5, 40) === 0 && white(image, 60, 40), "Transparent logo acquired backing tile")
                        MediaService.artUrl = ""
                    } else if (phase === 8) {
                        expect(!cover.ready && green(pixels.grabImage(cover), 5, 40), "Ready-to-empty did not restore fallback")
                        expect(MediaService.watchers === baseline && MediaService.subscriptions === 0, "Artwork alone started position polling")
                        MediaService.artUrl = Qt.resolvedUrl("white-cover.svg").toString()
                        consumers.sourceComponent = consumerGroup
                    } else if (phase === 9) {
                        covers = findCovers(consumers.item)
                        if (covers.length < 6 || !covers.every(item => item.ready)) return
                        expect(covers.every(item => !item.circle), "Consumer ignored rectangle setting")
                        saved = SettingsService.snapshot()
                        SettingsService.set("mediaCover", "circle")
                    } else if (phase === 10) {
                        expect(covers.every(item => item.circle), "Consumer ignored live circle setting")
                        // QtTest's sub-item grabs can offset nested layout items;
                        // sample the rendered window at each consumer's coordinates.
                        const image = pixels.grabImage(stage)
                        for (const item of covers) {
                            const point = item.mapToItem(stage, 0, 0)
                            const x = Math.round(point.x), y = Math.round(point.y)
                            expect(!white(image, x, y), "Consumer circle corner not clipped")
                            expect(white(image, Math.floor(point.x + item.width / 2), Math.floor(point.y + item.height / 2)), "Consumer artwork missing: edge=" + item.sourceEdge)
                        }
                        // The lyrics slot animates: its decode edge must remain fixed.
                        const lyrics = covers.find(item => item.sourceEdge === 600)
                        expect(lyrics !== undefined, "Lyrics cover missing")
                        const decoded = art(lyrics).sourceSize.width
                        lyrics.parent.parent.height += 20
                        expect(art(lyrics).sourceSize.width === decoded, "Lyrics resizing changed decode size")
                        SettingsService.adopt(saved)
                        pixels.tryCompare(cover, "circle", false, 500)
                    } else if (phase === 11) {
                        expect(covers.every(item => !item.circle), "Profile switch did not restore shape")
                        SettingsService.set("mediaCover", "circle")
                        MediaService.artUrl = Qt.resolvedUrl("missing-cover.png").toString()
                    } else if (phase === 12) {
                        if (!covers.every(item => art(item).status === Image.Error)) return
                        expect(covers.every(item => !item.ready), "Consumer retained ready state after broken artwork")
                        const image = pixels.grabImage(cover)
                        expect(image.alpha(5, 40) === 0 && green(image, 60, 10), "Broken circle lost shaped fallback")
                        MediaService.artUrl = ""
                    } else if (phase === 13) {
                        expect(covers.every(item => !item.ready), "Empty consumer artwork marked ready")
                        const image = pixels.grabImage(cover)
                        expect(image.alpha(5, 40) === 0 && green(image, 60, 10), "Empty circle lost shaped fallback")
                        MediaService.artUrl = Qt.resolvedUrl("transparent-cover.svg").toString()
                    } else if (phase === 14) {
                        if (!covers.every(item => item.ready)) return
                        const image = pixels.grabImage(cover)
                        expect(image.alpha(25, 40) === 0 && white(image, 60, 40), "Transparent circle acquired backing tile")
                        consumers.sourceComponent = null
                    } else if (phase === 15) {
                        stop()
                        expect(MediaService.watchers === baseline, "Destroyed consumers leaked position subscribers")
                        expect(MediaService.underflows === 0, "Consumers released unowned subscriptions")
                        expect(MediaService.subscriptions === MediaService.releases, "Subscriber lifecycle is unbalanced")
                        cover.spin = true
                        SettingsService.set("mediaCover", "circle")
                        pixels.wait(120)
                        const turning = art(cover).rotation
                        expect(turning > 0, "Playing round artwork did not rotate")
                        MediaService.playing = false
                        pixels.wait(50)
                        const paused = art(cover).rotation
                        pixels.wait(100)
                        expect(art(cover).rotation === paused, "Paused artwork kept rotating")
                        MediaService.playing = true
                        pixels.wait(100)
                        expect(art(cover).rotation > paused, "Artwork did not resume")
                        SettingsService.set("gameMode", true)
                        pixels.wait(30)
                        const still = art(cover).rotation
                        pixels.wait(80)
                        expect(art(cover).rotation === still, "Game mode kept rotating")
                        SettingsService.set("gameMode", false)
                        SettingsService.set("mediaCover", "rectangle")
                        expect(art(cover).rotation === 0, "Rectangle did not stay upright")
                        console.log("MEDIA_COVER_PASSED")
                        Qt.quit()
                    }
                    phase++
                } catch (error) {
                    console.error(error)
                    Qt.exit(1)
                } finally {
                    busy = false
                }
            }
        }
    }
}
