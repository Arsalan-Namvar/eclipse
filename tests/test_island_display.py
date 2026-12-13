"""Resting music lifetime and non-widening bar hover behavior."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class IslandDisplay(unittest.TestCase):
    @unittest.skipUnless(shutil.which("qs") and os.environ.get("WAYLAND_DISPLAY"),
                         "Quickshell and a Wayland session are required")
    def test_hover_and_spectrum_lifetimes(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/island_display.qml", shell / "island_display.qml")
            (shell / "services/MediaService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property bool playing: false
    property string title: "Display fixture"
    property string artist: "Eclipse test"
    property string album: ""
    property string identity: "Test player"
    property string artUrl: ""
    property bool canNext: false
    property bool canPrevious: false
    property bool canToggle: true
    property bool canSeek: false
    property bool seekable: false
    property real length: 0
    property real position: 0
    property real progress: 0
    property int watchers: 0
    property QtObject active: QtObject { signal positionChanged() }
    function subscribe() { watchers++ }
    function release() { watchers-- }
    function toggle() { playing = !playing }
    function previous() {}
    function next() {}
    function seek(fraction) {}
}
''')
            state = base / "quickshell-state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({"lyrics": False}))
            binary = base / "bin"
            binary.mkdir()
            for name, script in {
                "hyprctl": '#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n',
                "cava": "#!/bin/sh\nsleep 15\n",
            }.items():
                helper = binary / name
                helper.write_text(script)
                helper.chmod(0o755)
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "quickshell-state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="wayland", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS"):
                env.pop(key, None)
            result = subprocess.run(
                ["dbus-run-session", "--", "qs", "-p", str(shell / "island_display.qml"), "--no-color"],
                env=env, capture_output=True, text=True, timeout=14)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("ISLAND_DISPLAY_PASSED", output)
            self.assertNotIn("Binding loop", output)
            saved = json.loads((state / "settings.json").read_text())
            self.assertFalse(saved["islandSpectrum"])
            self.assertEqual(saved["chipHover"], "card")


if __name__ == "__main__":
    unittest.main()
