"""State changes route once, respect notice preferences and preserve history."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).parents[1]


class StateFeedback(unittest.TestCase):
    def test_state_changes_and_notice_routing(self):
        with tempfile.TemporaryDirectory() as temp:
            base = Path(temp)
            shell = base / "quickshell"
            shutil.copytree(ROOT / "home/.config/quickshell", shell)
            shutil.copytree(ROOT / "home/.config/hypr", base / "hypr")
            shutil.copyfile(ROOT / "tests/state_feedback.qml", shell / "state_feedback.qml")
            stubs = {
                "AudioService": '''property var sink: null
    property var source: null
    property bool sourceReady: !!source
    property bool sourceMuted: false
    property string sourceIcon: "M"
    property string icon: "V"
    property int volume: 50
    property bool muted: false''',
                "BrightnessService": "signal adjusted(var display)",
                "BatteryService": '''property bool charging: false
    property string icon: "B"
    property int percent: 73''',
                "NetworkService": "property bool wifiEnabled: true",
                "BluetoothService": "property bool enabled: true",
                "IdleService": "property bool keepAwake: false",
                "LockService": "property bool locked: false",
                "SunsetService": "property string icon: \"N\"",
                "ModuleService": "property string openId: \"\"",
            }
            for name, body in stubs.items():
                (shell / f"services/{name}.qml").write_text(
                    "pragma Singleton\nimport QtQuick\nQtObject {\n    " + body + "\n}\n")
            binary = base / "bin"
            binary.mkdir()
            helper = binary / "hyprctl"
            helper.write_text('#!/bin/sh\nif [ "$1" = devices ]; then cat "$HOME/keyboard.json"; else echo "[]"; fi\n')
            helper.chmod(0o755)
            (base / "keyboard.json").write_text(json.dumps({"keyboards": [{
                "main": True, "name": "fixture", "layout": "us", "variant": "",
                "active_keymap": "English (US)", "active_layout_index": 0, "capsLock": True}]}))
            state = base / "state/quickshell"
            state.mkdir(parents=True)
            (state / "settings.json").write_text('{"language":"en","osdStyle":"island"}')
            env = dict(os.environ, HOME=temp, XDG_STATE_HOME=str(base / "state"),
                       XDG_CONFIG_HOME=str(base / "config"), XDG_CACHE_HOME=str(base / "cache"),
                       XDG_DATA_HOME=str(base / "data"), QT_QPA_PLATFORM="offscreen", LANG="C.UTF-8",
                       PATH=str(binary) + os.pathsep + os.environ["PATH"])
            for key in ("HYPRLAND_INSTANCE_SIGNATURE", "DBUS_SESSION_BUS_ADDRESS", "WAYLAND_DISPLAY"):
                env.pop(key, None)
            result = subprocess.run(["dbus-run-session", "--", "qs", "-p",
                                     str(shell / "state_feedback.qml"), "--no-color"],
                                    env=env, capture_output=True, text=True, timeout=14)
            output = result.stdout + result.stderr
            self.assertEqual(result.returncode, 0, output)
            self.assertIn("STATE_FEEDBACK_PASSED", output)
            self.assertNotIn("TypeError", output)
            self.assertNotIn("Binding loop", output)


if __name__ == "__main__":
    unittest.main()
