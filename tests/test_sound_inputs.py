"""Sound input rows follow hotplug and select independently of outputs."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class SoundInputs(unittest.TestCase):
    def test_input_selection_and_hotplug(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            # Keep the actual panel and row controls; isolate hardware and settings.
            (shell / "services/AudioService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool ready: false
    property var sink: null
    property var source: null
    property var inputs: []
    property var outputs: []
    property var streams: []
    property string icon: ""
    property int volume: 42
    property int ceiling: 100
    property bool muted: false
    function outputName(node) { return node.name }
    function chooseInput(node) { source = node }
}
''')
            (shell / "sound_inputs.qml").write_text('''import QtQuick
import QtTest
import Quickshell
import "bar/island"
import "services"
ShellRoot {
    FloatingWindow {
        id: window
        implicitWidth: 440; implicitHeight: 600; visible: true
        SoundDetail { id: panel; anchors.fill: parent }
        TestCase { id: pointer; when: false }
        QtObject { id: speaker; property string name: "Fixture speaker" }
        QtObject { id: microphone; property string name: "Fixture microphone" }
        QtObject { id: usb; property string name: "USB microphone" }
        Timer {
            interval: 25; repeat: true; running: true
            property int phase: 0
            property var output: speaker
            property var first: microphone
            property var second: usb
            function expect(condition, message) {
                if (!condition) throw new Error(message)
            }
            function rows(item, text) {
                let result = []
                if (item.text === text && typeof item.picked === "function") result.push(item)
                for (const child of item.children ?? []) result = result.concat(rows(child, text))
                return result
            }
            onTriggered: {
                try {
                    if (phase === 0) {
                        expect(rows(panel, first.name).length === 0, "Input present before hotplug")
                        AudioService.outputs = [output]
                        AudioService.sink = output
                        AudioService.inputs = [first, second]
                        AudioService.source = first
                    } else if (phase === 1) {
                        const a = rows(panel, first.name)[0]
                        const b = rows(panel, second.name)[0]
                        expect(a.chosen && !b.chosen, "Incorrect initial selection")
                        pointer.mouseClick(b, b.width / 2, b.height / 2)
                    } else if (phase === 2) {
                        expect(AudioService.source === second, "Click did not select microphone")
                        expect(rows(panel, second.name)[0].chosen, "New input not marked selected")
                        expect(!rows(panel, first.name)[0].chosen, "Old input still selected")
                        expect(AudioService.sink === output, "Input selection changed output")
                        expect(AudioService.volume === 42 && !AudioService.muted, "Input selection changed volume or mute")
                        AudioService.inputs = []
                    } else {
                        expect(rows(panel, first.name).length === 0, "Removed input remains")
                        expect(rows(panel, second.name).length === 0, "Removed USB input remains")
                        console.log("SOUND_INPUTS_PASSED")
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
}
''')
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp,
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8")
            env.pop("HYPRLAND_INSTANCE_SIGNATURE", None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "sound_inputs.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=8)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("SOUND_INPUTS_PASSED", output)


if __name__ == "__main__":
    unittest.main()
