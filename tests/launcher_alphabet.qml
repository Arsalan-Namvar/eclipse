import QtQuick
import QtQuick.Window
import QtTest
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    id: root
    property var original: []
    Window {
        id: stage
        visible: true
        width: LauncherService.panelWidth
        height: LauncherService.panelHeight
        LauncherPanel { id: panel; anchors.fill: parent }
        TestCase { id: input; when: false }
    }
    function expect(ok, message) { if (!ok) throw new Error(message) }
    function strip() { return input.findChild(panel, "launcherAlphabet") }
    function letter(value) { return input.findChild(panel, "launcherLetter_" + value) }
    function enter() { input.keyClick(Qt.Key_Return) }
    Timer {
        interval: 100
        repeat: true
        running: true
        property int phase: 0
        property int ticks: 0
        onTriggered: {
            try {
                expect(++ticks < 80, "Alphabet regression timed out")
                if (!SettingsService.arrived || (phase === 0 && LauncherService.applications.length !== 12)) return
                if (phase === 0) {
                    original = LauncherService.applications.slice()
                    SettingsService.set("launcherOrder", "alphabetical")
                    SettingsService.set("launcherResults", 3)
                    SettingsService.set("launcherFits", true)
                } else if (phase === 1) {
                    expect(strip().visible, "Overflowing alphabetical apps have no index")
                    expect(LauncherService.results.slice(0, 3).map(e => e.id).join() === "alpha-1.desktop,alpha-2.desktop,alpha-3.desktop", "Accents/case or stable equal-name order differ")
                    expect(LauncherService.letters.map(e => e.letter).join() === "A,B,C,D,E,F,G,Z,#", "Unexpected letter groups")
                    expect(LauncherService.letterOf("ßeta") === "#" && LauncherService.letterOf("東京") === "#", "Non-Latin names have misleading groups")
                    const z = letter("Z")
                    input.mouseClick(z, z.width / 2, z.height / 2)
                    expect(panel.results[panel.view.currentIndex].id === "zulu.desktop" && z.lit, "Letter press did not share the selected row")
                    enter()
                    input.keyClick(Qt.Key_Down)
                    expect(panel.results[panel.view.currentIndex].id === "digits.desktop", "Keyboard did not continue from letter jump")
                    enter()
                } else if (phase === 2) {
                    panel.move(1)
                    expect(panel.view.currentIndex === 11 && panel.view.contentY > 0, "Last app is unreachable")
                    enter()
                    panel.move(1)
                    expect(panel.view.currentIndex === 0, "Final row did not wrap")
                    const row = panel.view.itemAtIndex(1)
                    input.mouseMove(row, row.width / 2, row.height / 2)
                    expect(panel.view.currentIndex === 1, "Pointer movement lost shared selection")
                    enter()
                    input.mouseMove(stage.contentItem, 0, 0)
                    input.keyClick(Qt.Key_A)
                    input.keyClick(Qt.Key_L)
                } else if (phase === 3) {
                    expect(!strip().visible && panel.view.currentIndex === 0, "Filtered query retained index/old selection")
                    expect(LauncherService.query === "al", "Typing did not update the production query")
                    LauncherService.query = SettingsService.launcherPrefix("calculate") + "2+3"
                } else if (phase === 4) {
                    expect(!strip().visible && panel.results[0].name === "5", "Calculator transition retained alphabet")
                    LauncherService.query = SettingsService.launcherPrefix("emoji")
                } else if (phase === 5) {
                    expect(panel.grid && !strip().visible, "Emoji transition retained alphabet")
                    LauncherService.query = ""
                    SettingsService.set("launcherOrder", "frequency")
                } else if (phase === 6) {
                    expect(!strip().visible, "Frequency order exposed alphabet")
                    SettingsService.set("launcherOrder", "alphabetical")
                    LauncherService.applications = original.slice(0, 2)
                } else if (phase === 7) {
                    expect(!strip().visible && LauncherService.rows === 2 && panel.view.currentIndex === 0, "Short refresh retained index/selection/height")
                    SettingsService.set("launcherFits", false)
                    LauncherService.applications = original.slice(0, 5)
                } else if (phase === 8) {
                    expect(!strip().visible && LauncherService.panelHeight === 520, "Fixed-height list incorrectly uses configured row limit")
                    LauncherService.applications = original
                } else if (phase === 9) {
                    expect(strip().visible, "Fixed-height overflow lost alphabet")
                    const hash = letter("#")
                    input.mouseClick(hash, hash.width / 2, hash.height / 2)
                    expect(panel.results[panel.view.currentIndex].id === "digits.desktop" && hash.lit, "# did not jump to its first contiguous app")
                    LauncherService.applications = original.slice().reverse()
                } else if (phase === 10) {
                    expect(panel.results[0].id === "alpha-1.desktop"
                        && panel.results[panel.view.currentIndex].id === "digits.desktop", "Unchanged refresh lost stable ordering/selection")
                    LauncherService.applications = []
                } else if (phase === 11) {
                    expect(!strip().visible && panel.view.currentIndex === -1 && LauncherService.rows === 1, "Empty refresh retained alphabet/selection")
                    enter()
                    console.log("LAUNCHER_ALPHABET_PASSED")
                    Qt.quit()
                }
                phase++
            } catch (error) { console.error(error); Qt.exit(1) }
        }
    }
}
