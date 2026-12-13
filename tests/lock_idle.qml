import QtQuick
import QtTest
import Quickshell
import "services"
import "components"
import "lock"

ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 900; implicitHeight: 400
        visible: true
        property var entry: ControlsService.tileOf("keepawake")
        QuickTile {
            id: tile
            width: 300; height: 85
            icon: window.entry.icon; label: window.entry.label
            detail: window.entry.detail; active: window.entry.active
            onToggled: window.entry.activate()
        }
        TestCase { id: test; when: false }
        LockAccount { id: account; x: 220; y: 120 }
        LockAccount { id: second; x: 640; y: 120 }

        function descendants(item) {
            let items = [item]
            for (const child of item.children ?? []) items = items.concat(descendants(child))
            return items
        }
        function field(item) { return descendants(item).find(child => typeof child.echoMode === "number") }
        function eye(item) { return descendants(item).find(child => typeof child.shown === "boolean") }
        function hasText(text) { return descendants(account).some(child => child.text === text && child.visible) }
        function verifyReveal() {
            const input = field(account), reveal = eye(account), other = field(second)
            const expect = (ok, why) => { if (!ok) throw new Error(why) }
            LockService.awake = true
            LockService.typed = "sample"
            expect(input.echoMode === TextInput.Password, "Password starts exposed")
            test.mouseClick(reveal, 18, 18)
            expect(input.echoMode === TextInput.Normal && other.echoMode === TextInput.Password, "Reveal leaked to another screen")
            expect(input.activeFocus, "Eye stole keyboard focus")
            test.mouseClick(reveal, 18, 18)
            expect(input.echoMode === TextInput.Password, "Eye failed to hide")
            test.mouseClick(reveal, 18, 18)
            account.clear()
            expect(!reveal.shown && LockService.typed === "", "Clear retained revealed password")
            LockService.typed = "new"
            expect(input.echoMode === TextInput.Password, "Next entry stayed exposed")
            test.mouseClick(reveal, 18, 18)
            LockService.authenticating = true
            expect(!reveal.shown && !reveal.enabled, "Authentication retained reveal")
            LockService.authenticating = false
            test.mouseClick(reveal, 18, 18)
            LockService.rest()
            expect(!reveal.shown && input.text === "" && other.text === "", "Rest retained password")
            KeyboardService.ingest('{"keyboards":[{"main":true,"name":"main","layout":"us,ir","active_keymap":"Persian","capsLock":true}]}')
            LockService.message = "Wrong password"
            expect(hasText("Caps Lock is on") && !hasText("Wrong password"), "Caps warning did not take priority")
            expect(hasText("󰌌  Persian"), "Multiple layouts not labelled")
            KeyboardService.ingest('{"keyboards":[{"main":true,"name":"main","layout":"us","active_keymap":"English (US)","capsLock":false}]}')
            expect(hasText("Wrong password") && !hasText("󰌌  English (US)"), "Single layout cluttered lock or hid PAM error")
            KeyboardService.ingest('{"keyboards":[{"main":false,"capsLock":true}]}')
            expect(!KeyboardService.capsLock && KeyboardService.layout === "", "Secondary keyboard used as main")
            KeyboardService.ingest("invalid")
            expect(!KeyboardService.capsLock && KeyboardService.layout === "", "Failed reading retained stale lock feedback")
            LockService.message = ""
        }
        Timer {
            interval: 80; running: true; repeat: true
            property int phase: 0
            property int ticks: 0
            function expect(ok, why) { if (!ok) throw new Error(why) }
            onTriggered: {
                try {
                    if (++ticks > 80) throw new Error("Lock/idle regression timed out")
                    if (!SettingsService.arrived) return
                    if (phase === 0) {
                        window.verifyReveal()
                        expect(!IdleService.keepAwake, "Keep awake survived a fresh session")
                        SettingsService.set("idleLock", 1)
                        SettingsService.set("idleScreen", 2)
                        SettingsService.set("idleSuspend", 3)
                    } else if (phase === 1) {
                        expect(IdleService.lockWatch.enabled && IdleService.screenWatch.enabled && IdleService.sleepWatch.enabled, "Idle policy not enabled")
                        test.mouseClick(tile, 80, 40)
                    } else if (phase === 2) {
                        expect(tile.active && IdleService.keepAwake, "Tile did not inhibit idle")
                        expect(!IdleService.lockWatch.enabled && !IdleService.screenWatch.enabled && !IdleService.sleepWatch.enabled, "An idle action escaped inhibition")
                        expect(SettingsService.idleLock === 1 && SettingsService.idleScreen === 2 && SettingsService.idleSuspend === 3, "Inhibition rewrote policy")
                        test.mouseClick(tile, 80, 40)
                    } else if (phase === 3) {
                        expect(!tile.active && IdleService.lockWatch.enabled && IdleService.screenWatch.enabled && IdleService.sleepWatch.enabled, "Idle policy not restored")
                        IdleService.keepAwake = true
                        SettingsService.set("lockMusicGround", "wallpaper")
                        WallpaperService.currentWallpaper = "/tmp/a #b%.png"
                        LockService.shellQuiet = false
                        LockService.lock()
                        expect(LockService.locked && !LockService.pendingCapture && !LockService.capture.running, "Wallpaper lock waited for capture or idle inhibition blocked manual lock")
                        expect(LockService.keyboardPoll.running, "Lock did not start keyboard refresh")
                        expect(LockService.shotSource("eDP-1") === "file:///tmp/a%20%23b%25.png", "Wallpaper URL not encoded")
                        WallpaperService.currentWallpaper = "/tmp/replaced.png"
                        expect(LockService.shotSource("HDMI-A-1") === "file:///tmp/a%20%23b%25.png", "Locked wallpaper was not latched")
                        LockService.release()
                    } else if (phase === 4) {
                        if (LockService.locked) return
                        expect(LockService.wallpaperSource === "" && !LockService.wallpaperOnly, "Unlock retained background")
                        expect(!LockService.keyboardPoll.running, "Unlock retained keyboard polling")
                        expect(KeyboardService.capsLock && KeyboardService.codes.length === 2, "Lock poll did not read main keyboard")
                        WallpaperService.currentWallpaper = ""
                        LockService.lock()
                        expect(LockService.locked && LockService.shotSource("eDP-1") === "" && !LockService.capture.running, "Missing wallpaper captured desktop")
                        LockService.release()
                    } else if (phase === 5) {
                        if (LockService.locked) return
                        SettingsService.set("lockMusicGround", "desktop")
                        LockService.shellQuiet = true
                        LockService.lock()
                    } else if (phase === 6) {
                        if (!LockService.locked) return
                        expect(!LockService.wallpaperOnly && LockService.shotSerial === 1, "Desktop mode failed to capture")
                        expect(LockService.shotSource("eDP-1").indexOf("lock-eDP-1.jpg") >= 0, "Desktop screenshot source missing")
                        LockService.release()
                    } else if (phase === 7) {
                        if (LockService.locked) return
                        IdleService.keepAwake = false
                        SettingsService.set("idleLock", 0)
                        SettingsService.set("idleScreen", 0)
                        SettingsService.set("idleSuspend", 0)
                    } else {
                        expect(!IdleService.lockWatch.enabled && !IdleService.screenWatch.enabled && !IdleService.sleepWatch.enabled, "Never timeouts became enabled")
                        console.log("LOCK_IDLE_PASSED")
                        Qt.quit()
                    }
                    phase++
                } catch (error) { console.error(error); Qt.exit(1) }
            }
        }
    }
}
