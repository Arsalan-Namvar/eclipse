import QtQuick
import QtQuick.Window
import QtTest
import Quickshell
import "services"
import "bar/island"

ShellRoot {
    id: root
    property int closedCount: 0
    Window {
        id: stage
        visible: true
        width: LauncherService.panelWidth
        height: 520
        LauncherPanel {
            id: panel
            anchors.fill: parent
            onClosed: root.closedCount++
        }
        TestCase { id: pointer; when: false }
    }

    function expect(condition, message) {
        if (!condition) throw new Error(message)
    }
    function equal(actual, expected, message) {
        expect(JSON.stringify(actual) === JSON.stringify(expected), message + ": " + JSON.stringify(actual))
    }
    function commands(text) {
        return LauncherService.search(text).filter(entry => entry.kind === "command")
    }
    function calculation(text) {
        return LauncherService.search(text).filter(entry => entry.kind === "calculation")
    }
    function choose(index) {
        const row = panel.view.itemAtIndex(index)
        expect(row !== null, "Missing rendered launcher row " + index)
        pointer.mouseClick(row, row.width / 2, row.height / 2)
    }
    function verifyResults() {
        expect(SettingsService.launcherBareMath && SettingsService.launcherFallbacks, "New default actions are disabled")
        const sum = LauncherService.search("12 * 34")
        equal(sum.map(entry => entry.kind), ["calculation", "app", "command", "command", "command"], "Answer/apps/actions order")
        expect(sum[0].name === "408" && sum[1].id === "math.desktop", "Arithmetic answer or application match is wrong")
        equal(sum.slice(2).map(entry => entry.id), ["web", "run", "terminal"], "Fallback order")
        expect(calculation("(5 + 5) / 2")[0].name === "5", "Parenthesized arithmetic")
        expect(calculation("13 % 5")[0].name === "3", "Remainder arithmetic")
        for (const text of ["100", "-12", "+12.5", "Arithmetic Fixture", "5:30", "12 +", "1 / 0", "0 / 0", "10 ** 400", "1; 2+3", "Math.sqrt(4)"])
            expect(calculation(text).length === 0, "Non-expression produced an answer: " + text)
        for (const text of ["", "   ", "\t\n"])
            equal(LauncherService.search(text).map(entry => entry.kind), ["app", "app"], "Blank search offered an action")

        const calculate = SettingsService.launcherPrefix("calculate")
        equal(LauncherService.search(calculate + " 100").map(entry => entry.name), ["100"], "Explicit calculator lost bare numbers")
        expect(LauncherService.search(calculate + " 1/0").length === 0, "Explicit calculator showed nonfinite result")
        for (const mode of ["desk", "windows", "timer", "clipboard", "emoji"]) {
            const query = SettingsService.launcherPrefix(mode) + (mode === "timer" ? "25m" : "12 * 34")
            expect(LauncherService.modeFor(query).id === mode, "Explicit mode was overridden: " + mode)
            expect(commands(query).length === 0 && calculation(query).length === 0, "Plain actions leaked into " + mode)
        }
        expect(LauncherService.search(SettingsService.launcherPrefix("timer") + "25m")[0].kind === "timer", "Timer prefix no longer works")
        SettingsService.setLauncherPrefix("calculate", "~")
        expect(LauncherService.search("~6 * 7")[0].name === "42", "Configured calculator prefix ignored")
        SettingsService.setLauncherPrefix("calculate", "")

        SettingsService.set("launcherBareMath", false)
        equal(LauncherService.search("12 * 34").map(entry => entry.kind), ["app", "command", "command", "command"], "Arithmetic opt-out removed apps/actions")
        expect(LauncherService.search(calculate + "12 * 34")[0].name === "408", "Arithmetic opt-out disabled explicit calculator")
        SettingsService.set("launcherBareMath", true)
        SettingsService.set("launcherFallbacks", false)
        equal(LauncherService.search("12 * 34").map(entry => entry.kind), ["calculation", "app"], "Fallback opt-out removed sum/apps")
        expect(LauncherService.search("unmatched fixture").length === 0, "Fallback opt-out left actions")
        SettingsService.set("launcherFallbacks", true)

        equal(commands("example.com").map(entry => entry.id), ["open", "web", "run", "terminal"], "Dotted address did not offer open first")
        equal(commands("example.com")[0].argv, ["xdg-open", "https://example.com"], "Missing default address scheme")
        equal(commands("http://example.com/path")[0].argv, ["xdg-open", "http://example.com/path"], "Explicit HTTP address was changed")
        equal(commands("https://example.com:8443/path?q=a&b=two#part")[0].argv,
              ["xdg-open", "https://example.com:8443/path?q=a&b=two#part"], "Address query/fragment/port was changed")
        for (const text of ["example.com extra", "just-a-name", "javascript:alert(1)", "example.com;touch /tmp/never"])
            expect(!commands(text).some(entry => entry.id === "open"), "Non-address offered browser open: " + text)
        SettingsService.set("launcherSearchUrl", "https://search.example/find?lang=en&q=")
        const custom = commands("a & b")[0]
        equal(custom.argv, ["xdg-open", "https://search.example/find?lang=en&q=a%20%26%20b"], "Custom web search did not encode text")
        expect(custom.subtitle === "search.example", "Search provider subtitle is wrong")
        SettingsService.set("launcherSearchUrl", "")
        equal(commands("a & b")[0].argv, ["xdg-open", "https://www.google.com/search?q=a%20%26%20b"], "Empty search address lost default")
        SettingsService.set("launcherSearchUrl", "https://www.google.com/search?q=")
        const command = Quickshell.env("LAUNCHER_COMMAND")
        equal(commands(command).map(entry => entry.argv).slice(1),
              [["sh", "-c", command], ["kitty", "--hold", "sh", "-c", command]], "Command was split or interpolated")
    }

    Timer {
        interval: 80
        repeat: true
        running: true
        property int phase: 0
        property int ticks: 0
        onTriggered: {
            try {
                expect(++ticks < 80, "Launcher regression timed out")
                if (!SettingsService.arrived || LauncherService.applications.length !== 2)
                    return
                if (phase === 0) {
                    verifyResults()
                    LauncherService.query = "12 * 34"
                } else if (phase === 1) {
                    expect(panel.results[0].name === "408", "Panel did not consume arithmetic result")
                    choose(0)
                    LauncherService.query = "café & tea #1 + 2?"
                } else if (phase === 2) {
                    choose(0)
                    LauncherService.query = "https://example.com:8443/path?q=a&b=two#part"
                } else if (phase === 3) {
                    choose(0)
                    LauncherService.query = Quickshell.env("LAUNCHER_COMMAND")
                } else if (phase === 4) {
                    choose(1)
                } else if (phase === 5) {
                    choose(2)
                    LauncherService.query = "12 * 34"
                } else if (phase === 6) {
                    choose(1)
                } else if (phase === 7) {
                    expect(root.closedCount === 6, "Chosen rows did not close the launcher")
                    console.log("LAUNCHER_ACTIONS_PASSED")
                    Qt.quit()
                }
                phase++
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
