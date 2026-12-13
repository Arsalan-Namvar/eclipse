"""Exercise optional control-centre readouts and actual tile pointer routing."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class ControlsReadouts(unittest.TestCase):
    def test_readouts_and_split_clicks(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/controls_readouts.qml", shell / "controls_readouts.qml")
            (shell / "services/BatteryService.qml").write_text('''pragma Singleton
import QtQuick
QtObject {
    property bool available: true
    property int percent: 73
    property string icon: "B"
    property color tint: "green"
}
''')
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\ncase "$1" in clients|workspaces|monitors|binds) echo "[]";; *) echo "{}";; esac\n')
            helper.chmod(0o755)
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text(json.dumps({
                "centreTop": {"left": ["lock"], "right": ["notes"]},
                "centreBlocks": [], "controlsClock": False,
                "controlsBattery": False, "tileMenuOnLabel": False}))
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p",
                                     str(shell / "controls_readouts.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=10)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("CONTROLS_READOUTS_PASSED", output)
            for error in ("Binding loop", "TypeError", "ReferenceError"):
                self.assertNotIn(error, output)
            saved = json.loads((state / "settings.json").read_text())
            self.assertTrue(saved["controlsClock"])
            self.assertTrue(saved["controlsBattery"])
            self.assertTrue(saved["tileMenuOnLabel"])


if __name__ == "__main__":
    unittest.main()
