"""Control-centre cards navigate through real block and island routing."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class CardNavigation(unittest.TestCase):
    @unittest.skipUnless(os.environ.get("WAYLAND_DISPLAY"), "A Wayland session is required")
    def test_card_clicks_and_transport(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/card_navigation.qml", shell / "card_navigation.qml")
            # Deterministic service readings; the actual cards, blocks, bar and
            # detail routing are exercised with pointer events on real surfaces.
            (shell / "services/MediaService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property bool playing: false
    property string title: "Navigation fixture"
    property string artist: "Eclipse test"
    property string album: ""
    property string identity: "Test player"
    property string artUrl: ""
    property bool canNext: true
    property bool canPrevious: true
    property bool canToggle: true
    property bool canSeek: false
    property bool seekable: false
    property real length: 0
    property real position: 0
    property real progress: 0
    property int toggles: 0
    property int previousCalls: 0
    property int nextCalls: 0
    property QtObject active: QtObject { signal positionChanged() }
    function subscribe() {}
    function release() {}
    function toggle() { toggles++; playing = !playing }
    function previous() { previousCalls++ }
    function next() { nextCalls++ }
}
''')
            (shell / "services/WeatherService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: false
    property string place: "Test weather"
    property string region: ""
    property int temperature: 21
    property int feelsLike: 21
    property string description: "Clear"
    property string glyph: "☀"
    property int humidity: 40
    property int wind: 3
    property int low: 18
    property int high: 24
    property var ahead: []
    property string age: "just now"
    function subscribe() {}
    function release() {}
}
''')
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=temp, XDG_CONFIG_HOME=str(base / "config"),
                       XDG_CACHE_HOME=str(base / "cache"), XDG_DATA_HOME=str(base / "data"),
                       QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p", str(shell / "card_navigation.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=9)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("CARD_NAVIGATION_PASSED", output)


if __name__ == "__main__":
    unittest.main()
